"""merge fork and upstream 0.33.0 heads

Revision ID: d859691e395d
Revises: 050f1ef3bbe5, e23ae9ca4a36
Create Date: 2026-12-09 08:14:58.620578
"""

from collections.abc import Sequence

# revision identifiers, used by Alembic.
revision: str = "d859691e395d"
down_revision: str | None = ("050f1ef3bbe5", "e23ae9ca4a36")
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    pass


def downgrade() -> None:
    pass
