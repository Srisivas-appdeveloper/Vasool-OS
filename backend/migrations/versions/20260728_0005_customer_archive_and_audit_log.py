"""Add customers.deleted_by and an audit_logs table.

Revision ID: 20260728_0005
Revises: 20260728_0004
Create Date: 2026-07-28

Supports safe customer deletion: archiving reuses the existing
``customers.status``/``deleted_at`` columns (a new "archived" status value,
enforced only at the application layer like the existing status values), and
this migration adds ``deleted_by`` so archive/soft-delete actions record who
performed them. ``audit_logs`` is a new, plain insert-only table recording
archive/cascade-delete/restore actions across entities.
"""

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "20260728_0005"
down_revision: str | None = "20260728_0004"
branch_labels: str | None = None
depends_on: str | None = None


def upgrade() -> None:
    op.add_column(
        "customers",
        sa.Column("deleted_by", sa.Uuid(as_uuid=True), nullable=True),
    )
    op.create_foreign_key(
        "fk_customers_deleted_by_users",
        "customers",
        "users",
        ["deleted_by"],
        ["id"],
    )

    op.create_table(
        "audit_logs",
        sa.Column("id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("business_id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("actor_user_id", sa.Uuid(as_uuid=True), nullable=True),
        sa.Column("action", sa.String(length=50), nullable=False),
        sa.Column("entity_type", sa.String(length=50), nullable=False),
        sa.Column("entity_id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column(
            "details",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=True,
        ),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.PrimaryKeyConstraint("id", name="pk_audit_logs"),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name="fk_audit_logs_business_id_businesses",
        ),
        sa.ForeignKeyConstraint(
            ["actor_user_id"],
            ["users.id"],
            name="fk_audit_logs_actor_user_id_users",
        ),
    )
    op.create_index(
        "ix_audit_logs_business_id_created_at",
        "audit_logs",
        ["business_id", "created_at"],
    )
    op.create_index(
        "ix_audit_logs_entity_type_entity_id",
        "audit_logs",
        ["entity_type", "entity_id"],
    )


def downgrade() -> None:
    op.drop_index("ix_audit_logs_entity_type_entity_id", table_name="audit_logs")
    op.drop_index("ix_audit_logs_business_id_created_at", table_name="audit_logs")
    op.drop_table("audit_logs")
    op.drop_constraint("fk_customers_deleted_by_users", "customers", type_="foreignkey")
    op.drop_column("customers", "deleted_by")
