from datetime import UTC, datetime
from http import HTTPStatus
from typing import cast
from uuid import UUID, uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.config import Settings
from app.dependencies.services import get_business_repository, get_user_repository
from app.models.business import Business
from app.models.user import User
from app.security.jwt import TokenService


class _FakeUserRepository:
    def __init__(self, users: dict[UUID, User]) -> None:
        self._users = users

    async def get(self, identifier: UUID) -> User | None:
        return self._users.get(identifier)


class _FakeBusinessRepository:
    def __init__(self, businesses: dict[UUID, Business]) -> None:
        self._businesses = businesses

    async def get(self, identifier: UUID) -> Business | None:
        return self._businesses.get(identifier)


def _bearer_header(settings: Settings, *, subject: str, business_id: str) -> dict[str, str]:
    pair, _ = TokenService(settings).create_pair(
        subject=subject,
        roles=["superAdmin"],
        business_id=business_id,
        device_id="device-1",
    )
    return {"Authorization": f"Bearer {pair.access_token}"}


def _seed(client: TestClient) -> tuple[User, Business]:
    now = datetime.now(UTC)
    business = Business(
        id=uuid4(),
        name="Test Traders",
        business_type="financeCompany",
        phone="9876543210",
        email=None,
        gst_number=None,
        address=None,
        city=None,
        state=None,
        country=None,
        pin_code=None,
        logo_path=None,
        created_at=now,
        updated_at=now,
    )
    user = User(
        id=uuid4(),
        business_id=business.id,
        full_name="Kumar",
        username="kumar123",
        email="kumar@example.com",
        phone="9876543211",
        password_hash="unused",
        role="superAdmin",
        status="active",
        created_at=now,
        updated_at=now,
    )

    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_user_repository] = lambda: _FakeUserRepository(
        {user.id: user}
    )
    application.dependency_overrides[get_business_repository] = (
        lambda: _FakeBusinessRepository({business.id: business})
    )
    return user, business


def test_get_settings_returns_the_caller_business_and_profile(
    client: TestClient,
    settings: Settings,
) -> None:
    user, business = _seed(client)

    response = client.get(
        "/api/v1/settings",
        headers=_bearer_header(settings, subject=str(user.id), business_id=str(business.id)),
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["user_profile"]["id"] == str(user.id)
    assert data["user_profile"]["display_name"] == "Kumar"
    assert data["business_profile"]["id"] == str(business.id)
    # `business_name` has a snake_case-or-camelCase dual fallback on the
    # mobile side, but `pinCode`/`businessType`/`logoPath` do not — those
    # three must be emitted as camelCase for the mobile client to parse them.
    assert data["business_profile"]["business_name"] == "Test Traders"
    assert data["business_profile"]["businessType"] == "financeCompany"
    assert "password" not in response.text
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_get_settings_404s_when_the_user_no_longer_exists(
    client: TestClient,
    settings: Settings,
) -> None:
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_user_repository] = lambda: _FakeUserRepository({})
    application.dependency_overrides[get_business_repository] = (
        lambda: _FakeBusinessRepository({})
    )

    response = client.get(
        "/api/v1/settings",
        headers=_bearer_header(settings, subject=str(uuid4()), business_id=str(uuid4())),
    )

    assert response.status_code == HTTPStatus.NOT_FOUND
    application.dependency_overrides.clear()


def test_update_profile_edits_the_callers_own_fields(
    client: TestClient,
    settings: Settings,
) -> None:
    user, business = _seed(client)

    response = client.put(
        "/api/v1/settings/profile",
        headers=_bearer_header(settings, subject=str(user.id), business_id=str(business.id)),
        json={"display_name": "Kumar Updated", "phone": "9000000000"},
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["display_name"] == "Kumar Updated"
    assert data["phone"] == "9000000000"
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_update_business_profile_edits_the_callers_business(
    client: TestClient,
    settings: Settings,
) -> None:
    user, business = _seed(client)

    response = client.put(
        "/api/v1/settings/business",
        headers=_bearer_header(settings, subject=str(user.id), business_id=str(business.id)),
        json={"business_name": "Renamed Traders", "pin_code": "600001"},
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["business_name"] == "Renamed Traders"
    assert data["pinCode"] == "600001"
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_update_business_profile_404s_for_an_unknown_business(
    client: TestClient,
    settings: Settings,
) -> None:
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_business_repository] = (
        lambda: _FakeBusinessRepository({})
    )

    response = client.put(
        "/api/v1/settings/business",
        headers=_bearer_header(settings, subject=str(uuid4()), business_id=str(uuid4())),
        json={"business_name": "Whatever"},
    )

    assert response.status_code == HTTPStatus.NOT_FOUND
    application.dependency_overrides.clear()


def test_update_preferences_echoes_submitted_values(client: TestClient) -> None:
    response = client.put(
        "/api/v1/settings/preferences",
        json={"language": "ta", "theme": "dark"},
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["language"] == "ta"
    assert data["theme"] == "dark"
