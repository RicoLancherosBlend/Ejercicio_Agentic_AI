"""Data models for database operations."""

from dataclasses import dataclass, field


@dataclass
class ColumnInfo:
    """Information about a database column."""

    name: str
    data_type: str
    nullable: bool
    primary_key: bool
    default_value: str | None = None


@dataclass
class TableSchema:
    """Schema information for a database table."""

    name: str
    columns: list[ColumnInfo] = field(default_factory=list)

    def to_dict(self) -> dict:
        """Convert to dictionary format for LLM consumption."""
        return {
            "table_name": self.name,
            "columns": [
                {
                    "name": col.name,
                    "type": col.data_type,
                    "nullable": col.nullable,
                    "primary_key": col.primary_key,
                }
                for col in self.columns
            ],
        }


@dataclass
class QueryResult:
    """Result of a database query."""

    success: bool
    data: list[dict] = field(default_factory=list)
    row_count: int = 0
    error_message: str | None = None

    @classmethod
    def from_rows(cls, rows: list[dict]) -> "QueryResult":
        """Create a successful result from row data."""
        return cls(success=True, data=rows, row_count=len(rows))

    @classmethod
    def from_error(cls, message: str) -> "QueryResult":
        """Create an error result."""
        return cls(success=False, error_message=message)
