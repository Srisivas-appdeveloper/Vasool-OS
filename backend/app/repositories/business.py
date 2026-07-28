from sqlalchemy.ext.asyncio import AsyncSession

from app.models.business import Business
from app.repositories.base import AsyncRepository


class BusinessRepository(AsyncRepository[Business]):
    def __init__(self, session: AsyncSession) -> None:
        super().__init__(session, Business)
