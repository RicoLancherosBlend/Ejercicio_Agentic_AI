"""Database manager for SQLite operations."""

import re
import sqlite3
from pathlib import Path
from typing import Any

from src.database.models import ColumnInfo, QueryResult, TableSchema


class DatabaseManager:
    """Manages SQLite database connections and query execution."""

    # Regex pattern to detect potentially dangerous SQL
    DANGEROUS_PATTERNS = [
        r"\bDROP\b",
        r"\bDELETE\b",
        r"\bINSERT\b",
        r"\bUPDATE\b",
        r"\bALTER\b",
        r"\bCREATE\b",
        r"\bTRUNCATE\b",
        r"\bEXEC\b",
        r"\bEXECUTE\b",
        r"--",
        r";.*\bSELECT\b",  # Prevent multiple statements
    ]

    def __init__(self, db_path: Path | str) -> None:
        """Initialize database manager with path to SQLite database."""
        self.db_path = Path(db_path)
        self._connection: sqlite3.Connection | None = None

    def _get_connection(self) -> sqlite3.Connection:
        """Get or create database connection."""
        if self._connection is None:
            self._connection = sqlite3.connect(str(self.db_path))
            self._connection.row_factory = sqlite3.Row
        return self._connection

    def close(self) -> None:
        """Close the database connection."""
        if self._connection is not None:
            self._connection.close()
            self._connection = None

    def validate_query(self, query: str) -> tuple[bool, str | None]:
        """
        Validate that a query is safe to execute.

        Returns:
            Tuple of (is_valid, error_message)
        """
        query_upper = query.upper().strip()

        # Must start with SELECT
        if not query_upper.startswith("SELECT"):
            return False, "Solo se permiten consultas SELECT"

        # Check for dangerous patterns
        for pattern in self.DANGEROUS_PATTERNS:
            if re.search(pattern, query_upper, re.IGNORECASE):
                return False, f"Consulta no permitida por razones de seguridad"

        # Check for multiple statements
        if query.count(";") > 1 or (query.count(";") == 1 and not query.strip().endswith(";")):
            return False, "No se permiten multiples consultas"

        return True, None

    def execute_query(self, query: str) -> QueryResult:
        """
        Execute a SELECT query and return results.

        Args:
            query: SQL SELECT query to execute

        Returns:
            QueryResult with data or error message
        """
        # Validate query first
        is_valid, error_msg = self.validate_query(query)
        if not is_valid:
            return QueryResult.from_error(error_msg or "Consulta invalida")

        try:
            conn = self._get_connection()
            cursor = conn.cursor()
            cursor.execute(query)

            # Convert rows to list of dicts
            columns = [description[0] for description in cursor.description]
            rows = [dict(zip(columns, row)) for row in cursor.fetchall()]

            return QueryResult.from_rows(rows)

        except sqlite3.Error as e:
            return QueryResult.from_error(f"Error de base de datos: {str(e)}")
        except Exception as e:
            return QueryResult.from_error(f"Error inesperado: {str(e)}")

    def get_schema(self) -> dict[str, Any]:
        """
        Get the complete database schema.

        Returns:
            Dictionary with table schemas suitable for LLM consumption
        """
        try:
            conn = self._get_connection()
            cursor = conn.cursor()

            # Get all table names
            cursor.execute(
                "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
            )
            tables = [row[0] for row in cursor.fetchall()]

            schema_info = {"tables": []}

            for table_name in tables:
                # Get column info using PRAGMA
                cursor.execute(f"PRAGMA table_info({table_name})")
                columns_raw = cursor.fetchall()

                columns = []
                for col in columns_raw:
                    col_info = ColumnInfo(
                        name=col[1],
                        data_type=col[2],
                        nullable=not col[3],  # notnull is inverted
                        primary_key=bool(col[5]),
                        default_value=col[4],
                    )
                    columns.append(col_info)

                table_schema = TableSchema(name=table_name, columns=columns)
                schema_info["tables"].append(table_schema.to_dict())

            return schema_info

        except sqlite3.Error as e:
            return {"error": f"Error obteniendo esquema: {str(e)}"}

    def initialize_from_sql(self, sql_file: Path) -> bool:
        """
        Initialize database from SQL file.

        Args:
            sql_file: Path to SQL file with schema and seed data

        Returns:
            True if successful, False otherwise
        """
        try:
            with open(sql_file, "r", encoding="utf-8") as f:
                sql_script = f.read()

            conn = self._get_connection()
            cursor = conn.cursor()
            cursor.executescript(sql_script)
            conn.commit()
            return True

        except (sqlite3.Error, IOError) as e:
            print(f"Error initializing database: {e}")
            return False
