from collections.abc import Sequence
from datetime import date
from uuid import UUID

from sqlalchemy import delete, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.collection import Collection
from app.repositories.base import AsyncRepository


class CollectionRepository(AsyncRepository[Collection]):
    def __init__(self, session: AsyncSession) -> None:
        super().__init__(session, Collection)

    async def get_for_business(self, business_id: UUID, collection_id: UUID) -> Collection | None:
        statement = select(Collection).where(
            Collection.business_id == business_id,
            Collection.id == collection_id,
        )
        result = await self._session.scalars(statement)
        return result.first()

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
        customer_id: UUID | None = None,
        scheduled_date: date | None = None,
        include_deleted: bool = False,
    ) -> Sequence[Collection]:
        statement = select(Collection).where(Collection.business_id == business_id)
        if not include_deleted:
            statement = statement.where(Collection.deleted_at.is_(None))
        if customer_id is not None:
            statement = statement.where(Collection.customer_id == customer_id)
        if scheduled_date is not None:
            statement = statement.where(Collection.scheduled_date == scheduled_date)
        statement = (
            statement.order_by(Collection.scheduled_date, Collection.created_at)
            .offset(offset)
            .limit(limit)
        )
        result = await self._session.scalars(statement)
        return result.all()

    async def count_for_business(
        self,
        business_id: UUID,
        *,
        customer_id: UUID | None = None,
        scheduled_date: date | None = None,
        include_deleted: bool = False,
    ) -> int:
        statement = (
            select(func.count())
            .select_from(Collection)
            .where(Collection.business_id == business_id)
        )
        if not include_deleted:
            statement = statement.where(Collection.deleted_at.is_(None))
        if customer_id is not None:
            statement = statement.where(Collection.customer_id == customer_id)
        if scheduled_date is not None:
            statement = statement.where(Collection.scheduled_date == scheduled_date)
        result = await self._session.scalar(statement)
        return result or 0

    async def delete_for_customer(self, business_id: UUID, customer_id: UUID) -> Sequence[UUID]:
        """Hard-delete every collection belonging to a customer (cascade delete)."""
        ids_statement = select(Collection.id).where(
            Collection.business_id == business_id,
            Collection.customer_id == customer_id,
        )
        deleted_ids = (await self._session.scalars(ids_statement)).all()
        if not deleted_ids:
            return deleted_ids
        await self._session.execute(
            delete(Collection)
            .where(Collection.id.in_(deleted_ids))
            .execution_options(synchronize_session=False)
        )
        return deleted_ids

    async def save(self, collection: Collection) -> Collection:
        """Insert or update by client-supplied id (idempotent sync upsert)."""
        existing = await self.get_for_business(collection.business_id, collection.id)
        if existing is None:
            return await self.add(collection)
        existing.customer_id = collection.customer_id
        existing.collector_id = collection.collector_id
        existing.collection_code = collection.collection_code
        existing.status = collection.status
        existing.payment_method = collection.payment_method
        existing.due_amount_minor = collection.due_amount_minor
        existing.paid_amount_minor = collection.paid_amount_minor
        existing.remaining_amount_minor = collection.remaining_amount_minor
        existing.scheduled_date = collection.scheduled_date
        existing.payment_date = collection.payment_date
        existing.payload = collection.payload
        existing.deleted_at = collection.deleted_at
        await self._session.flush()
        return existing

    async def summary_for_business(
        self,
        business_id: UUID,
        *,
        today: date,
        month_start: date,
    ) -> dict[str, int | float]:
        """Aggregate collection figures for the dashboard."""
        base = select(
            func.coalesce(func.sum(Collection.paid_amount_minor), 0),
            func.count(),
        ).where(
            Collection.business_id == business_id,
            Collection.deleted_at.is_(None),
        )

        today_row = (
            await self._session.execute(base.where(Collection.scheduled_date == today))
        ).one()
        today_collected = int(today_row[0])

        pending_statement = select(
            func.coalesce(func.sum(Collection.remaining_amount_minor), 0)
        ).where(
            Collection.business_id == business_id,
            Collection.deleted_at.is_(None),
            Collection.scheduled_date == today,
            Collection.status.in_(["pending", "partial", "missed"]),
        )
        today_pending = int(await self._session.scalar(pending_statement) or 0)

        pending_customers_statement = select(
            func.count(func.distinct(Collection.customer_id))
        ).where(
            Collection.business_id == business_id,
            Collection.deleted_at.is_(None),
            Collection.scheduled_date == today,
            Collection.status.in_(["pending", "partial", "missed"]),
        )
        today_pending_customers = int(await self._session.scalar(pending_customers_statement) or 0)

        month_row = (
            await self._session.execute(base.where(Collection.scheduled_date >= month_start))
        ).one()
        month_collected = int(month_row[0])

        paid_count_statement = (
            select(func.count())
            .select_from(Collection)
            .where(
                Collection.business_id == business_id,
                Collection.deleted_at.is_(None),
                Collection.status == "paid",
            )
        )
        paid_count = int(await self._session.scalar(paid_count_statement) or 0)

        total_statement = (
            select(func.count())
            .select_from(Collection)
            .where(
                Collection.business_id == business_id,
                Collection.deleted_at.is_(None),
            )
        )
        total_count = int(await self._session.scalar(total_statement) or 0)

        today_target = today_collected + today_pending
        progress_percentage = (today_collected / today_target * 100.0) if today_target > 0 else 0.0
        collection_rate = (today_collected / today_target * 100.0) if today_target > 0 else 0.0
        success_rate = (paid_count / total_count * 100.0) if total_count else 0.0

        return {
            "today_target_minor": today_target,
            "today_collected_minor": today_collected,
            "today_pending_minor": today_pending,
            "progress_percentage": round(progress_percentage, 2),
            "collection_rate": round(collection_rate, 2),
            "today_pending_customers_count": today_pending_customers,
            "collections_this_month_minor": month_collected,
            "success_rate_percentage": round(success_rate, 2),
        }
