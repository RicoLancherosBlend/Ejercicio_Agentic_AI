"""Database module for sales data management."""

from src.database.manager import DatabaseManager
from src.database.models import QueryResult, TableSchema

__all__ = ["DatabaseManager", "QueryResult", "TableSchema"]
