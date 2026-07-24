from datetime import UTC, datetime, timedelta
from http import HTTPStatus
from typing import cast

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.dependencies.services import get_authentication_service
from app.security.jwt import TokenPair


def test_malformed_refresh_request_never_echoes_token(client: TestClient) -> None:
    secret = "tiny-secret"

    response = client.post(
        "/api/v1/authentication/refresh",
        json={"refresh_token": secret},
    )

    assert response.status_code == HTTPStatus.UNPROCESSABLE_ENTITY
    body = response.json()
    assert body["error"]["code"] == "request_validation_failed"
    assert secret not in response.text
    assert body["request_id"] == response.headers["x-request-id"]


def test_invalid_refresh_token_has_standard_error_shape(client: TestClient) -> None:
    response = client.post(
        "/api/v1/authentication/refresh",
        json={"refresh_token": "not-a-valid-token-but-long-enough"},
    )

    assert response.status_code == HTTPStatus.UNAUTHORIZED
    body = response.json()
    assert body["error"]["code"] == "authentication_failed"
    assert body["request_id"] == response.headers["x-request-id"]
    assert response.headers["www-authenticate"] == "Bearer"


class StubAuthenticationService:
    def __init__(self) -> None:
        self.refreshed_with: str | None = None
        self.logged_out_with: str | None = None

    async def refresh(self, refresh_token: str) -> TokenPair:
        self.refreshed_with = refresh_token
        now = datetime.now(UTC)
        return TokenPair(
            access_token="new-access",
            refresh_token="new-refresh",
            access_token_expires_at=now + timedelta(minutes=15),
            refresh_token_expires_at=now + timedelta(days=30),
        )

    async def logout(self, refresh_token: str) -> None:
        self.logged_out_with = refresh_token


def test_refresh_route_delegates_to_authentication_service(client: TestClient) -> None:
    service = StubAuthenticationService()
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_authentication_service] = lambda: service
    token = "refresh-token-long-enough-for-validation"

    response = client.post(
        "/api/v1/authentication/refresh",
        json={"refresh_token": token},
    )

    assert response.status_code == HTTPStatus.OK
    assert response.json()["data"]["access_token"] == "new-access"
    assert service.refreshed_with == token
    application.dependency_overrides.clear()


def test_logout_route_revokes_token(client: TestClient) -> None:
    service = StubAuthenticationService()
    application = cast(FastAPI, client.app)
    application.dependency_overrides[get_authentication_service] = lambda: service
    token = "refresh-token-long-enough-for-validation"

    response = client.post(
        "/api/v1/authentication/logout",
        json={"refresh_token": token},
    )

    assert response.status_code == HTTPStatus.OK
    assert response.json()["data"] == {"revoked": True}
    assert service.logged_out_with == token
    application.dependency_overrides.clear()
