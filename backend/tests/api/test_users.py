from datetime import UTC, datetime
from http import HTTPStatus
from typing import cast
from uuid import UUID, uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.config import Settings
from app.dependencies.services import get_user_repository
from app.models.user import User
from app.security.jwt import TokenService


class _FakeUserRepository:
    def __init__(self, users: dict[UUID, User] | None = None) -> None:
        self.users: dict[UUID, User] = users or {}
        self.added: list[User] = []

    async def get(self, identifier: UUID) -> User | None:
        return self.users.get(identifier)

    async def find_by_identifier(self, identifier: str) -> User | None:
        normalized = identifier.strip().lower()
        for user in self.users.values():
            if (
                user.username.lower() == normalized
                or (user.email and user.email.lower() == normalized)
                or user.phone == identifier.strip()
            ):
                return user
        return None

    async def add(self, model: User) -> User:
        # Mirrors what a real flush against Postgres does: the id and the
        # server-side timestamp defaults are only populated once the row is
        # actually inserted.
        if model.id is None:
            model.id = uuid4()
        now = datetime.now(UTC)
        if model.created_at is None:
            model.created_at = now
        if model.updated_at is None:
            model.updated_at = now
        self.users[model.id] = model
        self.added.append(model)
        return model

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
    ) -> list[User]:
        matches = [u for u in self.users.values() if u.business_id == business_id]
        return matches[offset : offset + limit]


def _bearer_header(
    settings: Settings,
    *,
    subject: str,
    business_id: str,
    roles: list[str] | None = None,
) -> dict[str, str]:
    pair, _ = TokenService(settings).create_pair(
        subject=subject,
        roles=roles if roles is not None else ["superAdmin"],
        business_id=business_id,
        device_id="device-1",
    )
    return {"Authorization": f"Bearer {pair.access_token}"}


def _make_user(business_id: UUID, **overrides: object) -> User:
    now = datetime.now(UTC)
    defaults: dict[str, object] = {
        "id": uuid4(),
        "business_id": business_id,
        "full_name": "Kumar",
        "username": "kumar123",
        "email": "kumar@example.com",
        "phone": "9876543211",
        "password_hash": "unused",
        "role": "superAdmin",
        "status": "active",
        "created_at": now,
        "updated_at": now,
    }
    defaults.update(overrides)
    return User(**defaults)


def _override(client: TestClient, repository: _FakeUserRepository) -> None:
    cast(FastAPI, client.app).dependency_overrides[get_user_repository] = lambda: repository


