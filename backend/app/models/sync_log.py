from datetime import datetime
from uuid import UUID, uuid4

from sqlalchemy import DateTime, ForeignKey, Integer, String, Text, Uuid, func
from sqlalchemy.orm import Mapped, mapped_column

from app.database.base import Base

SYNC_LOG_STATUSES = ("pending", "syncing", "synced", "failed")


class SyncLog(Base):
    """Server-side mirror of a mobile device's sync-job status.

    Maps the ``sync_logs`` table created by migration ``20260728_0004`` (no
    ORM model existed for it until now). ``entity_id`` matches the table's
    actual column type — a client-supplied string identifier, not a UUID
    column — since it references entities by whatever id the mobile app used
    locally, not necessarily a Postgres row that still exists.
    """

    __tablename__ = "sync_logs"

    id: Mapped[UUID] = mapped_column(Uuid(as_uuid=True), primary_key=True, default=uuid4)
    business_id: Mapped[UUID] = mapped_column(ForeignKey("businesses.id"), index=True)
    job_id: Mapped[str] = mapped_column(String(100))
    entity_type: Mapped[str] = mapped_column(String(50))
    entity_id: Mapped[str] = mapped_column(String(100))
    operation: Mapped[str] = mapped_column(String(20), default="create")
    retry_count: Mapped[int] = mapped_column(Integer, default=0)
    failed_sync_reason: Mapped[str | None] = mapped_column(Text, nullable=True)
    status: Mapped[str] = mapped_column(String(20), default="pending")
    last_attempted_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
        onupdate=func.now(),
    )
