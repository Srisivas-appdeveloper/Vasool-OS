from collections.abc import Sequence
from uuid import UUID

from sqlalchemy import func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.user import User
from app.repositories.base import AsyncRepository


class UserRepository(AsyncRepository[User]):
    def __init__(self, session: AsyncSession) -> None:
        super().__init__(session, User)

    async def find_by_identifier(self, identifier: str) -> User | None:
        normalized = identifier.strip().lower()
        statement = select(User).where(
            or_(
                func.lower(User.username) == normalized,
                func.lower(User.email) == normalized,
                User.phone == identifier.strip(),
            )
        )
        result = await self._session.scalars(statement)
        return result.first()

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
    ) -> Sequence[User]:
        statement = (
            select(User)
            .where(User.business_id == business_id)
            .offset(offset)
            .limit(limit)
        )
        result = await self._session.scalars(statement)
        return result.all()