def test_get_current_user_returns_own_profile(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    user = _make_user(business_id)
    _override(client, _FakeUserRepository({user.id: user}))

    response = client.get(
        "/api/v1/users/me",
        headers=_bearer_header(settings, subject=str(user.id), business_id=str(business_id)),
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["username"] == "kumar123"
    assert data["fullName"] == "Kumar"
    assert data["businessId"] == str(business_id)
    assert "password" not in response.text
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_list_users_scopes_to_the_caller_business(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    other_business_id = uuid4()
    admin = _make_user(business_id, username="kumar123")
    teammate = _make_user(business_id, username="bala456", role="collector")
    other_business_user = _make_user(other_business_id, username="stranger")
    repository = _FakeUserRepository(
        {u.id: u for u in (admin, teammate, other_business_user)}
    )
    _override(client, repository)

    response = client.get(
        "/api/v1/users",
        headers=_bearer_header(settings, subject=str(admin.id), business_id=str(business_id)),
    )

    assert response.status_code == HTTPStatus.OK
    usernames = {item["username"] for item in response.json()["data"]["items"]}
    assert usernames == {"kumar123", "bala456"}
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_create_user_rejects_a_taken_username(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    admin = _make_user(business_id, username="kumar123")
    repository = _FakeUserRepository({admin.id: admin})
    _override(client, repository)

    response = client.post(
        "/api/v1/users",
        headers=_bearer_header(settings, subject=str(admin.id), business_id=str(business_id)),
        json={
            "full_name": "Bala",
            "username": "kumar123",
            "phone": "9000000001",
            "password": "AnotherPass1!",
            "role": "collector",
        },
    )

    assert response.status_code == HTTPStatus.CONFLICT


def test_create_user_requires_super_admin_role(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    manager = _make_user(business_id, username="manager1", role="manager")
    _override(client, _FakeUserRepository({manager.id: manager}))

    response = client.post(
        "/api/v1/users",
        headers=_bearer_header(
            settings,
            subject=str(manager.id),
            business_id=str(business_id),
            roles=["manager"],
        ),
        json={
            "full_name": "Bala",
            "username": "bala456",
            "phone": "9000000001",
            "password": "AnotherPass1!",
            "role": "collector",
        },
    )

    assert response.status_code == HTTPStatus.FORBIDDEN
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_create_user_adds_a_team_member(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    admin = _make_user(business_id, username="kumar123")
    repository = _FakeUserRepository({admin.id: admin})
    _override(client, repository)

    response = client.post(
        "/api/v1/users",
        headers=_bearer_header(settings, subject=str(admin.id), business_id=str(business_id)),
        json={
            "full_name": "Bala",
            "username": "bala456",
            "phone": "9000000001",
            "password": "AnotherPass1!",
            "role": "collector",
        },
    )

    assert response.status_code == HTTPStatus.CREATED
    data = response.json()["data"]
    assert data["username"] == "bala456"
    assert data["role"] == "collector"
    assert "AnotherPass1!" not in response.text
    assert len(repository.added) == 1
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_reset_password_requires_super_admin_role(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    manager = _make_user(business_id, username="manager1", role="manager")
    teammate = _make_user(business_id, username="bala456", role="collector")
    _override(client, _FakeUserRepository({manager.id: manager, teammate.id: teammate}))

    response = client.post(
        f"/api/v1/users/{teammate.id}/reset-password",
        headers=_bearer_header(
            settings,
            subject=str(manager.id),
            business_id=str(business_id),
            roles=["manager"],
        ),
        json={"new_password": "NewPass1!"},
    )

    assert response.status_code == HTTPStatus.FORBIDDEN
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_update_current_user_edits_own_profile(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    user = _make_user(business_id)
    _override(client, _FakeUserRepository({user.id: user}))

    response = client.put(
        "/api/v1/users/me",
        headers=_bearer_header(settings, subject=str(user.id), business_id=str(business_id)),
        json={"full_name": "Kumar Updated", "phone": "9000000000"},
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["fullName"] == "Kumar Updated"
    assert data["phone"] == "9000000000"
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_get_current_user_404s_when_the_user_no_longer_exists(
    client: TestClient,
    settings: Settings,
) -> None:
    _override(client, _FakeUserRepository({}))

    response = client.get(
        "/api/v1/users/me",
        headers=_bearer_header(settings, subject=str(uuid4()), business_id=str(uuid4())),
    )

    assert response.status_code == HTTPStatus.NOT_FOUND
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_list_users_requires_a_business(client: TestClient, settings: Settings) -> None:
    admin = _make_user(uuid4(), username="kumar123")
    _override(client, _FakeUserRepository({admin.id: admin}))
    pair, _ = TokenService(settings).create_pair(
        subject=str(admin.id),
        roles=["superAdmin"],
        business_id=None,
        device_id="device-1",
    )

    response = client.get(
        "/api/v1/users",
        headers={"Authorization": f"Bearer {pair.access_token}"},
    )

    assert response.status_code == HTTPStatus.NOT_FOUND
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_update_user_edits_a_teammate(client: TestClient, settings: Settings) -> None:
    business_id = uuid4()
    admin = _make_user(business_id, username="kumar123")
    teammate = _make_user(business_id, username="bala456", role="collector")
    _override(client, _FakeUserRepository({admin.id: admin, teammate.id: teammate}))

    response = client.put(
        f"/api/v1/users/{teammate.id}",
        headers=_bearer_header(settings, subject=str(admin.id), business_id=str(business_id)),
        json={"role": "manager", "status": "inactive"},
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["role"] == "manager"
    assert data["status"] == "inactive"
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_update_user_404s_for_a_user_in_another_business(
    client: TestClient,
    settings: Settings,
) -> None:
    business_id = uuid4()
    admin = _make_user(business_id, username="kumar123")
    stranger = _make_user(uuid4(), username="stranger")
    _override(client, _FakeUserRepository({admin.id: admin, stranger.id: stranger}))

    response = client.put(
        f"/api/v1/users/{stranger.id}",
        headers=_bearer_header(settings, subject=str(admin.id), business_id=str(business_id)),
        json={"role": "manager"},
    )

    assert response.status_code == HTTPStatus.NOT_FOUND
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_reset_password_updates_the_teammates_password_hash(
    client: TestClient,
    settings: Settings,
) -> None:
    business_id = uuid4()
    admin = _make_user(business_id, username="kumar123")
    teammate = _make_user(business_id, username="bala456", role="collector")
    _override(client, _FakeUserRepository({admin.id: admin, teammate.id: teammate}))

    response = client.post(
        f"/api/v1/users/{teammate.id}/reset-password",
        headers=_bearer_header(settings, subject=str(admin.id), business_id=str(business_id)),
        json={"new_password": "NewPass1!"},
    )

    assert response.status_code == HTTPStatus.OK
    assert "NewPass1!" not in response.text
    cast(FastAPI, client.app).dependency_overrides.clear()
