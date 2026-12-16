"""Bind approvals to the exact response content.

Revision ID: 0002_approval_response_digest
Revises: 0001_initial
Create Date: 2026-12-16
"""

from collections.abc import Sequence

import sqlalchemy as sa

from alembic import op

revision: str = "0002_approval_response_digest"
down_revision: str | Sequence[str] | None = "0001_initial"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("approvals", sa.Column("response_digest", sa.String(length=64), nullable=True))


def downgrade() -> None:
    op.drop_column("approvals", "response_digest")
