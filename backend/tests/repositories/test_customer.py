from typing import cast
from unittest.mock import AsyncMock, MagicMock
from uuid import uuid4

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.customer import Customer, Loan
from app.repositories.customer import CustomerRepository, LoanRepository

ACTIVE_COUNT = 3
NEW_OUTSTANDING_MINOR = 500000


def _customer(**overrides: object) -> Customer:
    defaults: dict[str, object] = {
        "id": uuid4(),
        "business_id": uuid4(),
        "customer_code": "C1",
        "full_name": "Ramesh",
        "mobile_number": "9876543210",
        "status": "active",
        "outstanding_amount_minor": 100,
        "payload": {"fullName": "Ramesh"},
    }
    defaults.update(overrides)
    return Customer(**defaults)  # type: ignore[arg-type]


def _loan(**overrides: object) -> Loan:
    defaults: dict[str, object] = {
        "id": uuid4(),
        "business_id": uuid4(),
        "customer_id": uuid4(),
        "loan_amount_minor": 1000000,
        "interest_type": "flat",
        "interest_rate_basis_points": 1200,
        "collection_type": "daily",
        "collection_amount_minor": 10000,
        "outstanding_amount_minor": 900000,
        "total_paid_minor": 100000,
        "balance_minor": 900000,
        "payload": {},
    }
    defaults.update(overrides)
    return Loan(**defaults)  # type: ignore[arg-type]


def _scalars_session(first: object = None, all_: list | None = None) -> MagicMock:
    session = MagicMock(spec=AsyncSession)
    scalar_result = MagicMock()
    scalar_result.first.return_value = first
    scalar_result.all.return_value = all_ or []
    session.scalars = AsyncMock(return_value=scalar_result)
    return session


async def test_get_for_business_returns_match() -> None:
    customer = _customer()
    session = _scalars_session(first=customer)
    repository = CustomerRepository(cast(AsyncSession, session))

    found = await repository.get_for_business(customer.business_id, customer.id)

    assert found is customer
    session.scalars.assert_awaited_once()


async def test_list_for_business_applies_filters() -> None:
    customers = [_customer(), _customer()]
    session = _scalars_session(all_=customers)
    repository = CustomerRepository(cast(AsyncSession, session))

    found = await repository.list_for_business(uuid4(), search="ram")

    assert found == customers
    session.scalars.assert_awaited_once()


async def test_count_for_business_returns_zero_default() -> None:
    session = MagicMock(spec=AsyncSession)
    session.scalar = AsyncMock(return_value=None)
    repository = CustomerRepository(cast(AsyncSession, session))

    assert await repository.count_for_business(uuid4()) == 0


async def test_save_inserts_when_missing() -> None:
    session = _scalars_session(first=None)
    session.flush = AsyncMock()
    repository = CustomerRepository(cast(AsyncSession, session))
    customer = _customer()

    saved = await repository.save(customer)

    assert saved is customer
    session.add.assert_called_once_with(customer)


async def test_save_updates_existing_row() -> None:
    existing = _customer(full_name="Old")
    session = _scalars_session(first=existing)
    session.flush = AsyncMock()
    repository = CustomerRepository(cast(AsyncSession, session))
    incoming = _customer(id=existing.id, business_id=existing.business_id, full_name="New")

    saved = await repository.save(incoming)

    assert saved is existing
    assert existing.full_name == "New"
    session.add.assert_not_called()


async def test_count_active_for_business() -> None:
    session = MagicMock(spec=AsyncSession)
    session.scalar = AsyncMock(return_value=ACTIVE_COUNT)
    repository = CustomerRepository(cast(AsyncSession, session))

    assert await repository.count_active_for_business(uuid4()) == ACTIVE_COUNT


async def test_loan_save_for_customer_upserts() -> None:
    existing = _loan()
    session = _scalars_session(first=existing)
    session.flush = AsyncMock()
    repository = LoanRepository(cast(AsyncSession, session))
    incoming = _loan(
        business_id=existing.business_id,
        customer_id=existing.customer_id,
        outstanding_amount_minor=NEW_OUTSTANDING_MINOR,
    )

    saved = await repository.save_for_customer(incoming)

    assert saved is existing
    assert existing.outstanding_amount_minor == NEW_OUTSTANDING_MINOR


async def test_loan_save_for_customer_inserts_when_missing() -> None:
    session = _scalars_session(first=None)
    session.flush = AsyncMock()
    repository = LoanRepository(cast(AsyncSession, session))
    loan = _loan()

    saved = await repository.save_for_customer(loan)

    assert saved is loan
    session.add.assert_called_once_with(loan)


async def test_loan_list_for_business() -> None:
    loans = [_loan()]
    session = _scalars_session(all_=loans)
    repository = LoanRepository(cast(AsyncSession, session))

    found = await repository.list_for_business(uuid4())

    assert found == loans


async def test_loan_summary_for_business() -> None:
    session = MagicMock(spec=AsyncSession)
    row = (1400000, 2)
    execute_result = MagicMock()
    execute_result.one.return_value = row
    session.execute = AsyncMock(return_value=execute_result)
    session.scalar = AsyncMock(return_value=1)
    repository = LoanRepository(cast(AsyncSession, session))

    summary = await repository.summary_for_business(uuid4())

    assert summary == {
        "outstanding_amount_minor": 1400000,
        "active_loans_count": 1,
        "completed_loans_count": 1,
    }


async def test_loan_get_for_customer() -> None:
    loan = _loan()
    session = _scalars_session(first=loan)
    repository = LoanRepository(cast(AsyncSession, session))

    found = await repository.get_for_customer(loan.business_id, loan.customer_id)

    assert found is loan
