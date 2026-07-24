from datetime import UTC, datetime, timedelta

import pytest

from app.config import Settings
from app.core.errors import AuthenticationError
from app.security.jwt import TokenService, TokenType


def test_token_pair_contains_typed_access_and_refresh_claims() -> None:
    service = TokenService(_settings())
    pair, refresh_claims = service.create_pair(
        subject="user-1",
        roles=["owner"],
        business_id="business-1",
        device_id="device-1",
    )

    access = service.decode(pair.access_token, expected_type=TokenType.ACCESS)
    refresh = service.decode(pair.refresh_token, expected_type=TokenType.REFRESH)

    assert access.sub == "user-1"
    assert access.roles == ["owner"]
    assert access.business_id == "business-1"
    assert refresh.jti == refresh_claims.jti
    assert refresh.device_id == "device-1"
    assert pair.access_token_expires_at < pair.refresh_token_expires_at


def test_token_type_cannot_be_substituted() -> None:
    service = TokenService(_settings())
    pair, _ = service.create_pair(
        subject="user-1",
        roles=[],
        business_id=None,
        device_id=None,
    )

    with pytest.raises(AuthenticationError, match="type"):
        service.decode(pair.refresh_token, expected_type=TokenType.ACCESS)


def test_expired_token_is_rejected() -> None:
    service = TokenService(_settings())
    pair, _ = service.create_pair(
        subject="user-1",
        roles=[],
        business_id=None,
        device_id=None,
        now=datetime.now(UTC) - timedelta(days=60),
    )

    with pytest.raises(AuthenticationError, match="invalid or expired"):
        service.decode(pair.access_token, expected_type=TokenType.ACCESS)


def test_modified_token_is_rejected() -> None:
    service = TokenService(_settings())
    pair, _ = service.create_pair(
        subject="user-1",
        roles=[],
        business_id=None,
        device_id=None,
    )

    with pytest.raises(AuthenticationError):
        service.decode(f"{pair.access_token}tampered", expected_type=TokenType.ACCESS)


def _settings() -> Settings:
    return Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-secret-that-is-longer-than-thirty-two-characters",
    )
