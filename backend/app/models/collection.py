from __future__ import annotations

from datetime import date, datetime
from typing import Any
from uuid import UUID

from sqlalchemy import Date, DateTime, ForeignKey, Integer, String, Uuid
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.database.base import Base, TimestampMixin

PAYMENT_STATUSES = ("pending", "paid", "partial", "missed", "cancelled")
PAYMENT_METHODS = ("cash", "upi", "bankTransfer", "card", "other")


class Collection(Base, TimestampMixin):
    """A scheduled/recorded collection visit, owned by a business.

    Uses the client-generated UUID as primary key (same offline-first upsert
    semantics as customers). ``customer_id`` is deliberately *not* a foreign
    key: high-priority collection jobs can sync before the medium-priority
    customer job that creates the parent row, and an FK violation would lose
    the payment. The full mobile document is preserved in ``payload``.
    """

    __tablename__ = "collections"

    id: Mapped[UUID] = mapped_column(Uuid(as_uuid=True), primary_key=True)
    business_id: Mapped[UUID] = mapped_column(
        ForeignKey("businesses.id"), index=True
    )
    customer_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True), index=True, nullable=True
    )
    collector_id: Mapped[UUID | None] = mapped_column(
        Uuid(as_uuid=True), index=True, nullable=True
    )
    collection_code: Mapped[str] = mapped_column(String(50), default="")
    status: Mapped[str] = mapped_column(String(20), default="pending")
    payment_method: Mapped[str] = mapped_column(String(20), default="cash")
    due_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    paid_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    remaining_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    scheduled_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    payment_date: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    payload: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict)
    deleted_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
