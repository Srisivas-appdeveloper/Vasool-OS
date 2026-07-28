from datetime import date
from typing import cast
from unittest.mock import AsyncMock, MagicMock
from uuid import uuid4

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.collection import Collection
from app.repositories.collection import CollectionRepository

PAID_AMOUNT_MINOR = 10000


def _collection(**overrides: object) -> Collection:
    defaults: dict[str, object] = {
        "id": uuid4(),
        "business_id": uuid4(),
        "customer_id": uuid4(),
        "collector_id": uuid4(),
        "collection_code": "COL-1",
        "status": "paid",
        "payment_method": "cash",
        "due_amount_minor": PAID_AMOUNT_MINOR,
        "paid_amount_minor": PAID_AMOUNT_MINOR,
        "remaining_amount_minor": 0,
        "scheduled_date": date(2026, 7, 28),
        "payload": {},
    }
    defaults.update(overrides)
    return Collection(**defaults)  # type: ignore[arg-type]


def _scalars_session(first: object = None, all_: list | None = None) -> MagicMock:
    session = MagicMock(spec=AsyncSession)
    scalar_result = MagicMock()
    scalar_result.first.return_value = first
    scalar_result.all.return_value = all_ or []
    session.scalars = AsyncMock(return_value=scalar_result)
    return session


async def test_get_for_business_returns_match() -> None:
    collection = _collection()
    session = _scalars_session(first=collection)
    repository = CollectionRepository(cast(AsyncSession, session))

    found = await repository.get_for_business(collection.business_id, collection.id)

    assert found is collection


async def test_list_for_business_applies_filters() -> None:
    collections = [_collection()]
    session = _scalars_session(all_=collections)
    repository = CollectionRepository(cast(AsyncSession, session))

    found = await repository.list_for_business(
        uuid4(), customer_id=uuid4(), scheduled_date=date(2026, 7, 28)
    )

    assert found == collections


async def test_count_for_business_returns_zero_default() -> None:
    session = MagicMock(spec=AsyncSession)
    session.scalar = AsyncMock(return_value=None)
    repository = CollectionRepository(cast(AsyncSession, session))

    assert await repository.count_for_business(uuid4()) == 0


async def test_save_inserts_when_missing() -> None:
    session = _scalars_session(first=None)
    session.flush = AsyncMock()
    repository = CollectionRepository(cast(AsyncSession, session))
    collection = _collection()

    saved = await repository.save(collection)

    assert saved is collection
    session.add.assert_called_once_with(collection)


async def test_save_updates_existing_row() -> None:
    existing = _collection(status="pending", paid_amount_minor=0)
    session = _scalars_session(first=existing)
    session.flush = AsyncMock()
    repository = CollectionRepository(cast(AsyncSession, session))
    incoming = _collection(
        id=existing.id,
        business_id=existing.business_id,
        status="paid",
        paid_amount_minor=PAID_AMOUNT_MINOR,
    )

    saved = await repository.save(incoming)

    assert saved is existing
    assert existing.status == "paid"
    assert existing.paid_amount_minor == PAID_AMOUNT_MINOR
    session.add.assert_not_called()


async def test_summary_for_business_aggregates() -> None:
    session = MagicMock(spec=AsyncSession)
    today_row = MagicMock()
    today_row.one.return_value = (25000, 3)
    month_row = MagicMock()
    month_row.one.return_value = (90000, 12)
    session.execute = AsyncMock(side_effect=[today_row, month_row])
    # Scalars in call order: today pending sum, today pending customers,
    # paid count, total count.
    session.scalar = AsyncMock(side_effect=[5000, 2, 2, 4])
    repository = CollectionRepository(cast(AsyncSession, session))

    summary = await repository.summary_for_business(
        uuid4(), today=date(2026, 7, 28), month_start=date(2026, 7, 1)
    )

    assert summary == {
        "today_target_minor": 30000,
        "today_collected_minor": 25000,
        "today_pending_minor": 5000,
        "progress_percentage": 83.33,
        "collection_rate": 83.33,
        "today_pending_customers_count": 2,
        "collections_this_month_minor": 90000,
        "success_rate_percentage": 50.0,
    }
