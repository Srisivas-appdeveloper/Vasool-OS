import hashlib
import json
from datetime import UTC, datetime
from typing import Protocol

from redis.asyncio import Redis

from app.config import Settings


class RefreshTokenStore(Protocol):
    async def register(
        self,
        *,
        jti: str,
        subject: str,
        device_id: str | None,
        expires_at: datetime,
    ) -> None: ...

    async def consume(self, *, jti: str) -> bool: ...

    async def revoke(self, *, jti: str) -> None: ...


class RedisRefreshTokenStore:
    def __init__(self, redis: Redis, settings: Settings) -> None:
        self._redis = redis
        self._prefix = f"{settings.redis_key_prefix}:refresh"

    async def register(
        self,
        *,
        jti: str,
        subject: str,
        device_id: str | None,
        expires_at: datetime,
    ) -> None:
        ttl = max(1, int((expires_at - datetime.now(UTC)).total_seconds()))
        payload = json.dumps(
            {"subject": subject, "device_id": device_id},
            separators=(",", ":"),
        )
        await self._redis.set(self._key(jti), payload, ex=ttl, nx=True)

    async def consume(self, *, jti: str) -> bool:
        return await self._redis.getdel(self._key(jti)) is not None

    async def revoke(self, *, jti: str) -> None:
        await self._redis.delete(self._key(jti))

    def _key(self, jti: str) -> str:
        digest = hashlib.sha256(jti.encode("utf-8")).hexdigest()
        return f"{self._prefix}:{digest}"
