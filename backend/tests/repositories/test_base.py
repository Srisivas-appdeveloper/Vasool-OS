from typing import cast
from unittest.mock import AsyncMock, MagicMock
from uuid import uuid4

from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base
from app.repositories.base import AsyncRepository


class ExampleModel(Base):
    __tablename__ = "test_example"

    id: Mapped[int] = mapped_column(primary_key=True)


EXPECTED_FLUSH_COUNT = 2


async def test_repository_add_get_list_and_delete() -> None:
    session = MagicMock(spec=AsyncSession)
    session.flush = AsyncMock()
    model = ExampleModel(id=1)
    session.get = AsyncMock(return_value=model)
    scalar_result = MagicMock()
    scalar_result.all.return_value = [model]
    session.scalars = AsyncMock(return_value=scalar_result)
    repository = AsyncRepository(cast(AsyncSession, session), ExampleModel)

    assert await repository.add(model) is model
    assert await repository.get(uuid4()) is model
    assert await repository.list(offset=2, limit=5) == [model]
    await repository.delete(model)

    session.add.assert_called_once_with(model)
    assert session.flush.await_count == EXPECTED_FLUSH_COUNT
    session.delete.assert_called_once_with(model)
