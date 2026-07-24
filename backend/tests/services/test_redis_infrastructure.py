from datetime import UTC, datetime, timedelta
from typing import Any, cast

from redis.asyncio import Redis

from app.config import Settings
from app.services.rate_limits import RedisFixedWindowRateLimiter
from app.services.refresh_tokens import RedisRefreshTokenStore

EXPECTED_REMAINING = 117
EXPECTED_RETRY_SECONDS = 42


class FakeRedis:
    def __init__(self) -> None:
        self.values: dict[str, str] = {}
        self.last_ttl: int | None = None
        self.eval_result: list[int] = [1, 60]

    async def set(
        self,
        key: str,
        value: str,
        *,
        ex: int,
        nx: bool,
    ) -> bool:
        assert nx is True
        self.values[key] = value
        self.last_ttl = ex
        return True

    async def getdel(self, key: str) -> str | None:
        return self.values.pop(key, None)

    async def delete(self, key: str) -> int:
        return int(self.values.pop(key, None) is not None)

    async def eval(self, *_args: Any) -> list[int]:
        return self.eval_result


async def test_redis_refresh_store_hashes_keys_and_consumes_once() -> None:
    redis = FakeRedis()
    store = RedisRefreshTokenStore(cast(Redis, redis), _settings())

    await store.register(
        jti="plain-jti",
        subject="user-1",
        device_id="device-1",
        expires_at=datetime.now(UTC) + timedelta(hours=1),
    )

    key = next(iter(redis.values))
    assert "plain-jti" not in key
    assert redis.last_ttl is not None
    assert redis.last_ttl > 0
    assert await store.consume(jti="plain-jti")
    assert not await store.consume(jti="plain-jti")


async def test_redis_refresh_store_can_revoke() -> None:
    redis = FakeRedis()
    store = RedisRefreshTokenStore(cast(Redis, redis), _settings())
    await store.register(
        jti="jti",
        subject="user-1",
        device_id=None,
        expires_at=datetime.now(UTC) + timedelta(minutes=1),
    )

    await store.revoke(jti="jti")

    assert not redis.values


async def test_rate_limiter_returns_remaining_and_retry_window() -> None:
    redis = FakeRedis()
    redis.eval_result = [3, 42]
    limiter = RedisFixedWindowRateLimiter(cast(Redis, redis), _settings())

    decision = await limiter.check("identity")

    assert decision.allowed
    assert decision.remaining == EXPECTED_REMAINING
    assert decision.retry_after_seconds == EXPECTED_RETRY_SECONDS


def _settings() -> Settings:
    return Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-secret-that-is-longer-than-thirty-two-characters",
    )
