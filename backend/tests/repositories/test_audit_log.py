from typing import cast
from unittest.mock import AsyncMock, MagicMock
from uuid import uuid4

from sqlalchemy.ext.asyncio import AsyncSession

from app.repositories.audit_log import AuditLogRepository


async def test_record_adds_and_flushes_an_audit_log_entry() -> None:
    session = MagicMock(spec=AsyncSession)
    session.flush = AsyncMock()
    business_id = uuid4()
    actor_user_id = uuid4()
    entity_id = uuid4()
    repository = AuditLogRepository(cast(AsyncSession, session))

    entry = await repository.record(
        business_id=business_id,
        actor_user_id=actor_user_id,
        action="customer.archived",
        entity_type="customer",
        entity_id=entity_id,
        details={"reason": "duplicate"},
    )

    assert entry.business_id == business_id
    assert entry.actor_user_id == actor_user_id
    assert entry.action == "customer.archived"
    assert entry.entity_type == "customer"
    assert entry.entity_id == entity_id
    assert entry.details == {"reason": "duplicate"}
    session.add.assert_called_once_with(entry)
    session.flush.assert_awaited_once()


async def test_record_allows_a_null_actor_for_system_triggered_actions() -> None:
    session = MagicMock(spec=AsyncSession)
    session.flush = AsyncMock()
    repository = AuditLogRepository(cast(AsyncSession, session))

    entry = await repository.record(
        business_id=uuid4(),
        actor_user_id=None,
        action="customer.restored",
        entity_type="customer",
        entity_id=uuid4(),
    )

    assert entry.actor_user_id is None
    assert entry.details is None
