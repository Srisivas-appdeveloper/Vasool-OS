from collections.abc import Sequence
from uuid import UUID

from sqlalchemy import Select, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.base import Base


class AsyncRepository[ModelT: Base]:
    def __init__(self, session: AsyncSession, model_type: type[ModelT]) -> None:
        self._session = session
        self._model_type = model_type

    async def add(self, model: ModelT) -> ModelT:
        self._session.add(model)
        await self._session.flush()
        return model

    async def get(self, identifier: UUID) -> ModelT | None:
        return await self._session.get(self._model_type, identifier)

    async def list(self, *, offset: int = 0, limit: int = 100) -> Sequence[ModelT]:
        statement: Select[tuple[ModelT]] = select(self._model_type).offset(offset).limit(limit)
        result = await self._session.scalars(statement)
        return result.all()

    async def delete(self, model: ModelT) -> None:
        await self._session.delete(model)
        await self._session.flush()
