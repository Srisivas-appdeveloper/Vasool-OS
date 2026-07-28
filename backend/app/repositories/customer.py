from collections.abc import Sequence
from uuid import UUID

from sqlalchemy import func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.customer import Customer, Loan
from app.repositories.base import AsyncRepository


class CustomerRepository(AsyncRepository[Customer]):
    def __init__(self, session: AsyncSession) -> None:
        super().__init__(session, Customer)

    async def get_for_business(self, business_id: UUID, customer_id: UUID) -> Customer | None:
        statement = select(Customer).where(
            Customer.business_id == business_id,
            Customer.id == customer_id,
        )
        result = await self._session.scalars(statement)
        return result.first()

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
        search: str | None = None,
        include_deleted: bool = False,
    ) -> Sequence[Customer]:
        statement = select(Customer).where(Customer.business_id == business_id)
        if not include_deleted:
            statement = statement.where(Customer.deleted_at.is_(None))
        if search and search.strip():
            pattern = f"%{search.strip().lower()}%"
            statement = statement.where(
                or_(
                    func.lower(Customer.full_name).like(pattern),
                    func.lower(Customer.customer_code).like(pattern),
                    Customer.mobile_number.like(f"%{search.strip()}%"),
                )
            )
        statement = statement.order_by(Customer.created_at).offset(offset).limit(limit)
        result = await self._session.scalars(statement)
        return result.all()

    async def count_for_business(
        self,
        business_id: UUID,
        *,
        search: str | None = None,
        include_deleted: bool = False,
    ) -> int:
        statement = (
            select(func.count()).select_from(Customer).where(Customer.business_id == business_id)
        )
        if not include_deleted:
            statement = statement.where(Customer.deleted_at.is_(None))
        if search and search.strip():
            pattern = f"%{search.strip().lower()}%"
            statement = statement.where(
                or_(
                    func.lower(Customer.full_name).like(pattern),
                    func.lower(Customer.customer_code).like(pattern),
                    Customer.mobile_number.like(f"%{search.strip()}%"),
                )
            )
        result = await self._session.scalar(statement)
        return result or 0

    async def save(self, customer: Customer) -> Customer:
        """Insert or update by client-supplied id (idempotent sync upsert)."""
        existing = await self.get_for_business(customer.business_id, customer.id)
        if existing is None:
            return await self.add(customer)
        existing.customer_code = customer.customer_code
        existing.full_name = customer.full_name
        existing.mobile_number = customer.mobile_number
        existing.status = customer.status
        existing.outstanding_amount_minor = customer.outstanding_amount_minor
        existing.payload = customer.payload
        existing.deleted_at = customer.deleted_at
        existing.deleted_by = customer.deleted_by
        await self._session.flush()
        return existing

    async def count_active_for_business(self, business_id: UUID) -> int:
        statement = (
            select(func.count())
            .select_from(Customer)
            .where(
                Customer.business_id == business_id,
                Customer.deleted_at.is_(None),
                Customer.status == "active",
            )
        )
        result = await self._session.scalar(statement)
        return result or 0


class LoanRepository(AsyncRepository[Loan]):
    def __init__(self, session: AsyncSession) -> None:
        super().__init__(session, Loan)

    async def get_for_customer(self, business_id: UUID, customer_id: UUID) -> Loan | None:
        statement = select(Loan).where(
            Loan.business_id == business_id,
            Loan.customer_id == customer_id,
        )
        result = await self._session.scalars(statement)
        return result.first()

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
    ) -> Sequence[Loan]:
        statement = (
            select(Loan)
            .where(Loan.business_id == business_id)
            .order_by(Loan.created_at)
            .offset(offset)
            .limit(limit)
        )
        result = await self._session.scalars(statement)
        return result.all()

    async def save_for_customer(self, loan: Loan) -> Loan:
        """Upsert the single loan belonging to a customer."""
        existing = await self.get_for_customer(loan.business_id, loan.customer_id)
        if existing is None:
            return await self.add(loan)
        existing.loan_amount_minor = loan.loan_amount_minor
        existing.interest_type = loan.interest_type
        existing.interest_rate_basis_points = loan.interest_rate_basis_points
        existing.start_date = loan.start_date
        existing.end_date = loan.end_date
        existing.collection_type = loan.collection_type
        existing.collection_amount_minor = loan.collection_amount_minor
        existing.outstanding_amount_minor = loan.outstanding_amount_minor
        existing.total_paid_minor = loan.total_paid_minor
        existing.balance_minor = loan.balance_minor
        existing.payload = loan.payload
        await self._session.flush()
        return existing

    async def delete_for_customer(self, business_id: UUID, customer_id: UUID) -> int:
        """Hard-delete the customer's loan, if one exists (cascade delete)."""
        loan = await self.get_for_customer(business_id, customer_id)
        if loan is None:
            return 0
        await self.delete(loan)
        return 1

    async def summary_for_business(self, business_id: UUID) -> dict[str, int]:
        """Aggregate loan figures for the dashboard."""
        statement = select(
            func.coalesce(func.sum(Loan.outstanding_amount_minor), 0),
            func.count(),
        ).where(Loan.business_id == business_id)
        row = (await self._session.execute(statement)).one()
        outstanding, total = int(row[0]), int(row[1])

        active_statement = (
            select(func.count())
            .select_from(Loan)
            .where(
                Loan.business_id == business_id,
                Loan.outstanding_amount_minor > 0,
            )
        )
        active = await self._session.scalar(active_statement)
        active_count = active or 0
        return {
            "outstanding_amount_minor": outstanding,
            "active_loans_count": active_count,
            "completed_loans_count": total - active_count,
        }
