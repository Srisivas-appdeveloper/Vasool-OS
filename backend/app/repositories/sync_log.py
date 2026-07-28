from collections.abc import Sequence
from uuid import UUID

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.sync_log import SyncLog
from app.repositories.base import AsyncRepository


class SyncLogRepository(AsyncRepository[SyncLog]):
    def __init__(self, session: AsyncSession) -> None:
        super().__init__(session, SyncLog)

    async def delete_for_entities(
        self,
        business_id: UUID,
        entity_type: str,
        entity_ids: Sequence[str],
    ) -> int:
        """Purge sync-tracking rows for entities that no longer exist."""
        if not entity_ids:
            return 0
        ids_statement = select(SyncLog.id).where(
            SyncLog.business_id == business_id,
            SyncLog.entity_type == entity_type,
            SyncLog.entity_id.in_(entity_ids),
        )
        matching_ids = (await self._session.scalars(ids_statement)).all()
        if not matching_ids:
            return 0
        await self._session.execute(
            delete(SyncLog)
            .where(SyncLog.id.in_(matching_ids))
            .execution_options(synchronize_session=False)
        )
        return len(matching_ids)
