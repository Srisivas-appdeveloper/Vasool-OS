from http import HTTPStatus

import pytest
from fastapi.testclient import TestClient

from app.api import health

REQUEST_ID_LENGTH = 32


def test_liveness_has_request_id_and_security_headers(client: TestClient) -> None:
    response = client.get("/health/live")

    assert response.status_code == HTTPStatus.OK
    assert response.json()["status"] == "ok"
    assert response.json()["service"] == "Vasool OS API"
    assert len(response.headers["x-request-id"]) == REQUEST_ID_LENGTH
    assert response.headers["x-content-type-options"] == "nosniff"
    assert response.headers["x-frame-options"] == "DENY"
    assert response.headers["cache-control"] == "no-store"


def test_valid_caller_request_id_is_preserved(client: TestClient) -> None:
    response = client.get(
        "/health/live",
        headers={"X-Request-ID": "request-12345678"},
    )

    assert response.headers["x-request-id"] == "request-12345678"


@pytest.mark.parametrize(
    ("postgres_ready", "redis_ready", "expected_status"),
    [
        (True, True, HTTPStatus.OK),
        (False, True, HTTPStatus.SERVICE_UNAVAILABLE),
    ],
)
def test_readiness_reports_dependency_state(
    client: TestClient,
    monkeypatch: pytest.MonkeyPatch,
    postgres_ready: bool,
    redis_ready: bool,
    expected_status: HTTPStatus,
) -> None:
    async def database_ready(_runtime: object) -> bool:
        return postgres_ready

    async def redis_ready_check(_runtime: object) -> bool:
        return redis_ready

    monkeypatch.setattr(health, "_database_ready", database_ready)
    monkeypatch.setattr(health, "_redis_ready", redis_ready_check)

    response = client.get("/health/ready")

    assert response.status_code == expected_status
    assert response.json()["checks"] == {
        "postgres": postgres_ready,
        "redis": redis_ready,
    }
