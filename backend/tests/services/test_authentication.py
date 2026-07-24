from datetime import datetime

import pytest

from app.config import Settings
from app.core.errors import AuthenticationError
from app.security.jwt import TokenService
from app.security.passwords import PasswordHasher
from app.services.authentication import AuthenticationService


class MemoryRefreshTokenStore:
    def __init__(self) -> None:
        self.tokens: set[str] = set()

    async def register(
        self,
        *,
        jti: str,
        subject: str,
        device_id: str | None,
        expires_at: datetime,
    ) -> None:
        del subject, device_id, expires_at
        self.tokens.add(jti)

    async def consume(self, *, jti: str) -> bool:
        if jti not in self.tokens:
            return False
        self.tokens.remove(jti)
        return True

    async def revoke(self, *, jti: str) -> None:
        self.tokens.discard(jti)


@pytest.fixture
def service() -> AuthenticationService:
    hasher = PasswordHasher(rounds=4)
    settings = Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-secret-that-is-longer-than-thirty-two-characters",
        development_login_enabled=True,
        development_login_password_hash=hasher.hash("VasoolDev#2026"),
    )
    return AuthenticationService(
        TokenService(settings),
        MemoryRefreshTokenStore(),
        settings,
        hasher,
    )


async def test_development_login_issues_device_bound_session(
    service: AuthenticationService,
) -> None:
    user, pair = await service.login(
        identifier="OWNER@VASOOL.LOCAL",
        password="VasoolDev#2026",
        device_id="device-123",
    )

    assert user.display_name == "Vasool Owner"
    assert user.roles == ("owner",)
    assert pair.business_id == user.business_id


async def test_development_login_rejects_invalid_password(
    service: AuthenticationService,
) -> None:
    with pytest.raises(AuthenticationError, match="identifier or password"):
        await service.login(
            identifier="owner@vasool.local",
            password="incorrect-password",
            device_id="device-123",
        )


async def test_refresh_rotates_token_and_rejects_replay(
    service: AuthenticationService,
) -> None:
    initial = await service.issue_tokens(
        subject="user-1",
        roles=["collector"],
        business_id="business-1",
        device_id="device-1",
    )

    rotated = await service.refresh(initial.refresh_token)

    assert rotated.refresh_token != initial.refresh_token
    with pytest.raises(AuthenticationError, match="revoked or already used"):
        await service.refresh(initial.refresh_token)


async def test_logout_revokes_refresh_token(
    service: AuthenticationService,
) -> None:
    pair = await service.issue_tokens(
        subject="user-1",
        roles=[],
        business_id=None,
        device_id=None,
    )

    await service.logout(pair.refresh_token)

    with pytest.raises(AuthenticationError):
        await service.refresh(pair.refresh_token)


async def test_refresh_rejects_a_different_device(
    service: AuthenticationService,
) -> None:
    pair = await service.issue_tokens(
        subject="user-1",
        roles=["owner"],
        business_id="business-1",
        device_id="device-123",
    )

    with pytest.raises(AuthenticationError, match="not valid for this device"):
        await service.refresh(pair.refresh_token, device_id="device-456")
