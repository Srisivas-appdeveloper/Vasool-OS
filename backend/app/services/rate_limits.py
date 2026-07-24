from collections.abc import Awaitable
from dataclasses import dataclass
from typing import Any, cast

from redis.asyncio import Redis

from app.config import Settings


@dataclass(frozen=True, slots=True)
class RateLimitDecision:
    allowed: bool
    remaining: int
    retry_after_seconds: int


class RedisFixedWindowRateLimiter:
    _script = """
    local current = redis.call('INCR', KEYS[1])
    if current == 1 then
      redis.call('EXPIRE', KEYS[1], ARGV[1])
    end
    local ttl = redis.call('TTL', KEYS[1])
    return {current, ttl}
    """

    def __init__(self, redis: Redis, settings: Settings) -> None:
        self._redis = redis
        self._prefix = f"{settings.redis_key_prefix}:rate"
        self._limit = settings.rate_limit_requests
        self._window = settings.rate_limit_window_seconds

    async def check(self, identity: str) -> RateLimitDecision:
        result = await cast(
            Awaitable[list[Any]],
            self._redis.eval(
                self._script,
                1,
                f"{self._prefix}:{identity}",
                str(self._window),
            ),
        )
        count, ttl = int(result[0]), max(1, int(result[1]))
        return RateLimitDecision(
            allowed=count <= self._limit,
            remaining=max(0, self._limit - count),
            retry_after_seconds=ttl,
        )
