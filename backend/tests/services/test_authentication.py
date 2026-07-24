from datetime import datetime

import pytest

from app.config import Settings
from app.core.errors import AuthenticationError
from app.security.jwt import TokenService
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
    settings = Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-secret-that-is-longer-than-thirty-two-characters",
    )
    return AuthenticationService(TokenService(settings), MemoryRefreshTokenStore())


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
