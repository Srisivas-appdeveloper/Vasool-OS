from datetime import UTC, datetime, timedelta
from http import HTTPStatus
from typing import cast

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.dependencies.services import get_authentication_service
from app.security.jwt import TokenPair
from app.services.authentication import AuthenticatedUser


def test_malformed_refresh_request_never_echoes_token(client: TestClient) -> None:
    secret = "tiny-secret"

    response = client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": secret, "device_id": "device-123"},
    )

    assert response.status_code == HTTPStatus.UNPROCESSABLE_ENTITY
    body = response.json()
    assert body["error"]["code"] == "request_validation_failed"
    assert secret not in response.text
    assert body["request_id"] == response.headers["x-request-id"]


def test_invalid_refresh_token_has_standard_error_shape(client: TestClient) -> None:
    response = client.post(
        "/api/v1/auth/refresh",
        json={
            "refresh_token": "not-a-valid-token-but-long-enough",
            "device_id": "device-123",
        },
    )

    assert response.status_code == HTTPStatus.UNAUTHORIZED
    body = response.json()
    assert body["error"]["code"] == "authentication_failed"
    assert body["request_id"] == response.headers["x-request-id"]
    assert response.headers["www-authenticate"] == "Bearer"


class StubAuthenticationService:
    def __init__(self) -> None:
        self.refreshed_with: tuple[str, str | None] | None = None
        self.logged_out_with: tuple[str, str | None] | None = None
        self.registered_with: dict[str, object] | None = None

    async def login(
        self,
        *,
        identifier: str,
        password: str,
        device_id: str,
    ) -> tuple[AuthenticatedUser, TokenPair]:
        del password, device_id
        now = datetime.now(UTC)
        user = AuthenticatedUser(
            id="user-1",
            display_name="Vasool Owner",
            business_id="business-1",
            email=identifier,
            phone="9876543210",
            roles=("owner",),
        )
        return user, TokenPair(
            access_token="new-access",
            refresh_token="new-refresh",
            access_token_expires_at=now + timedelta(minutes=15),
            refresh_token_expires_at=now + timedelta(days=30),
            business_id=user.business_id,
        )

    async def register_business(
        self,
        **kwargs: object,
    ) -> tuple[AuthenticatedUser, TokenPair]:
        self.registered_with = kwargs
        now = datetime.now(UTC)
        user = AuthenticatedUser(
            id="user-1",
            display_name=str(kwargs["full_name"]),
            business_id="business-1",
            email=str(kwargs.get("admin_email") or ""),
            phone=str(kwargs["admin_mobile"]),
            roles=("superAdmin",),
        )
        return user, TokenPair(
            access_token="new-access",
            refresh_token="new-refresh",
            access_token_expires_at=now + timedelta(minutes=15),
            refresh_token_expires_at=now + timedelta(days=30),
            business_id=user.business_id,
        )

    async def refresh(
        self,
        refresh_token: str,
        *,
        device_id: str | None = None,
    ) -> TokenPair:
        self.refreshed_with = (refresh_token, device_id)
        now = datetime.now(UTC)
        return TokenPair(
            access_token="new-access",
            refresh_token="new-refresh",
            access_token_expires_at=now + timedelta(minutes=15),
            refresh_token_expires_at=now + timedelta(days=30),
        )

    async def logout(
        self,
        refresh_token: str,
        *,
        device_id: str | None = None,
    ) -> None:
        self.logged_out_with = (refresh_token, device_id)


def test_login_returns_mobile_compatible_session(client: TestClient) -> None:
    service = StubAuthenticationService()
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_authentication_service] = lambda: service

    response = client.post(
        "/api/v1/auth/login",
        json={
            "identifier": "owner@vasool.local",
            "password": "VasoolDev#2026",
            "device_id": "device-123",
        },
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["user"]["roles"] == ["owner"]
    assert data["tokens"]["business_id"] == "business-1"
    assert "password" not in response.text
    application.dependency_overrides.clear()


def test_register_route_returns_mobile_compatible_session(client: TestClient) -> None:
    service = StubAuthenticationService()
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_authentication_service] = lambda: service

    response = client.post(
        "/api/v1/auth/register",
        json={
            "business_name": "Test Traders",
            "business_type": "financeCompany",
            "business_mobile": "9876543210",
            "full_name": "Kumar",
            "admin_mobile": "9876543211",
            "username": "kumar123",
            "password": "Sup3r!Secret",
            "device_id": "device-123",
        },
    )

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["user"]["roles"] == ["superAdmin"]
    assert data["user"]["display_name"] == "Kumar"
    assert "password" not in response.text
    assert service.registered_with is not None
    assert service.registered_with["username"] == "kumar123"
    application.dependency_overrides.clear()


def test_refresh_route_delegates_to_authentication_service(client: TestClient) -> None:
    service = StubAuthenticationService()
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_authentication_service] = lambda: service
    token = "refresh-token-long-enough-for-validation"

    response = client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": token, "device_id": "device-123"},
    )

    assert response.status_code == HTTPStatus.OK
    assert response.json()["data"]["access_token"] == "new-access"
    assert service.refreshed_with == (token, "device-123")
    application.dependency_overrides.clear()


def test_logout_route_revokes_token(client: TestClient) -> None:
    service = StubAuthenticationService()
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_authentication_service] = lambda: service
    token = "refresh-token-long-enough-for-validation"

    response = client.post(
        "/api/v1/auth/logout",
        json={"refresh_token": token, "device_id": "device-123"},
    )

    assert response.status_code == HTTPStatus.OK
    assert response.json()["data"] == {"revoked": True}
    assert service.logged_out_with == (token, "device-123")
    application.dependency_overrides.clear()
