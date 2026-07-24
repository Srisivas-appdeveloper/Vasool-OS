from redis.asyncio import Redis

from app.config import Settings
from app.database import Database


class Runtime:
    def __init__(self, settings: Settings) -> None:
        self.settings = settings
        self.database = Database(settings)
        self.redis: Redis = Redis.from_url(
            settings.redis_url,
            encoding="utf-8",
            decode_responses=True,
        )

    async def close(self) -> None:
        await self.redis.aclose()
        await self.database.close()
