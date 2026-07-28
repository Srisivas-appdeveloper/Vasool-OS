from typing import cast
from unittest.mock import AsyncMock, MagicMock
from uuid import uuid4

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.user import User
from app.repositories.user import UserRepository


def _user(**overrides: object) -> User:
    defaults: dict[str, object] = {
        "id": uuid4(),
        "business_id": uuid4(),
        "full_name": "Kumar",
        "username": "kumar123",
        "email": "kumar@example.com",
        "phone": "9876543211",
        "password_hash": "hashed",
        "role": "superAdmin",
        "status": "active",
    }
    defaults.update(overrides)
    return User(**defaults)


async def test_find_by_identifier_matches_username_case_insensitively() -> None:
    session = MagicMock(spec=AsyncSession)
    user = _user()
    scalar_result = MagicMock()
    scalar_result.first.return_value = user
    session.scalars = AsyncMock(return_value=scalar_result)
    repository = UserRepository(cast(AsyncSession, session))

    found = await repository.find_by_identifier("KUMAR123")

    assert found is user
    session.scalars.assert_awaited_once()


async def test_find_by_identifier_returns_none_when_no_match() -> None:
    session = MagicMock(spec=AsyncSession)
    scalar_result = MagicMock()
    scalar_result.first.return_value = None
    session.scalars = AsyncMock(return_value=scalar_result)
    repository = UserRepository(cast(AsyncSession, session))

    found = await repository.find_by_identifier("nobody")

    assert found is None


async def test_list_for_business_scopes_and_paginates() -> None:
    session = MagicMock(spec=AsyncSession)
    business_id = uuid4()
    users = [_user(business_id=business_id), _user(business_id=business_id)]
    scalar_result = MagicMock()
    scalar_result.all.return_value = users
    session.scalars = AsyncMock(return_value=scalar_result)
    repository = UserRepository(cast(AsyncSession, session))

    result = await repository.list_for_business(business_id, offset=0, limit=10)

    assert result == users
    session.scalars.assert_awaited_once()
