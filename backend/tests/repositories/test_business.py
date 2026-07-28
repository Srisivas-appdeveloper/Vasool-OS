from typing import cast
from unittest.mock import AsyncMock, MagicMock
from uuid import uuid4

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.business import Business
from app.repositories.business import BusinessRepository


async def test_add_persists_a_business_via_the_shared_repository_base() -> None:
    session = MagicMock(spec=AsyncSession)
    session.flush = AsyncMock()
    business = Business(
        id=uuid4(),
        name="Test Traders",
        business_type="financeCompany",
        phone="9876543210",
    )
    repository = BusinessRepository(cast(AsyncSession, session))

    result = await repository.add(business)

    assert result is business
    session.add.assert_called_once_with(business)
    session.flush.assert_awaited_once()
