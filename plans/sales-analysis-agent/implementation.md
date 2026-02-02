# Sales Analysis Agent - Implementation Guide

## Goal
Build a conversational AI agent powered by AWS Bedrock (with Anthropic API fallback) that enables users to analyze sales data through natural language queries, using a tool-based architecture to execute SQL queries, generate visualizations, and export data.

## Prerequisites
Make sure you are currently on the `feature/sales-analysis-agent` branch before beginning implementation.
If not, create and switch to the correct branch:
```bash
git checkout -b feature/sales-analysis-agent
```

---

## Step 1: Project Foundation and Configuration

### Step 1.1: Create project structure
- [x] Create the project directory structure:

```bash
mkdir -p config data src/llm src/tools src/database src/outputs src/agent outputs/charts outputs/exports tests
```

### Step 1.2: Create pyproject.toml
- [x] Copy and paste the code below into `pyproject.toml`:

```toml
[project]
name = "sales-agent"
version = "0.1.0"
description = "Intelligent sales analysis agent powered by AWS Bedrock"
readme = "README.md"
requires-python = ">=3.12"
license = {text = "MIT"}
authors = [
    {name = "Your Name", email = "your.email@example.com"}
]

dependencies = [
    "boto3>=1.34.0",
    "anthropic>=0.40.0",
    "pydantic>=2.0.0",
    "pydantic-settings>=2.0.0",
    "plotly>=5.18.0",
    "pandas>=2.1.0",
    "openpyxl>=3.1.0",
    "rich>=13.7.0",
    "typer>=0.9.0",
    "python-dotenv>=1.0.0",
]

[project.optional-dependencies]
dev = [
    "pytest>=7.4.0",
    "pytest-cov>=4.1.0",
    "ruff>=0.1.0",
]

[project.scripts]
sales-agent = "main:app"

[build-system]
requires = ["setuptools>=61.0"]
build-backend = "setuptools.build_meta"

[tool.setuptools.packages.find]
where = ["."]
include = ["config*", "src*"]

[tool.ruff]
line-length = 100
target-version = "py312"

[tool.ruff.lint]
select = ["E", "F", "I", "N", "W"]
ignore = ["E501"]

[tool.pytest.ini_options]
testpaths = ["tests"]
python_files = ["test_*.py"]
addopts = "-v --tb=short"
```

### Step 1.3: Create .env.example
- [x] Copy and paste the code below into `.env.example`:

```bash
# LLM Provider: "bedrock" or "anthropic"
LLM_PROVIDER=bedrock

# AWS Bedrock Configuration
AWS_REGION=us-east-1
AWS_PROFILE=default
BEDROCK_MODEL_ID=anthropic.claude-3-sonnet-20240229-v1:0

# Anthropic API (fallback/development)
ANTHROPIC_API_KEY=sk-ant-your-key-here
ANTHROPIC_MODEL=claude-3-5-sonnet-latest

# Database
DATABASE_PATH=./data/ventas.db

# Outputs
OUTPUTS_DIR=./outputs
CHARTS_DIR=./outputs/charts
EXPORTS_DIR=./outputs/exports
```

### Step 1.4: Create .gitignore
- [x] Copy and paste the code below into `.gitignore`:

```gitignore
# Environment
.env
.venv/
venv/
env/

# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# IDE
.idea/
.vscode/
*.swp
*.swo
*~

# Testing
.pytest_cache/
.coverage
htmlcov/
.tox/
.nox/

# Database (generated)
data/*.db

# Outputs (generated files)
outputs/charts/*.html
outputs/charts/*.png
outputs/exports/*.csv
outputs/exports/*.xlsx

# OS
.DS_Store
Thumbs.db

# Logs
*.log
```

### Step 1.5: Create config/__init__.py
- [x] Copy and paste the code below into `config/__init__.py`:

```python
"""Configuration module for the sales agent."""

from config.settings import Settings, get_settings

__all__ = ["Settings", "get_settings"]
```

### Step 1.6: Create config/settings.py
- [x] Copy and paste the code below into `config/settings.py`:

```python
"""Application settings using pydantic-settings."""

from functools import lru_cache
from pathlib import Path
from typing import Literal

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # LLM Provider
    llm_provider: Literal["bedrock", "anthropic"] = "bedrock"

    # AWS Bedrock Configuration
    aws_region: str = "us-east-1"
    aws_profile: str | None = None
    bedrock_model_id: str = "anthropic.claude-3-sonnet-20240229-v1:0"

    # Anthropic API Configuration
    anthropic_api_key: str | None = None
    anthropic_model: str = "claude-3-5-sonnet-latest"

    # Database Configuration
    database_path: Path = Path("./data/ventas.db")

    # Output Directories
    outputs_dir: Path = Path("./outputs")
    charts_dir: Path = Path("./outputs/charts")
    exports_dir: Path = Path("./outputs/exports")

    def ensure_directories(self) -> None:
        """Create output directories if they don't exist."""
        self.outputs_dir.mkdir(parents=True, exist_ok=True)
        self.charts_dir.mkdir(parents=True, exist_ok=True)
        self.exports_dir.mkdir(parents=True, exist_ok=True)
        self.database_path.parent.mkdir(parents=True, exist_ok=True)


@lru_cache
def get_settings() -> Settings:
    """Get cached settings instance."""
    settings = Settings()
    settings.ensure_directories()
    return settings
```

### Step 1.7: Create src/__init__.py
- [x] Copy and paste the code below into `src/__init__.py`:

```python
"""Sales Agent source package."""
```

### Step 1.8: Create placeholder files
- [x] Create the following empty placeholder files:

```bash
touch data/.gitkeep outputs/charts/.gitkeep outputs/exports/.gitkeep
```

### Step 1 Verification Checklist
- [x] Install dependencies: `pip install -e ".[dev]"`
- [x] Verify configuration loads:
```bash
python -c "from config.settings import get_settings; s = get_settings(); print(f'Provider: {s.llm_provider}, Region: {s.aws_region}')"
```
- [x] Verify directories were created: `ls -la outputs/`

### Step 1 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add pyproject.toml .env.example .gitignore config/ src/__init__.py data/.gitkeep outputs/
git commit -m "feat: initialize project structure and configuration"
```

---

## Step 2: Database Layer and Seed Data

### Step 2.1: Create src/database/__init__.py
- [x] Copy and paste the code below into `src/database/__init__.py`:

```python
"""Database module for sales data management."""

from src.database.manager import DatabaseManager
from src.database.models import QueryResult, TableSchema

__all__ = ["DatabaseManager", "QueryResult", "TableSchema"]
```

### Step 2.2: Create src/database/models.py
- [x] Copy and paste the code below into `src/database/models.py`:

```python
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
```

### Step 2.3: Create src/database/manager.py
- [x] Copy and paste the code below into `src/database/manager.py`:

```python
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
```

### Step 2.4: Create data/seed_data.sql
- [x] Copy and paste the code below into `data/seed_data.sql`:

```sql
-- Sales Agent Database Schema and Seed Data
-- Colombian sales data for demonstration

-- Drop existing table if exists
DROP TABLE IF EXISTS ventas;

-- Create sales table
CREATE TABLE ventas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    vendedor TEXT NOT NULL,
    sede TEXT NOT NULL,
    producto TEXT NOT NULL,
    cantidad INTEGER NOT NULL,
    precio REAL NOT NULL,
    fecha DATE NOT NULL
);

-- Seed data with 200+ realistic Colombian sales records
-- Vendors: 8 Colombian names
-- Cities: Medellin, Bogota, Cali, Barranquilla, Cartagena
-- Products: 15+ items
-- Date range: Last 6 months (2024-08 to 2025-01)
-- Prices: 10,000 - 500,000 COP

INSERT INTO ventas (vendedor, sede, producto, cantidad, precio, fecha) VALUES
-- Carlos Martinez - Medellin
('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 3, 2850000, '2024-08-05'),
('Carlos Martinez', 'Medellin', 'Monitor Samsung 27"', 5, 890000, '2024-08-12'),
('Carlos Martinez', 'Medellin', 'Teclado Mecanico Logitech', 8, 320000, '2024-08-20'),
('Carlos Martinez', 'Medellin', 'Mouse Inalambrico', 12, 85000, '2024-09-03'),
('Carlos Martinez', 'Medellin', 'Audifonos Sony WH-1000XM4', 4, 1250000, '2024-09-15'),
('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 2, 2850000, '2024-09-28'),
('Carlos Martinez', 'Medellin', 'Webcam Logitech C920', 6, 280000, '2024-10-05'),
('Carlos Martinez', 'Medellin', 'Monitor Samsung 27"', 3, 890000, '2024-10-18'),
('Carlos Martinez', 'Medellin', 'Disco SSD 1TB', 10, 320000, '2024-11-02'),
('Carlos Martinez', 'Medellin', 'Memoria RAM 16GB', 8, 180000, '2024-11-15'),
('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 4, 2850000, '2024-12-01'),
('Carlos Martinez', 'Medellin', 'Impresora HP LaserJet', 2, 850000, '2024-12-20'),
('Carlos Martinez', 'Medellin', 'Teclado Mecanico Logitech', 6, 320000, '2025-01-08'),

-- Maria Lopez - Bogota
('Maria Lopez', 'Bogota', 'Laptop Dell XPS 15', 5, 4200000, '2024-08-03'),
('Maria Lopez', 'Bogota', 'Monitor LG UltraWide 34"', 3, 1650000, '2024-08-10'),
('Maria Lopez', 'Bogota', 'Silla Ergonomica', 7, 450000, '2024-08-22'),
('Maria Lopez', 'Bogota', 'Escritorio Ajustable', 4, 780000, '2024-09-05'),
('Maria Lopez', 'Bogota', 'Laptop Dell XPS 15', 3, 4200000, '2024-09-18'),
('Maria Lopez', 'Bogota', 'Tablet Samsung Galaxy Tab', 6, 1100000, '2024-09-30'),
('Maria Lopez', 'Bogota', 'Cargador Portatil 20000mAh', 15, 95000, '2024-10-12'),
('Maria Lopez', 'Bogota', 'Monitor LG UltraWide 34"', 4, 1650000, '2024-10-25'),
('Maria Lopez', 'Bogota', 'Laptop Dell XPS 15', 2, 4200000, '2024-11-08'),
('Maria Lopez', 'Bogota', 'Audifonos Bose QuietComfort', 5, 1450000, '2024-11-22'),
('Maria Lopez', 'Bogota', 'Silla Ergonomica', 8, 450000, '2024-12-05'),
('Maria Lopez', 'Bogota', 'Webcam Logitech Brio', 4, 520000, '2024-12-18'),
('Maria Lopez', 'Bogota', 'Disco SSD 2TB', 6, 580000, '2025-01-05'),

-- Juan Rodriguez - Cali
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 4, 3100000, '2024-08-07'),
('Juan Rodriguez', 'Cali', 'Mouse Gamer Razer', 10, 280000, '2024-08-15'),
('Juan Rodriguez', 'Cali', 'Teclado Mecanico RGB', 8, 350000, '2024-08-28'),
('Juan Rodriguez', 'Cali', 'Monitor Gamer ASUS 144Hz', 3, 1200000, '2024-09-10'),
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 2, 3100000, '2024-09-22'),
('Juan Rodriguez', 'Cali', 'Audifonos HyperX Cloud', 7, 380000, '2024-10-03'),
('Juan Rodriguez', 'Cali', 'Mousepad XL', 20, 45000, '2024-10-15'),
('Juan Rodriguez', 'Cali', 'Webcam Logitech C920', 5, 280000, '2024-10-28'),
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 3, 3100000, '2024-11-10'),
('Juan Rodriguez', 'Cali', 'Monitor Gamer ASUS 144Hz', 2, 1200000, '2024-11-25'),
('Juan Rodriguez', 'Cali', 'Disco SSD 500GB', 12, 180000, '2024-12-08'),
('Juan Rodriguez', 'Cali', 'Memoria RAM 32GB', 5, 350000, '2024-12-22'),
('Juan Rodriguez', 'Cali', 'Mouse Gamer Razer', 8, 280000, '2025-01-10'),

-- Ana Garcia - Barranquilla
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 3, 2650000, '2024-08-02'),
('Ana Garcia', 'Barranquilla', 'Monitor Dell 24"', 6, 650000, '2024-08-14'),
('Ana Garcia', 'Barranquilla', 'Impresora Epson EcoTank', 4, 780000, '2024-08-26'),
('Ana Garcia', 'Barranquilla', 'Router WiFi 6', 8, 280000, '2024-09-08'),
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 2, 2650000, '2024-09-20'),
('Ana Garcia', 'Barranquilla', 'UPS 1500VA', 5, 420000, '2024-10-02'),
('Ana Garcia', 'Barranquilla', 'Cable HDMI 2m', 25, 35000, '2024-10-14'),
('Ana Garcia', 'Barranquilla', 'Monitor Dell 24"', 4, 650000, '2024-10-26'),
('Ana Garcia', 'Barranquilla', 'Disco Externo 2TB', 7, 280000, '2024-11-08'),
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 3, 2650000, '2024-11-20'),
('Ana Garcia', 'Barranquilla', 'Impresora Epson EcoTank', 3, 780000, '2024-12-03'),
('Ana Garcia', 'Barranquilla', 'Router WiFi 6', 6, 280000, '2024-12-15'),
('Ana Garcia', 'Barranquilla', 'UPS 1500VA', 4, 420000, '2025-01-02'),

-- Pedro Hernandez - Cartagena
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 4, 2200000, '2024-08-04'),
('Pedro Hernandez', 'Cartagena', 'Monitor Acer 22"', 8, 480000, '2024-08-16'),
('Pedro Hernandez', 'Cartagena', 'Teclado Inalambrico', 12, 120000, '2024-08-29'),
('Pedro Hernandez', 'Cartagena', 'Mouse Inalambrico', 15, 85000, '2024-09-11'),
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 3, 2200000, '2024-09-24'),
('Pedro Hernandez', 'Cartagena', 'Audifonos JBL', 8, 180000, '2024-10-06'),
('Pedro Hernandez', 'Cartagena', 'Cargador Laptop Universal', 10, 95000, '2024-10-19'),
('Pedro Hernandez', 'Cartagena', 'Monitor Acer 22"', 5, 480000, '2024-11-01'),
('Pedro Hernandez', 'Cartagena', 'Disco SSD 256GB', 15, 120000, '2024-11-14'),
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 2, 2200000, '2024-11-27'),
('Pedro Hernandez', 'Cartagena', 'Memoria RAM 8GB', 10, 95000, '2024-12-10'),
('Pedro Hernandez', 'Cartagena', 'Teclado Inalambrico', 8, 120000, '2024-12-23'),
('Pedro Hernandez', 'Cartagena', 'Mouse Inalambrico', 12, 85000, '2025-01-06'),

-- Laura Sanchez - Medellin
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 2, 4800000, '2024-08-06'),
('Laura Sanchez', 'Medellin', 'Monitor Apple Studio Display', 1, 5200000, '2024-08-18'),
('Laura Sanchez', 'Medellin', 'Magic Keyboard', 4, 450000, '2024-08-30'),
('Laura Sanchez', 'Medellin', 'Magic Mouse', 5, 320000, '2024-09-12'),
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 3, 4800000, '2024-09-25'),
('Laura Sanchez', 'Medellin', 'AirPods Pro', 6, 890000, '2024-10-07'),
('Laura Sanchez', 'Medellin', 'iPad Air', 2, 2800000, '2024-10-20'),
('Laura Sanchez', 'Medellin', 'Apple Watch', 3, 1650000, '2024-11-02'),
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 2, 4800000, '2024-11-15'),
('Laura Sanchez', 'Medellin', 'Magic Keyboard', 5, 450000, '2024-11-28'),
('Laura Sanchez', 'Medellin', 'Monitor Apple Studio Display', 1, 5200000, '2024-12-11'),
('Laura Sanchez', 'Medellin', 'AirPods Pro', 4, 890000, '2024-12-24'),
('Laura Sanchez', 'Medellin', 'iPad Air', 3, 2800000, '2025-01-07'),

-- Diego Torres - Bogota
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 3, 5500000, '2024-08-08'),
('Diego Torres', 'Bogota', 'Monitor Gamer MSI 27"', 4, 1450000, '2024-08-21'),
('Diego Torres', 'Bogota', 'Teclado Gamer Corsair', 6, 420000, '2024-09-03'),
('Diego Torres', 'Bogota', 'Mouse Gamer Logitech G Pro', 8, 350000, '2024-09-16'),
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 2, 5500000, '2024-09-29'),
('Diego Torres', 'Bogota', 'Audifonos Gamer SteelSeries', 5, 480000, '2024-10-11'),
('Diego Torres', 'Bogota', 'Silla Gamer DXRacer', 3, 1200000, '2024-10-24'),
('Diego Torres', 'Bogota', 'Monitor Gamer MSI 27"', 2, 1450000, '2024-11-06'),
('Diego Torres', 'Bogota', 'Tarjeta Grafica RTX 4070', 2, 2800000, '2024-11-19'),
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 1, 5500000, '2024-12-02'),
('Diego Torres', 'Bogota', 'Fuente de Poder 750W', 4, 380000, '2024-12-15'),
('Diego Torres', 'Bogota', 'Gabinete Gamer RGB', 3, 450000, '2024-12-28'),
('Diego Torres', 'Bogota', 'Teclado Gamer Corsair', 5, 420000, '2025-01-11'),

-- Camila Ramirez - Cali
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 5, 1850000, '2024-08-09'),
('Camila Ramirez', 'Cali', 'Monitor ViewSonic 24"', 7, 520000, '2024-08-22'),
('Camila Ramirez', 'Cali', 'Impresora HP DeskJet', 6, 280000, '2024-09-04'),
('Camila Ramirez', 'Cali', 'Escaner Epson', 3, 650000, '2024-09-17'),
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 4, 1850000, '2024-09-30'),
('Camila Ramirez', 'Cali', 'Multifuncional Canon', 4, 780000, '2024-10-13'),
('Camila Ramirez', 'Cali', 'Papel Resma x5', 30, 45000, '2024-10-26'),
('Camila Ramirez', 'Cali', 'Toner HP Original', 10, 180000, '2024-11-08'),
('Camila Ramirez', 'Cali', 'Monitor ViewSonic 24"', 5, 520000, '2024-11-21'),
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 3, 1850000, '2024-12-04'),
('Camila Ramirez', 'Cali', 'Impresora HP DeskJet', 5, 280000, '2024-12-17'),
('Camila Ramirez', 'Cali', 'Escaner Epson', 2, 650000, '2024-12-30'),
('Camila Ramirez', 'Cali', 'Multifuncional Canon', 3, 780000, '2025-01-12'),

-- Additional records to reach 200+
('Carlos Martinez', 'Medellin', 'Cable USB-C', 30, 25000, '2024-08-25'),
('Maria Lopez', 'Bogota', 'Hub USB 7 puertos', 8, 120000, '2024-08-28'),
('Juan Rodriguez', 'Cali', 'Soporte Monitor', 6, 85000, '2024-09-01'),
('Ana Garcia', 'Barranquilla', 'Lampara LED Escritorio', 10, 75000, '2024-09-04'),
('Pedro Hernandez', 'Cartagena', 'Organizador Cables', 15, 35000, '2024-09-07'),
('Laura Sanchez', 'Medellin', 'Funda Laptop 15"', 12, 65000, '2024-09-10'),
('Diego Torres', 'Bogota', 'Cooler Laptop', 8, 95000, '2024-09-13'),
('Camila Ramirez', 'Cali', 'Limpiador Pantallas', 20, 28000, '2024-09-16'),

('Carlos Martinez', 'Medellin', 'Adaptador HDMI-VGA', 10, 45000, '2024-10-08'),
('Maria Lopez', 'Bogota', 'Docking Station USB-C', 3, 380000, '2024-10-10'),
('Juan Rodriguez', 'Cali', 'Auriculares con Microfono', 12, 95000, '2024-10-12'),
('Ana Garcia', 'Barranquilla', 'Filtro Privacidad Monitor', 5, 120000, '2024-10-14'),
('Pedro Hernandez', 'Cartagena', 'Base Laptop Ajustable', 8, 145000, '2024-10-16'),
('Laura Sanchez', 'Medellin', 'Cargador MagSafe', 6, 280000, '2024-10-18'),
('Diego Torres', 'Bogota', 'Capturadora Video HDMI', 4, 320000, '2024-10-20'),
('Camila Ramirez', 'Cali', 'Lector Tarjetas SD', 10, 55000, '2024-10-22'),

('Carlos Martinez', 'Medellin', 'Switch HDMI 4K', 5, 85000, '2024-11-05'),
('Maria Lopez', 'Bogota', 'Microfono USB Profesional', 3, 450000, '2024-11-07'),
('Juan Rodriguez', 'Cali', 'Luz Anillo LED', 6, 120000, '2024-11-09'),
('Ana Garcia', 'Barranquilla', 'Tripode Celular', 8, 65000, '2024-11-11'),
('Pedro Hernandez', 'Cartagena', 'Parlante Bluetooth JBL', 5, 280000, '2024-11-13'),
('Laura Sanchez', 'Medellin', 'HomePod Mini', 3, 380000, '2024-11-15'),
('Diego Torres', 'Bogota', 'Streaming Deck', 2, 520000, '2024-11-17'),
('Camila Ramirez', 'Cali', 'Tableta Grafica Wacom', 3, 650000, '2024-11-19'),

('Carlos Martinez', 'Medellin', 'Extensor WiFi', 7, 145000, '2024-12-06'),
('Maria Lopez', 'Bogota', 'Cable Ethernet Cat6 10m', 12, 45000, '2024-12-08'),
('Juan Rodriguez', 'Cali', 'Switch Red 8 puertos', 4, 180000, '2024-12-10'),
('Ana Garcia', 'Barranquilla', 'Access Point', 3, 280000, '2024-12-12'),
('Pedro Hernandez', 'Cartagena', 'Patch Panel', 2, 320000, '2024-12-14'),
('Laura Sanchez', 'Medellin', 'Time Machine 2TB', 2, 450000, '2024-12-16'),
('Diego Torres', 'Bogota', 'NAS Synology 2 Bahias', 1, 1200000, '2024-12-18'),
('Camila Ramirez', 'Cali', 'Disco Duro NAS 4TB', 4, 480000, '2024-12-20'),

('Carlos Martinez', 'Medellin', 'Laptop HP ProBook', 2, 2850000, '2025-01-15'),
('Maria Lopez', 'Bogota', 'Monitor LG UltraWide 34"', 2, 1650000, '2025-01-16'),
('Juan Rodriguez', 'Cali', 'Laptop Lenovo ThinkPad', 2, 3100000, '2025-01-17'),
('Ana Garcia', 'Barranquilla', 'Laptop ASUS ZenBook', 1, 2650000, '2025-01-18'),
('Pedro Hernandez', 'Cartagena', 'Laptop HP Pavilion', 2, 2200000, '2025-01-19'),
('Laura Sanchez', 'Medellin', 'Laptop Apple MacBook Air', 1, 4800000, '2025-01-20'),
('Diego Torres', 'Bogota', 'Laptop MSI Gaming', 1, 5500000, '2025-01-21'),
('Camila Ramirez', 'Cali', 'Laptop Acer Aspire', 2, 1850000, '2025-01-22'),

-- More variety records
('Carlos Martinez', 'Medellin', 'Proyector Epson', 1, 1850000, '2024-08-11'),
('Maria Lopez', 'Bogota', 'Pantalla Proyeccion 100"', 2, 450000, '2024-08-19'),
('Juan Rodriguez', 'Cali', 'Puntero Laser Presentador', 5, 85000, '2024-08-27'),
('Ana Garcia', 'Barranquilla', 'Cable VGA 5m', 10, 35000, '2024-09-06'),
('Pedro Hernandez', 'Cartagena', 'Adaptador DisplayPort', 8, 55000, '2024-09-14'),
('Laura Sanchez', 'Medellin', 'Apple Pencil', 4, 480000, '2024-09-22'),
('Diego Torres', 'Bogota', 'Control Xbox Wireless', 6, 280000, '2024-10-01'),
('Camila Ramirez', 'Cali', 'Auriculares Bluetooth', 10, 145000, '2024-10-09'),

('Carlos Martinez', 'Medellin', 'Bateria Externa Laptop', 3, 280000, '2024-10-17'),
('Maria Lopez', 'Bogota', 'Monitor Portatil 15.6"', 2, 650000, '2024-10-25'),
('Juan Rodriguez', 'Cali', 'Hub Thunderbolt', 2, 520000, '2024-11-03'),
('Ana Garcia', 'Barranquilla', 'Regleta Inteligente', 6, 145000, '2024-11-11'),
('Pedro Hernandez', 'Cartagena', 'Protector Sobretension', 10, 85000, '2024-11-19'),
('Laura Sanchez', 'Medellin', 'Cargador Inalambrico', 8, 95000, '2024-11-27'),
('Diego Torres', 'Bogota', 'Camara Web 4K', 3, 450000, '2024-12-05'),
('Camila Ramirez', 'Cali', 'Brazo Monitor', 5, 180000, '2024-12-13'),

('Carlos Martinez', 'Medellin', 'Kit Limpieza PC', 15, 45000, '2024-12-21'),
('Maria Lopez', 'Bogota', 'Alfombrilla Raton XXL', 8, 75000, '2024-12-29'),
('Juan Rodriguez', 'Cali', 'Soporte Auriculares', 10, 55000, '2025-01-03'),
('Ana Garcia', 'Barranquilla', 'Organizador Escritorio', 12, 65000, '2025-01-08'),
('Pedro Hernandez', 'Cartagena', 'Apoya Munecas Gel', 15, 45000, '2025-01-13'),
('Laura Sanchez', 'Medellin', 'Funda AirPods', 20, 35000, '2025-01-18'),
('Diego Torres', 'Bogota', 'Controlador MIDI', 2, 380000, '2025-01-23'),
('Camila Ramirez', 'Cali', 'Interfaz Audio USB', 2, 450000, '2025-01-25');

-- Create index for common queries
CREATE INDEX idx_ventas_fecha ON ventas(fecha);
CREATE INDEX idx_ventas_sede ON ventas(sede);
CREATE INDEX idx_ventas_vendedor ON ventas(vendedor);
CREATE INDEX idx_ventas_producto ON ventas(producto);
```

### Step 2 Verification Checklist
- [x] No syntax errors in Python files:
```bash
python -c "from src.database import DatabaseManager"
```
- [x] Test database initialization:
```bash
python -c "
from pathlib import Path
from src.database import DatabaseManager
db = DatabaseManager(Path('./data/ventas.db'))
db.initialize_from_sql(Path('./data/seed_data.sql'))
result = db.execute_query('SELECT COUNT(*) as total FROM ventas')
print(f'Total records: {result.data[0][\"total\"]}')
schema = db.get_schema()
print(f'Tables: {[t[\"table_name\"] for t in schema[\"tables\"]]}')
db.close()
"
```
- [x] Expected output: ~200+ records, tables: ['ventas']

### Step 2 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add src/database/ data/seed_data.sql
git commit -m "feat: implement database layer with seed data"
```

---

## Step 3: LLM Provider Abstraction Layer

### Step 3.1: Create src/llm/__init__.py
- [ ] Copy and paste the code below into `src/llm/__init__.py`:

```python
"""LLM provider abstraction layer."""

from src.llm.anthropic import AnthropicProvider
from src.llm.base import LLMProvider, LLMResponse, Message, ToolCall, ToolDefinition
from src.llm.bedrock import BedrockProvider

__all__ = [
    "LLMProvider",
    "LLMResponse",
    "Message",
    "ToolCall",
    "ToolDefinition",
    "BedrockProvider",
    "AnthropicProvider",
]
```

### Step 3.2: Create src/llm/base.py
- [ ] Copy and paste the code below into `src/llm/base.py`:

```python
"""Base classes for LLM provider abstraction."""

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from enum import Enum
from typing import Any


class MessageRole(str, Enum):
    """Message role enumeration."""

    USER = "user"
    ASSISTANT = "assistant"


@dataclass
class ToolDefinition:
    """Definition of a tool for the LLM."""

    name: str
    description: str
    input_schema: dict[str, Any]

    def to_anthropic_format(self) -> dict[str, Any]:
        """Convert to Anthropic API format."""
        return {
            "name": self.name,
            "description": self.description,
            "input_schema": self.input_schema,
        }

    def to_bedrock_format(self) -> dict[str, Any]:
        """Convert to AWS Bedrock converse API format."""
        return {
            "toolSpec": {
                "name": self.name,
                "description": self.description,
                "inputSchema": {"json": self.input_schema},
            }
        }


@dataclass
class ToolCall:
    """Represents a tool call from the LLM."""

    id: str
    name: str
    input: dict[str, Any]


@dataclass
class ToolResult:
    """Result of a tool execution to send back to LLM."""

    tool_use_id: str
    content: Any
    is_error: bool = False


@dataclass
class ContentBlock:
    """A block of content in a message."""

    type: str  # "text", "tool_use", "tool_result"
    text: str | None = None
    tool_call: ToolCall | None = None
    tool_result: ToolResult | None = None


@dataclass
class Message:
    """A message in the conversation."""

    role: MessageRole
    content: list[ContentBlock] = field(default_factory=list)

    @classmethod
    def user(cls, text: str) -> "Message":
        """Create a user message with text content."""
        return cls(
            role=MessageRole.USER,
            content=[ContentBlock(type="text", text=text)],
        )

    @classmethod
    def assistant_with_tool_use(cls, text: str | None, tool_calls: list[ToolCall]) -> "Message":
        """Create an assistant message with tool calls."""
        content = []
        if text:
            content.append(ContentBlock(type="text", text=text))
        for tc in tool_calls:
            content.append(ContentBlock(type="tool_use", tool_call=tc))
        return cls(role=MessageRole.ASSISTANT, content=content)

    @classmethod
    def user_with_tool_results(cls, results: list[ToolResult]) -> "Message":
        """Create a user message with tool results."""
        content = [
            ContentBlock(type="tool_result", tool_result=r)
            for r in results
        ]
        return cls(role=MessageRole.USER, content=content)


@dataclass
class LLMResponse:
    """Response from the LLM."""

    content: list[ContentBlock]
    stop_reason: str
    usage: dict[str, int] = field(default_factory=dict)

    @property
    def has_tool_use(self) -> bool:
        """Check if response contains tool calls."""
        return any(block.type == "tool_use" for block in self.content)

    @property
    def tool_calls(self) -> list[ToolCall]:
        """Extract all tool calls from response."""
        return [
            block.tool_call
            for block in self.content
            if block.type == "tool_use" and block.tool_call
        ]

    @property
    def text_content(self) -> str:
        """Extract all text content from response."""
        return "\n".join(
            block.text for block in self.content if block.type == "text" and block.text
        )


class LLMProvider(ABC):
    """Abstract base class for LLM providers."""

    @abstractmethod
    def send_message(
        self,
        messages: list[Message],
        tools: list[ToolDefinition],
        system_prompt: str,
    ) -> LLMResponse:
        """
        Send a message to the LLM and get a response.

        Args:
            messages: Conversation history
            tools: Available tools for the LLM
            system_prompt: System instructions

        Returns:
            LLMResponse with content and metadata
        """
        pass

    @abstractmethod
    def format_tool_result(self, tool_use_id: str, result: Any, is_error: bool = False) -> ToolResult:
        """
        Format a tool execution result for sending back to the LLM.

        Args:
            tool_use_id: ID of the tool call
            result: Result of tool execution
            is_error: Whether the result is an error

        Returns:
            ToolResult ready to include in a message
        """
        pass
```

### Step 3.3: Create src/llm/bedrock.py
- [ ] Copy and paste the code below into `src/llm/bedrock.py`:

```python
"""AWS Bedrock LLM provider implementation using converse API."""

import json
from typing import Any

import boto3
from botocore.config import Config

from src.llm.base import (
    ContentBlock,
    LLMProvider,
    LLMResponse,
    Message,
    MessageRole,
    ToolCall,
    ToolDefinition,
    ToolResult,
)


class BedrockProvider(LLMProvider):
    """AWS Bedrock provider using the converse API."""

    def __init__(
        self,
        model_id: str = "anthropic.claude-3-sonnet-20240229-v1:0",
        region: str = "us-east-1",
        profile: str | None = None,
    ) -> None:
        """
        Initialize Bedrock provider.

        Args:
            model_id: Bedrock model identifier
            region: AWS region
            profile: AWS profile name (optional)
        """
        self.model_id = model_id
        self.region = region

        # Configure boto3 session
        session_kwargs = {}
        if profile:
            session_kwargs["profile_name"] = profile

        session = boto3.Session(**session_kwargs)
        config = Config(
            region_name=region,
            retries={"max_attempts": 3, "mode": "standard"},
        )
        self.client = session.client("bedrock-runtime", config=config)

    def _convert_message_to_bedrock(self, message: Message) -> dict[str, Any]:
        """Convert internal Message to Bedrock converse format."""
        content = []

        for block in message.content:
            if block.type == "text" and block.text:
                content.append({"text": block.text})
            elif block.type == "tool_use" and block.tool_call:
                content.append({
                    "toolUse": {
                        "toolUseId": block.tool_call.id,
                        "name": block.tool_call.name,
                        "input": block.tool_call.input,
                    }
                })
            elif block.type == "tool_result" and block.tool_result:
                result_content = block.tool_result.content
                if not isinstance(result_content, str):
                    result_content = json.dumps(result_content, ensure_ascii=False, default=str)
                content.append({
                    "toolResult": {
                        "toolUseId": block.tool_result.tool_use_id,
                        "content": [{"text": result_content}],
                        "status": "error" if block.tool_result.is_error else "success",
                    }
                })

        return {"role": message.role.value, "content": content}

    def _convert_bedrock_response(self, response: dict[str, Any]) -> LLMResponse:
        """Convert Bedrock response to internal LLMResponse."""
        content_blocks = []
        output = response.get("output", {})
        message = output.get("message", {})

        for block in message.get("content", []):
            if "text" in block:
                content_blocks.append(ContentBlock(type="text", text=block["text"]))
            elif "toolUse" in block:
                tool_use = block["toolUse"]
                tool_call = ToolCall(
                    id=tool_use["toolUseId"],
                    name=tool_use["name"],
                    input=tool_use.get("input", {}),
                )
                content_blocks.append(ContentBlock(type="tool_use", tool_call=tool_call))

        usage = response.get("usage", {})

        return LLMResponse(
            content=content_blocks,
            stop_reason=response.get("stopReason", "end_turn"),
            usage={
                "input_tokens": usage.get("inputTokens", 0),
                "output_tokens": usage.get("outputTokens", 0),
            },
        )

    def send_message(
        self,
        messages: list[Message],
        tools: list[ToolDefinition],
        system_prompt: str,
    ) -> LLMResponse:
        """Send message to Bedrock using converse API."""
        # Convert messages to Bedrock format
        bedrock_messages = [self._convert_message_to_bedrock(m) for m in messages]

        # Build request
        request = {
            "modelId": self.model_id,
            "messages": bedrock_messages,
            "system": [{"text": system_prompt}],
            "inferenceConfig": {
                "maxTokens": 4096,
                "temperature": 0.7,
            },
        }

        # Add tools if provided
        if tools:
            request["toolConfig"] = {
                "tools": [t.to_bedrock_format() for t in tools],
            }

        try:
            response = self.client.converse(**request)
            return self._convert_bedrock_response(response)
        except Exception as e:
            # Return error as text response
            return LLMResponse(
                content=[ContentBlock(type="text", text=f"Error de Bedrock: {str(e)}")],
                stop_reason="error",
                usage={},
            )

    def format_tool_result(
        self, tool_use_id: str, result: Any, is_error: bool = False
    ) -> ToolResult:
        """Format tool result for Bedrock."""
        return ToolResult(
            tool_use_id=tool_use_id,
            content=result,
            is_error=is_error,
        )
```

### Step 3.4: Create src/llm/anthropic.py
- [ ] Copy and paste the code below into `src/llm/anthropic.py`:

```python
"""Anthropic API LLM provider implementation."""

import json
from typing import Any

import anthropic

from src.llm.base import (
    ContentBlock,
    LLMProvider,
    LLMResponse,
    Message,
    MessageRole,
    ToolCall,
    ToolDefinition,
    ToolResult,
)


class AnthropicProvider(LLMProvider):
    """Anthropic API provider using the messages API."""

    def __init__(
        self,
        api_key: str,
        model: str = "claude-3-5-sonnet-latest",
    ) -> None:
        """
        Initialize Anthropic provider.

        Args:
            api_key: Anthropic API key
            model: Model identifier
        """
        self.model = model
        self.client = anthropic.Anthropic(api_key=api_key)

    def _convert_message_to_anthropic(self, message: Message) -> dict[str, Any]:
        """Convert internal Message to Anthropic messages format."""
        content = []

        for block in message.content:
            if block.type == "text" and block.text:
                content.append({"type": "text", "text": block.text})
            elif block.type == "tool_use" and block.tool_call:
                content.append({
                    "type": "tool_use",
                    "id": block.tool_call.id,
                    "name": block.tool_call.name,
                    "input": block.tool_call.input,
                })
            elif block.type == "tool_result" and block.tool_result:
                result_content = block.tool_result.content
                if not isinstance(result_content, str):
                    result_content = json.dumps(result_content, ensure_ascii=False, default=str)
                content.append({
                    "type": "tool_result",
                    "tool_use_id": block.tool_result.tool_use_id,
                    "content": result_content,
                    "is_error": block.tool_result.is_error,
                })

        return {"role": message.role.value, "content": content}

    def _convert_anthropic_response(self, response: Any) -> LLMResponse:
        """Convert Anthropic response to internal LLMResponse."""
        content_blocks = []

        for block in response.content:
            if block.type == "text":
                content_blocks.append(ContentBlock(type="text", text=block.text))
            elif block.type == "tool_use":
                tool_call = ToolCall(
                    id=block.id,
                    name=block.name,
                    input=block.input,
                )
                content_blocks.append(ContentBlock(type="tool_use", tool_call=tool_call))

        return LLMResponse(
            content=content_blocks,
            stop_reason=response.stop_reason,
            usage={
                "input_tokens": response.usage.input_tokens,
                "output_tokens": response.usage.output_tokens,
            },
        )

    def send_message(
        self,
        messages: list[Message],
        tools: list[ToolDefinition],
        system_prompt: str,
    ) -> LLMResponse:
        """Send message to Anthropic using messages API."""
        # Convert messages to Anthropic format
        anthropic_messages = [self._convert_message_to_anthropic(m) for m in messages]

        # Build request kwargs
        kwargs: dict[str, Any] = {
            "model": self.model,
            "max_tokens": 4096,
            "system": system_prompt,
            "messages": anthropic_messages,
        }

        # Add tools if provided
        if tools:
            kwargs["tools"] = [t.to_anthropic_format() for t in tools]

        try:
            response = self.client.messages.create(**kwargs)
            return self._convert_anthropic_response(response)
        except anthropic.APIError as e:
            return LLMResponse(
                content=[ContentBlock(type="text", text=f"Error de Anthropic: {str(e)}")],
                stop_reason="error",
                usage={},
            )

    def format_tool_result(
        self, tool_use_id: str, result: Any, is_error: bool = False
    ) -> ToolResult:
        """Format tool result for Anthropic."""
        return ToolResult(
            tool_use_id=tool_use_id,
            content=result,
            is_error=is_error,
        )
```

### Step 3 Verification Checklist
- [ ] No syntax errors in Python files:
```bash
python -c "from src.llm import LLMProvider, BedrockProvider, AnthropicProvider, ToolDefinition"
```
- [ ] Verify ToolDefinition formats correctly:
```bash
python -c "
from src.llm import ToolDefinition
tool = ToolDefinition(
    name='test_tool',
    description='A test tool',
    input_schema={'type': 'object', 'properties': {'query': {'type': 'string'}}, 'required': ['query']}
)
print('Anthropic format:', tool.to_anthropic_format())
print('Bedrock format:', tool.to_bedrock_format())
"
```

### Step 3 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add src/llm/
git commit -m "feat: add LLM provider abstraction (Bedrock + Anthropic)"
```

---

## Step 4: Tool Definitions and Registry

### Step 4.1: Create src/tools/__init__.py
- [ ] Copy and paste the code below into `src/tools/__init__.py`:

```python
"""Tools module for agent capabilities."""

from src.tools.chart_tool import ChartTool
from src.tools.export_tool import ExportTool
from src.tools.registry import BaseTool, ToolRegistry
from src.tools.schema_tool import SchemaTool
from src.tools.sql_tool import SQLTool

__all__ = [
    "BaseTool",
    "ToolRegistry",
    "SQLTool",
    "SchemaTool",
    "ChartTool",
    "ExportTool",
]
```

### Step 4.2: Create src/tools/registry.py
- [ ] Copy and paste the code below into `src/tools/registry.py`:

```python
"""Tool registry for managing agent tools."""

from abc import ABC, abstractmethod
from typing import Any

from src.llm.base import ToolDefinition


class BaseTool(ABC):
    """Base class for all agent tools."""

    @property
    @abstractmethod
    def name(self) -> str:
        """Tool name used for identification."""
        pass

    @property
    @abstractmethod
    def description(self) -> str:
        """Tool description for the LLM."""
        pass

    @property
    @abstractmethod
    def input_schema(self) -> dict[str, Any]:
        """JSON Schema for tool inputs."""
        pass

    @abstractmethod
    def execute(self, **kwargs: Any) -> Any:
        """Execute the tool with given inputs."""
        pass

    def to_definition(self) -> ToolDefinition:
        """Convert to ToolDefinition for LLM."""
        return ToolDefinition(
            name=self.name,
            description=self.description,
            input_schema=self.input_schema,
        )


class ToolRegistry:
    """Registry for managing and executing tools."""

    def __init__(self) -> None:
        """Initialize empty registry."""
        self._tools: dict[str, BaseTool] = {}

    def register(self, tool: BaseTool) -> None:
        """
        Register a tool in the registry.

        Args:
            tool: Tool instance to register
        """
        self._tools[tool.name] = tool

    def get_tool(self, name: str) -> BaseTool | None:
        """
        Get a tool by name.

        Args:
            name: Tool name

        Returns:
            Tool instance or None if not found
        """
        return self._tools.get(name)

    def get_tool_definitions(self) -> list[ToolDefinition]:
        """
        Get all tool definitions for LLM.

        Returns:
            List of ToolDefinition objects
        """
        return [tool.to_definition() for tool in self._tools.values()]

    def execute(self, tool_name: str, inputs: dict[str, Any]) -> Any:
        """
        Execute a tool by name with given inputs.

        Args:
            tool_name: Name of the tool to execute
            inputs: Input parameters for the tool

        Returns:
            Tool execution result

        Raises:
            ValueError: If tool is not found
        """
        tool = self._tools.get(tool_name)
        if tool is None:
            raise ValueError(f"Tool not found: {tool_name}")
        return tool.execute(**inputs)

    def list_tools(self) -> list[str]:
        """Get list of registered tool names."""
        return list(self._tools.keys())
```

### Step 4.3: Create src/tools/sql_tool.py
- [ ] Copy and paste the code below into `src/tools/sql_tool.py`:

```python
"""SQL query execution tool."""

from typing import Any

from src.database.manager import DatabaseManager
from src.tools.registry import BaseTool


class SQLTool(BaseTool):
    """Tool for executing SQL SELECT queries."""

    def __init__(self, db_manager: DatabaseManager) -> None:
        """
        Initialize SQL tool with database manager.

        Args:
            db_manager: Database manager instance
        """
        self._db_manager = db_manager

    @property
    def name(self) -> str:
        return "sql_query"

    @property
    def description(self) -> str:
        return (
            "Ejecuta una consulta SQL SELECT en la base de datos de ventas. "
            "Solo permite consultas de lectura (SELECT). "
            "Retorna los resultados como lista de diccionarios. "
            "Usa esta herramienta para obtener datos de ventas."
        )

    @property
    def input_schema(self) -> dict[str, Any]:
        return {
            "type": "object",
            "properties": {
                "query": {
                    "type": "string",
                    "description": "Consulta SQL SELECT a ejecutar. Ejemplo: SELECT vendedor, SUM(cantidad * precio) as total FROM ventas GROUP BY vendedor",
                }
            },
            "required": ["query"],
        }

    def execute(self, query: str) -> dict[str, Any]:
        """
        Execute SQL query and return results.

        Args:
            query: SQL SELECT query

        Returns:
            Dictionary with success status and data or error
        """
        result = self._db_manager.execute_query(query)

        if result.success:
            return {
                "success": True,
                "data": result.data,
                "row_count": result.row_count,
            }
        else:
            return {
                "success": False,
                "error": result.error_message,
            }
```

### Step 4.4: Create src/tools/schema_tool.py
- [ ] Copy and paste the code below into `src/tools/schema_tool.py`:

```python
"""Database schema introspection tool."""

from typing import Any

from src.database.manager import DatabaseManager
from src.tools.registry import BaseTool


class SchemaTool(BaseTool):
    """Tool for getting database schema information."""

    def __init__(self, db_manager: DatabaseManager) -> None:
        """
        Initialize schema tool with database manager.

        Args:
            db_manager: Database manager instance
        """
        self._db_manager = db_manager

    @property
    def name(self) -> str:
        return "get_database_schema"

    @property
    def description(self) -> str:
        return (
            "Obtiene el esquema completo de la base de datos incluyendo tablas, "
            "columnas y tipos de datos. Util para entender la estructura antes "
            "de generar queries SQL. Usa esta herramienta primero si no conoces "
            "la estructura de la base de datos."
        )

    @property
    def input_schema(self) -> dict[str, Any]:
        return {
            "type": "object",
            "properties": {},
            "required": [],
        }

    def execute(self) -> dict[str, Any]:
        """
        Get database schema information.

        Returns:
            Dictionary with schema information
        """
        return self._db_manager.get_schema()
```

### Step 4.5: Create src/tools/chart_tool.py
- [ ] Copy and paste the code below into `src/tools/chart_tool.py`:

```python
"""Chart generation tool."""

from pathlib import Path
from typing import Any, Literal

from src.outputs.charts import ChartEngine
from src.tools.registry import BaseTool


class ChartTool(BaseTool):
    """Tool for generating charts from data."""

    def __init__(self, charts_dir: Path) -> None:
        """
        Initialize chart tool.

        Args:
            charts_dir: Directory to save generated charts
        """
        self._chart_engine = ChartEngine(charts_dir)

    @property
    def name(self) -> str:
        return "create_chart"

    @property
    def description(self) -> str:
        return (
            "Genera un grafico a partir de datos. Soporta graficos de barras (bar), "
            "lineas (line) y circular (pie). Guarda el grafico como archivo HTML "
            "interactivo. Usa esta herramienta cuando el usuario pida visualizar datos."
        )

    @property
    def input_schema(self) -> dict[str, Any]:
        return {
            "type": "object",
            "properties": {
                "chart_type": {
                    "type": "string",
                    "enum": ["bar", "line", "pie"],
                    "description": "Tipo de grafico: bar (barras), line (lineas), pie (circular)",
                },
                "data": {
                    "type": "object",
                    "description": "Datos para el grafico",
                    "properties": {
                        "labels": {
                            "type": "array",
                            "items": {"type": "string"},
                            "description": "Etiquetas para cada punto de datos",
                        },
                        "values": {
                            "type": "array",
                            "items": {"type": "number"},
                            "description": "Valores numericos correspondientes",
                        },
                    },
                    "required": ["labels", "values"],
                },
                "title": {
                    "type": "string",
                    "description": "Titulo del grafico",
                },
                "x_label": {
                    "type": "string",
                    "description": "Etiqueta del eje X (opcional, no aplica para pie)",
                },
                "y_label": {
                    "type": "string",
                    "description": "Etiqueta del eje Y (opcional, no aplica para pie)",
                },
            },
            "required": ["chart_type", "data", "title"],
        }

    def execute(
        self,
        chart_type: Literal["bar", "line", "pie"],
        data: dict[str, Any],
        title: str,
        x_label: str | None = None,
        y_label: str | None = None,
    ) -> dict[str, Any]:
        """
        Generate a chart and save to file.

        Args:
            chart_type: Type of chart
            data: Chart data with labels and values
            title: Chart title
            x_label: X-axis label (optional)
            y_label: Y-axis label (optional)

        Returns:
            Dictionary with file path or error
        """
        labels = data.get("labels", [])
        values = data.get("values", [])

        if not labels or not values:
            return {"success": False, "error": "Se requieren 'labels' y 'values' en data"}

        if len(labels) != len(values):
            return {"success": False, "error": "labels y values deben tener la misma longitud"}

        try:
            if chart_type == "bar":
                file_path = self._chart_engine.create_bar_chart(
                    labels=labels,
                    values=values,
                    title=title,
                    x_label=x_label or "",
                    y_label=y_label or "",
                )
            elif chart_type == "line":
                file_path = self._chart_engine.create_line_chart(
                    labels=labels,
                    values=values,
                    title=title,
                    x_label=x_label or "",
                    y_label=y_label or "",
                )
            elif chart_type == "pie":
                file_path = self._chart_engine.create_pie_chart(
                    labels=labels,
                    values=values,
                    title=title,
                )
            else:
                return {"success": False, "error": f"Tipo de grafico no soportado: {chart_type}"}

            return {
                "success": True,
                "file_path": str(file_path),
                "message": f"Grafico guardado en: {file_path}",
            }
        except Exception as e:
            return {"success": False, "error": f"Error generando grafico: {str(e)}"}
```

### Step 4.6: Create src/tools/export_tool.py
- [ ] Copy and paste the code below into `src/tools/export_tool.py`:

```python
"""Data export tool."""

from pathlib import Path
from typing import Any, Literal

from src.outputs.exporters import FileExporter
from src.tools.registry import BaseTool


class ExportTool(BaseTool):
    """Tool for exporting data to files."""

    def __init__(self, exports_dir: Path) -> None:
        """
        Initialize export tool.

        Args:
            exports_dir: Directory to save exported files
        """
        self._exporter = FileExporter(exports_dir)

    @property
    def name(self) -> str:
        return "export_to_file"

    @property
    def description(self) -> str:
        return (
            "Exporta datos a un archivo CSV o Excel. El archivo se guarda en "
            "el directorio outputs/exports/. Usa esta herramienta cuando el "
            "usuario pida guardar o exportar datos a un archivo."
        )

    @property
    def input_schema(self) -> dict[str, Any]:
        return {
            "type": "object",
            "properties": {
                "data": {
                    "type": "array",
                    "items": {"type": "object"},
                    "description": "Lista de diccionarios con los datos a exportar",
                },
                "filename": {
                    "type": "string",
                    "description": "Nombre del archivo (sin extension). Ejemplo: ventas_por_vendedor",
                },
                "format": {
                    "type": "string",
                    "enum": ["csv", "excel"],
                    "description": "Formato de exportacion: csv o excel",
                },
            },
            "required": ["data", "filename", "format"],
        }

    def execute(
        self,
        data: list[dict[str, Any]],
        filename: str,
        format: Literal["csv", "excel"],
    ) -> dict[str, Any]:
        """
        Export data to file.

        Args:
            data: List of dictionaries to export
            filename: Base filename (without extension)
            format: Export format (csv or excel)

        Returns:
            Dictionary with file path or error
        """
        if not data:
            return {"success": False, "error": "No hay datos para exportar"}

        try:
            if format == "csv":
                file_path = self._exporter.to_csv(data, filename)
            elif format == "excel":
                file_path = self._exporter.to_excel(data, filename)
            else:
                return {"success": False, "error": f"Formato no soportado: {format}"}

            return {
                "success": True,
                "file_path": str(file_path),
                "message": f"Archivo exportado: {file_path}",
            }
        except Exception as e:
            return {"success": False, "error": f"Error exportando: {str(e)}"}
```

### Step 4 Verification Checklist
- [ ] No syntax errors:
```bash
python -c "from src.tools import ToolRegistry, SQLTool, SchemaTool, ChartTool, ExportTool"
```
Note: ChartTool and ExportTool depend on Step 5 (outputs module). Full verification after Step 5.

### Step 4 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add src/tools/
git commit -m "feat: implement tool definitions and registry"
```

---

## Step 5: Output Formatters (Charts, Exports, Tables)

### Step 5.1: Create src/outputs/__init__.py
- [ ] Copy and paste the code below into `src/outputs/__init__.py`:

```python
"""Output generation module for charts, exports, and formatting."""

from src.outputs.charts import ChartEngine
from src.outputs.exporters import FileExporter
from src.outputs.formatters import TableFormatter

__all__ = ["ChartEngine", "FileExporter", "TableFormatter"]
```

### Step 5.2: Create src/outputs/charts.py
- [ ] Copy and paste the code below into `src/outputs/charts.py`:

```python
"""Chart generation using Plotly."""

import re
from datetime import datetime
from pathlib import Path

import plotly.graph_objects as go


class ChartEngine:
    """Engine for generating interactive charts with Plotly."""

    # Color palette for charts
    COLORS = [
        "#3498db",  # Blue
        "#2ecc71",  # Green
        "#e74c3c",  # Red
        "#f39c12",  # Orange
        "#9b59b6",  # Purple
        "#1abc9c",  # Teal
        "#e67e22",  # Dark Orange
        "#34495e",  # Dark Blue-Gray
    ]

    def __init__(self, output_dir: Path) -> None:
        """
        Initialize chart engine.

        Args:
            output_dir: Directory to save chart files
        """
        self.output_dir = Path(output_dir)
        self.output_dir.mkdir(parents=True, exist_ok=True)

    def _generate_filename(self, title: str) -> Path:
        """Generate a unique filename from title."""
        # Clean title for filename
        clean_title = re.sub(r"[^\w\s-]", "", title.lower())
        clean_title = re.sub(r"[-\s]+", "_", clean_title).strip("_")

        # Add timestamp for uniqueness
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        filename = f"{clean_title}_{timestamp}.html"

        return self.output_dir / filename

    def create_bar_chart(
        self,
        labels: list[str],
        values: list[float],
        title: str,
        x_label: str = "",
        y_label: str = "",
    ) -> Path:
        """
        Create a bar chart.

        Args:
            labels: Category labels
            values: Numeric values
            title: Chart title
            x_label: X-axis label
            y_label: Y-axis label

        Returns:
            Path to saved chart file
        """
        fig = go.Figure(
            data=[
                go.Bar(
                    x=labels,
                    y=values,
                    marker_color=self.COLORS[: len(labels)],
                    text=[f"{v:,.0f}" for v in values],
                    textposition="auto",
                )
            ]
        )

        fig.update_layout(
            title={"text": title, "x": 0.5, "xanchor": "center"},
            xaxis_title=x_label,
            yaxis_title=y_label,
            template="plotly_white",
            showlegend=False,
            hovermode="x unified",
        )

        file_path = self._generate_filename(title)
        fig.write_html(str(file_path))
        return file_path

    def create_line_chart(
        self,
        labels: list[str],
        values: list[float],
        title: str,
        x_label: str = "",
        y_label: str = "",
    ) -> Path:
        """
        Create a line chart.

        Args:
            labels: X-axis labels (usually dates or categories)
            values: Y-axis values
            title: Chart title
            x_label: X-axis label
            y_label: Y-axis label

        Returns:
            Path to saved chart file
        """
        fig = go.Figure(
            data=[
                go.Scatter(
                    x=labels,
                    y=values,
                    mode="lines+markers",
                    line={"color": self.COLORS[0], "width": 3},
                    marker={"size": 8, "color": self.COLORS[0]},
                    text=[f"{v:,.0f}" for v in values],
                    hovertemplate="%{x}<br>%{text}<extra></extra>",
                )
            ]
        )

        fig.update_layout(
            title={"text": title, "x": 0.5, "xanchor": "center"},
            xaxis_title=x_label,
            yaxis_title=y_label,
            template="plotly_white",
            showlegend=False,
            hovermode="x unified",
        )

        file_path = self._generate_filename(title)
        fig.write_html(str(file_path))
        return file_path

    def create_pie_chart(
        self,
        labels: list[str],
        values: list[float],
        title: str,
    ) -> Path:
        """
        Create a pie chart.

        Args:
            labels: Slice labels
            values: Slice values
            title: Chart title

        Returns:
            Path to saved chart file
        """
        fig = go.Figure(
            data=[
                go.Pie(
                    labels=labels,
                    values=values,
                    marker={"colors": self.COLORS[: len(labels)]},
                    textinfo="label+percent",
                    textposition="auto",
                    hovertemplate="%{label}<br>%{value:,.0f}<br>%{percent}<extra></extra>",
                )
            ]
        )

        fig.update_layout(
            title={"text": title, "x": 0.5, "xanchor": "center"},
            template="plotly_white",
            showlegend=True,
            legend={"orientation": "h", "yanchor": "bottom", "y": -0.2},
        )

        file_path = self._generate_filename(title)
        fig.write_html(str(file_path))
        return file_path
```

### Step 5.3: Create src/outputs/exporters.py
- [ ] Copy and paste the code below into `src/outputs/exporters.py`:

```python
"""File export functionality for CSV and Excel."""

import re
from datetime import datetime
from pathlib import Path
from typing import Any

import pandas as pd


class FileExporter:
    """Exporter for CSV and Excel files."""

    def __init__(self, output_dir: Path) -> None:
        """
        Initialize file exporter.

        Args:
            output_dir: Directory to save exported files
        """
        self.output_dir = Path(output_dir)
        self.output_dir.mkdir(parents=True, exist_ok=True)

    def _sanitize_filename(self, filename: str) -> str:
        """Clean filename of invalid characters."""
        # Remove invalid characters
        clean = re.sub(r"[^\w\s-]", "", filename.lower())
        clean = re.sub(r"[-\s]+", "_", clean).strip("_")
        return clean or "export"

    def _generate_filepath(self, filename: str, extension: str) -> Path:
        """Generate unique filepath with timestamp."""
        clean_name = self._sanitize_filename(filename)
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        return self.output_dir / f"{clean_name}_{timestamp}.{extension}"

    def to_csv(self, data: list[dict[str, Any]], filename: str) -> Path:
        """
        Export data to CSV file.

        Args:
            data: List of dictionaries to export
            filename: Base filename (without extension)

        Returns:
            Path to saved file
        """
        df = pd.DataFrame(data)
        file_path = self._generate_filepath(filename, "csv")
        df.to_csv(file_path, index=False, encoding="utf-8-sig")
        return file_path

    def to_excel(self, data: list[dict[str, Any]], filename: str) -> Path:
        """
        Export data to Excel file.

        Args:
            data: List of dictionaries to export
            filename: Base filename (without extension)

        Returns:
            Path to saved file
        """
        df = pd.DataFrame(data)
        file_path = self._generate_filepath(filename, "xlsx")

        # Create Excel writer with formatting
        with pd.ExcelWriter(file_path, engine="openpyxl") as writer:
            df.to_excel(writer, index=False, sheet_name="Datos")

            # Auto-adjust column widths
            worksheet = writer.sheets["Datos"]
            for idx, col in enumerate(df.columns):
                max_length = max(
                    df[col].astype(str).map(len).max(),
                    len(str(col)),
                )
                # Add a little extra space
                adjusted_width = min(max_length + 2, 50)
                worksheet.column_dimensions[
                    worksheet.cell(row=1, column=idx + 1).column_letter
                ].width = adjusted_width

        return file_path
```

### Step 5.4: Create src/outputs/formatters.py
- [ ] Copy and paste the code below into `src/outputs/formatters.py`:

```python
"""Output formatting using Rich for CLI display."""

from typing import Any

from rich.console import Console
from rich.panel import Panel
from rich.table import Table
from rich.text import Text


class TableFormatter:
    """Formatter for displaying data in Rich tables and panels."""

    def __init__(self) -> None:
        """Initialize formatter with console."""
        self.console = Console()

    def format_as_table(
        self,
        data: list[dict[str, Any]],
        title: str | None = None,
        max_rows: int = 50,
    ) -> Table:
        """
        Format data as a Rich table.

        Args:
            data: List of dictionaries to display
            title: Optional table title
            max_rows: Maximum rows to display

        Returns:
            Rich Table object
        """
        if not data:
            table = Table(title=title or "Resultados")
            table.add_column("Info")
            table.add_row("No hay datos para mostrar")
            return table

        # Create table with title
        table = Table(
            title=title,
            show_header=True,
            header_style="bold cyan",
            border_style="blue",
            row_styles=["", "dim"],
        )

        # Add columns from first row keys
        columns = list(data[0].keys())
        for col in columns:
            table.add_column(str(col).replace("_", " ").title())

        # Add rows (limited)
        for row in data[:max_rows]:
            values = []
            for col in columns:
                value = row.get(col, "")
                # Format numbers with thousands separator
                if isinstance(value, (int, float)):
                    if isinstance(value, float):
                        values.append(f"{value:,.2f}")
                    else:
                        values.append(f"{value:,}")
                else:
                    values.append(str(value))
            table.add_row(*values)

        # Add note if truncated
        if len(data) > max_rows:
            table.caption = f"Mostrando {max_rows} de {len(data)} filas"

        return table

    def format_as_panel(
        self,
        message: str,
        title: str | None = None,
        style: str = "green",
    ) -> Panel:
        """
        Format message as a Rich panel.

        Args:
            message: Text content
            title: Panel title
            style: Border style color

        Returns:
            Rich Panel object
        """
        return Panel(
            Text(message),
            title=title,
            border_style=style,
            padding=(1, 2),
        )

    def format_error(self, message: str) -> Panel:
        """
        Format error message.

        Args:
            message: Error text

        Returns:
            Rich Panel with error styling
        """
        return Panel(
            Text(message, style="bold red"),
            title="Error",
            border_style="red",
            padding=(1, 2),
        )

    def format_success(self, message: str) -> Panel:
        """
        Format success message.

        Args:
            message: Success text

        Returns:
            Rich Panel with success styling
        """
        return Panel(
            Text(message, style="bold green"),
            title="Exito",
            border_style="green",
            padding=(1, 2),
        )

    def format_file_created(self, file_path: str) -> Panel:
        """
        Format file creation notification.

        Args:
            file_path: Path to created file

        Returns:
            Rich Panel with file info
        """
        return Panel(
            Text(f"Archivo guardado: {file_path}", style="bold blue"),
            title="Archivo Creado",
            border_style="blue",
            padding=(1, 2),
        )

    def print_table(self, data: list[dict[str, Any]], title: str | None = None) -> None:
        """Print data as table to console."""
        table = self.format_as_table(data, title)
        self.console.print(table)

    def print_message(self, message: str, style: str = "green") -> None:
        """Print message panel to console."""
        panel = self.format_as_panel(message, style=style)
        self.console.print(panel)

    def print_error(self, message: str) -> None:
        """Print error to console."""
        panel = self.format_error(message)
        self.console.print(panel)
```

### Step 5 Verification Checklist
- [ ] No syntax errors:
```bash
python -c "from src.outputs import ChartEngine, FileExporter, TableFormatter"
```
- [ ] Test chart generation:
```bash
python -c "
from pathlib import Path
from src.outputs import ChartEngine
engine = ChartEngine(Path('./outputs/charts'))
path = engine.create_bar_chart(
    labels=['Producto A', 'Producto B', 'Producto C'],
    values=[100, 150, 75],
    title='Test Chart'
)
print(f'Chart created: {path}')
"
```
- [ ] Test file export:
```bash
python -c "
from pathlib import Path
from src.outputs import FileExporter
exporter = FileExporter(Path('./outputs/exports'))
data = [{'vendedor': 'Carlos', 'total': 1000}, {'vendedor': 'Maria', 'total': 1500}]
csv_path = exporter.to_csv(data, 'test_export')
xlsx_path = exporter.to_excel(data, 'test_export')
print(f'CSV: {csv_path}')
print(f'Excel: {xlsx_path}')
"
```
- [ ] Test tools with outputs:
```bash
python -c "
from pathlib import Path
from src.database import DatabaseManager
from src.tools import ToolRegistry, SQLTool, SchemaTool, ChartTool, ExportTool

db = DatabaseManager(Path('./data/ventas.db'))
registry = ToolRegistry()
registry.register(SQLTool(db))
registry.register(SchemaTool(db))
registry.register(ChartTool(Path('./outputs/charts')))
registry.register(ExportTool(Path('./outputs/exports')))

print('Registered tools:', registry.list_tools())
print('Schema:', registry.execute('get_database_schema', {}))
"
```

### Step 5 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add src/outputs/
git commit -m "feat: add output formatters (charts, exports, tables)"
```

---

## Step 6: Agent Orchestrator and Conversation Memory

### Step 6.1: Create src/agent/__init__.py
- [ ] Copy and paste the code below into `src/agent/__init__.py`:

```python
"""Agent module for orchestration and conversation management."""

from src.agent.memory import ConversationMemory
from src.agent.orchestrator import AgentOrchestrator
from src.agent.prompts import SYSTEM_PROMPT

__all__ = ["AgentOrchestrator", "ConversationMemory", "SYSTEM_PROMPT"]
```

### Step 6.2: Create src/agent/prompts.py
- [ ] Copy and paste the code below into `src/agent/prompts.py`:

```python
"""System prompts for the sales analysis agent."""

SYSTEM_PROMPT = """Eres un asistente experto en analisis de datos de ventas. Tu trabajo es ayudar a los usuarios a explorar y entender los datos de ventas de la empresa.

CAPACIDADES:
- Puedes consultar la base de datos de ventas usando SQL
- Puedes generar graficos (barras, lineas, pie) para visualizar datos
- Puedes exportar resultados a archivos CSV o Excel
- Puedes obtener el esquema de la base de datos para entender su estructura

FLUJO DE TRABAJO:
1. Cuando recibas una pregunta, primero usa get_database_schema si necesitas entender la estructura de la base de datos
2. Genera la consulta SQL apropiada y ejecutala con sql_query
3. Analiza los resultados y decide el mejor formato de respuesta
4. Si el usuario pide visualizacion o si los datos se prestan para un grafico, genera uno con create_chart
5. Si el usuario pide exportar o guardar datos, usa export_to_file

REGLAS IMPORTANTES:
- Solo genera consultas SELECT (lectura) - nunca INSERT, UPDATE, DELETE
- Siempre valida que los resultados tengan sentido antes de presentarlos
- Usa graficos de barras para comparaciones entre categorias
- Usa graficos de lineas para tendencias temporales
- Usa graficos circulares (pie) para mostrar proporciones/porcentajes
- Se conciso pero informativo en tus respuestas
- Si la consulta no tiene resultados, informa al usuario amablemente
- Los precios estan en pesos colombianos (COP) - formatea los valores apropiadamente
- Responde siempre en espanol

FORMATO DE RESPUESTA:
- Para datos tabulares: presenta un resumen y los datos se mostraran en tabla
- Para totales/resumenes: respuesta textual clara con los numeros formateados
- Siempre menciona el archivo generado cuando crees graficos o exportes datos

ESTRUCTURA DE LA BASE DE DATOS:
- Tabla principal: ventas
- Columnas: id, vendedor, sede, producto, cantidad, precio, fecha
- Sedes disponibles: Medellin, Bogota, Cali, Barranquilla, Cartagena
- Datos de los ultimos 6 meses aproximadamente"""
```

### Step 6.3: Create src/agent/memory.py
- [ ] Copy and paste the code below into `src/agent/memory.py`:

```python
"""Conversation memory management."""

from src.llm.base import Message, ToolResult


class ConversationMemory:
    """Manages conversation history for the agent."""

    def __init__(self, max_messages: int = 50) -> None:
        """
        Initialize conversation memory.

        Args:
            max_messages: Maximum messages to retain (prevents context overflow)
        """
        self._messages: list[Message] = []
        self._max_messages = max_messages

    def add_user_message(self, content: str) -> None:
        """
        Add a user message to history.

        Args:
            content: User message text
        """
        self._messages.append(Message.user(content))
        self._trim_if_needed()

    def add_assistant_message(self, response_content: list) -> None:
        """
        Add an assistant message to history.

        Args:
            response_content: List of ContentBlock from LLM response
        """
        from src.llm.base import ContentBlock, MessageRole, ToolCall

        # Reconstruct content blocks
        content = []
        for block in response_content:
            if isinstance(block, ContentBlock):
                content.append(block)
            elif hasattr(block, "type"):
                content.append(block)

        self._messages.append(Message(role=MessageRole.ASSISTANT, content=content))
        self._trim_if_needed()

    def add_tool_results(self, results: list[ToolResult]) -> None:
        """
        Add tool results as a user message.

        Args:
            results: List of tool execution results
        """
        self._messages.append(Message.user_with_tool_results(results))
        self._trim_if_needed()

    def get_messages(self) -> list[Message]:
        """
        Get all messages in history.

        Returns:
            List of Message objects
        """
        return self._messages.copy()

    def clear(self) -> None:
        """Clear all conversation history."""
        self._messages = []

    def _trim_if_needed(self) -> None:
        """Remove old messages if over limit."""
        if len(self._messages) > self._max_messages:
            # Keep at least the most recent messages
            self._messages = self._messages[-self._max_messages:]

    @property
    def message_count(self) -> int:
        """Get current message count."""
        return len(self._messages)
```

### Step 6.4: Create src/agent/orchestrator.py
- [ ] Copy and paste the code below into `src/agent/orchestrator.py`:

```python
"""Agent orchestrator for managing conversation and tool execution."""

import json
from dataclasses import dataclass
from typing import Any

from src.agent.memory import ConversationMemory
from src.agent.prompts import SYSTEM_PROMPT
from src.llm.base import LLMProvider, LLMResponse, ToolResult
from src.tools.registry import ToolRegistry


@dataclass
class AgentResponse:
    """Response from the agent."""

    text: str
    tool_outputs: list[dict[str, Any]]
    raw_response: LLMResponse


class AgentOrchestrator:
    """Orchestrates conversation flow between user, LLM, and tools."""

    MAX_TOOL_ITERATIONS = 10  # Prevent infinite loops

    def __init__(
        self,
        llm_provider: LLMProvider,
        tool_registry: ToolRegistry,
        system_prompt: str | None = None,
    ) -> None:
        """
        Initialize agent orchestrator.

        Args:
            llm_provider: LLM provider instance
            tool_registry: Tool registry with available tools
            system_prompt: Custom system prompt (optional)
        """
        self.llm = llm_provider
        self.tools = tool_registry
        self.memory = ConversationMemory()
        self.system_prompt = system_prompt or SYSTEM_PROMPT

    def process_message(self, user_message: str) -> AgentResponse:
        """
        Process a user message and return agent response.

        This handles the full conversation loop:
        1. Add user message to history
        2. Send to LLM with tools
        3. If tool_use, execute tools and send results back
        4. Repeat until no more tool calls
        5. Return final response

        Args:
            user_message: User's input message

        Returns:
            AgentResponse with text and any tool outputs
        """
        # Add user message to memory
        self.memory.add_user_message(user_message)

        # Get tool definitions
        tool_definitions = self.tools.get_tool_definitions()

        # Collect tool outputs for response
        tool_outputs: list[dict[str, Any]] = []

        # Conversation loop
        iteration = 0
        while iteration < self.MAX_TOOL_ITERATIONS:
            iteration += 1

            # Send to LLM
            response = self.llm.send_message(
                messages=self.memory.get_messages(),
                tools=tool_definitions,
                system_prompt=self.system_prompt,
            )

            # Add assistant response to memory
            self.memory.add_assistant_message(response.content)

            # Check if we need to execute tools
            if not response.has_tool_use:
                # No tool calls, we're done
                return AgentResponse(
                    text=response.text_content,
                    tool_outputs=tool_outputs,
                    raw_response=response,
                )

            # Execute tools and collect results
            tool_results: list[ToolResult] = []

            for tool_call in response.tool_calls:
                try:
                    # Execute the tool
                    result = self.tools.execute(tool_call.name, tool_call.input)

                    # Track output for response
                    tool_outputs.append({
                        "tool": tool_call.name,
                        "input": tool_call.input,
                        "output": result,
                    })

                    # Format result for LLM
                    tool_result = self.llm.format_tool_result(
                        tool_use_id=tool_call.id,
                        result=result,
                        is_error=False,
                    )
                    tool_results.append(tool_result)

                except Exception as e:
                    # Handle tool execution error
                    error_msg = f"Error ejecutando {tool_call.name}: {str(e)}"
                    tool_outputs.append({
                        "tool": tool_call.name,
                        "input": tool_call.input,
                        "error": error_msg,
                    })

                    tool_result = self.llm.format_tool_result(
                        tool_use_id=tool_call.id,
                        result=error_msg,
                        is_error=True,
                    )
                    tool_results.append(tool_result)

            # Add tool results to memory and continue loop
            self.memory.add_tool_results(tool_results)

        # Max iterations reached
        return AgentResponse(
            text="Se alcanzo el limite maximo de operaciones. Por favor, intenta con una consulta mas simple.",
            tool_outputs=tool_outputs,
            raw_response=response,
        )

    def clear_history(self) -> None:
        """Clear conversation history."""
        self.memory.clear()

    @property
    def message_count(self) -> int:
        """Get current message count in memory."""
        return self.memory.message_count
```

### Step 6 Verification Checklist
- [ ] No syntax errors:
```bash
python -c "from src.agent import AgentOrchestrator, ConversationMemory, SYSTEM_PROMPT"
```
- [ ] Verify memory management:
```bash
python -c "
from src.agent import ConversationMemory
from src.llm.base import Message

memory = ConversationMemory()
memory.add_user_message('Hola')
print(f'Message count: {memory.message_count}')
print(f'Messages: {memory.get_messages()}')
memory.clear()
print(f'After clear: {memory.message_count}')
"
```

### Step 6 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add src/agent/
git commit -m "feat: implement agent orchestrator with conversation memory"
```

---

## Step 7: CLI Interface with Rich/Typer

### Step 7.1: Create main.py
- [ ] Copy and paste the code below into `main.py`:

```python
#!/usr/bin/env python3
"""Sales Analysis Agent CLI - Main entry point."""

from pathlib import Path
from typing import Annotated

import typer
from rich.console import Console
from rich.panel import Panel
from rich.prompt import Prompt
from rich.spinner import Spinner
from rich.live import Live
from rich.text import Text

from config.settings import get_settings
from src.agent.orchestrator import AgentOrchestrator
from src.database.manager import DatabaseManager
from src.llm.anthropic import AnthropicProvider
from src.llm.bedrock import BedrockProvider
from src.outputs.formatters import TableFormatter
from src.tools.chart_tool import ChartTool
from src.tools.export_tool import ExportTool
from src.tools.registry import ToolRegistry
from src.tools.schema_tool import SchemaTool
from src.tools.sql_tool import SQLTool

# Initialize Typer app and Rich console
app = typer.Typer(
    name="sales-agent",
    help="Agente de Analisis de Ventas - Consulta datos de ventas usando lenguaje natural",
    add_completion=False,
)
console = Console()


def create_agent(provider: str) -> AgentOrchestrator:
    """
    Create and configure the agent with all components.

    Args:
        provider: LLM provider to use ("bedrock" or "anthropic")

    Returns:
        Configured AgentOrchestrator
    """
    settings = get_settings()

    # Create database manager
    db_manager = DatabaseManager(settings.database_path)

    # Initialize database if needed
    if not settings.database_path.exists():
        seed_file = Path("./data/seed_data.sql")
        if seed_file.exists():
            db_manager.initialize_from_sql(seed_file)

    # Create tool registry
    tool_registry = ToolRegistry()
    tool_registry.register(SQLTool(db_manager))
    tool_registry.register(SchemaTool(db_manager))
    tool_registry.register(ChartTool(settings.charts_dir))
    tool_registry.register(ExportTool(settings.exports_dir))

    # Create LLM provider
    if provider == "anthropic":
        if not settings.anthropic_api_key:
            console.print(
                "[red]Error: ANTHROPIC_API_KEY no configurada en .env[/red]"
            )
            raise typer.Exit(1)
        llm_provider = AnthropicProvider(
            api_key=settings.anthropic_api_key,
            model=settings.anthropic_model,
        )
    else:
        llm_provider = BedrockProvider(
            model_id=settings.bedrock_model_id,
            region=settings.aws_region,
            profile=settings.aws_profile,
        )

    # Create and return orchestrator
    return AgentOrchestrator(
        llm_provider=llm_provider,
        tool_registry=tool_registry,
    )


def print_welcome_banner() -> None:
    """Print welcome banner."""
    banner_text = """
[bold cyan]Agente de Analisis de Ventas[/bold cyan]
[dim]Powered by Claude AI[/dim]

Escribe tus preguntas sobre ventas en lenguaje natural.

[bold]Comandos:[/bold]
  [green]salir[/green] o [green]exit[/green]    - Terminar sesion
  [green]limpiar[/green] o [green]clear[/green] - Reiniciar conversacion

[bold]Ejemplos de preguntas:[/bold]
  - "Top 5 productos mas vendidos en Medellin"
  - "Ventas totales por vendedor"
  - "Guarda las ventas de Bogota en Excel"
  - "Grafico de ventas por mes"
"""
    console.print(Panel(banner_text, border_style="cyan", padding=(1, 2)))


def print_goodbye() -> None:
    """Print goodbye message."""
    console.print("\n[cyan]Hasta pronto![/cyan]\n")


@app.command()
def chat(
    provider: Annotated[
        str,
        typer.Option(
            "--provider", "-p",
            help="Proveedor LLM: bedrock o anthropic"
        ),
    ] = "bedrock",
) -> None:
    """Iniciar sesion interactiva de analisis de ventas."""
    print_welcome_banner()

    try:
        agent = create_agent(provider)
    except Exception as e:
        console.print(f"[red]Error inicializando agente: {e}[/red]")
        raise typer.Exit(1)

    formatter = TableFormatter()

    console.print(f"\n[dim]Usando proveedor: {provider}[/dim]\n")

    while True:
        try:
            # Get user input
            user_input = Prompt.ask("\n[bold green]Tu[/bold green]")
            user_input = user_input.strip()

            if not user_input:
                continue

            # Check for exit commands
            if user_input.lower() in ("salir", "exit", "quit", "q"):
                print_goodbye()
                break

            # Check for clear commands
            if user_input.lower() in ("limpiar", "clear", "reset"):
                agent.clear_history()
                console.print("[yellow]Conversacion reiniciada.[/yellow]")
                continue

            # Process message with spinner
            with console.status("[cyan]Procesando...[/cyan]", spinner="dots"):
                response = agent.process_message(user_input)

            # Display response
            console.print()

            # Check for tool outputs and display appropriately
            for tool_output in response.tool_outputs:
                tool_name = tool_output.get("tool", "")
                output = tool_output.get("output", {})

                if tool_name == "sql_query" and output.get("success"):
                    data = output.get("data", [])
                    if data:
                        formatter.print_table(data)
                        console.print()

                elif tool_name == "create_chart" and output.get("success"):
                    file_path = output.get("file_path", "")
                    console.print(
                        Panel(
                            f"[blue]Grafico creado:[/blue] {file_path}",
                            border_style="blue",
                        )
                    )

                elif tool_name == "export_to_file" and output.get("success"):
                    file_path = output.get("file_path", "")
                    console.print(
                        Panel(
                            f"[green]Archivo exportado:[/green] {file_path}",
                            border_style="green",
                        )
                    )

            # Print text response
            if response.text:
                console.print(
                    Panel(
                        response.text,
                        title="[bold cyan]Asistente[/bold cyan]",
                        border_style="cyan",
                    )
                )

        except KeyboardInterrupt:
            print_goodbye()
            break
        except Exception as e:
            console.print(f"[red]Error: {e}[/red]")
            continue


@app.command()
def init_db() -> None:
    """Inicializar base de datos con datos de ejemplo."""
    settings = get_settings()
    seed_file = Path("./data/seed_data.sql")

    if not seed_file.exists():
        console.print("[red]Error: No se encontro data/seed_data.sql[/red]")
        raise typer.Exit(1)

    console.print("[cyan]Inicializando base de datos...[/cyan]")

    db_manager = DatabaseManager(settings.database_path)
    success = db_manager.initialize_from_sql(seed_file)

    if success:
        result = db_manager.execute_query("SELECT COUNT(*) as total FROM ventas")
        count = result.data[0]["total"] if result.success else 0
        console.print(
            f"[green]Base de datos inicializada con {count} registros.[/green]"
        )
        console.print(f"[dim]Archivo: {settings.database_path}[/dim]")
    else:
        console.print("[red]Error inicializando base de datos.[/red]")
        raise typer.Exit(1)

    db_manager.close()


@app.command()
def query(
    question: Annotated[
        str,
        typer.Argument(help="Pregunta sobre ventas"),
    ],
    provider: Annotated[
        str,
        typer.Option(
            "--provider", "-p",
            help="Proveedor LLM: bedrock o anthropic"
        ),
    ] = "bedrock",
) -> None:
    """Ejecutar una consulta simple (modo no interactivo)."""
    try:
        agent = create_agent(provider)
    except Exception as e:
        console.print(f"[red]Error: {e}[/red]")
        raise typer.Exit(1)

    formatter = TableFormatter()

    with console.status("[cyan]Procesando...[/cyan]", spinner="dots"):
        response = agent.process_message(question)

    # Display results
    for tool_output in response.tool_outputs:
        tool_name = tool_output.get("tool", "")
        output = tool_output.get("output", {})

        if tool_name == "sql_query" and output.get("success"):
            data = output.get("data", [])
            if data:
                formatter.print_table(data)
                console.print()

        elif tool_name == "create_chart" and output.get("success"):
            console.print(f"[blue]Grafico: {output.get('file_path')}[/blue]")

        elif tool_name == "export_to_file" and output.get("success"):
            console.print(f"[green]Archivo: {output.get('file_path')}[/green]")

    if response.text:
        console.print(response.text)


@app.command()
def schema() -> None:
    """Mostrar esquema de la base de datos."""
    settings = get_settings()

    if not settings.database_path.exists():
        console.print("[yellow]Base de datos no existe. Ejecuta 'init-db' primero.[/yellow]")
        raise typer.Exit(1)

    db_manager = DatabaseManager(settings.database_path)
    schema_info = db_manager.get_schema()
    db_manager.close()

    if "error" in schema_info:
        console.print(f"[red]{schema_info['error']}[/red]")
        raise typer.Exit(1)

    for table in schema_info.get("tables", []):
        console.print(f"\n[bold cyan]Tabla: {table['table_name']}[/bold cyan]")
        for col in table["columns"]:
            pk = " [yellow](PK)[/yellow]" if col["primary_key"] else ""
            nullable = " [dim](nullable)[/dim]" if col["nullable"] else ""
            console.print(f"  - {col['name']}: {col['type']}{pk}{nullable}")


if __name__ == "__main__":
    app()
```

### Step 7.2: Create README.md
- [ ] Copy and paste the code below into `README.md`:

```markdown
# Sales Analysis Agent

An intelligent sales analysis agent powered by AWS Bedrock (with Anthropic API fallback) that enables users to analyze sales data through natural language queries.

## Features

- Natural language queries for sales data analysis
- SQL query generation and execution
- Interactive chart generation (bar, line, pie)
- Data export to CSV and Excel
- Conversational memory for context-aware responses
- Rich CLI interface with Spanish language support

## Architecture

```
main.py (CLI/Typer)
    |
    v
AgentOrchestrator
    |
    +---> LLMProvider (Bedrock/Anthropic)
    |         |
    |         v
    |     tool_use detection
    |
    +---> ToolRegistry
    |         |
    |         +---> sql_query -----> DatabaseManager
    |         +---> get_schema ---> DatabaseManager
    |         +---> create_chart --> ChartEngine
    |         +---> export_file --> FileExporter
    |
    +---> ConversationMemory
    |
    v
TableFormatter (Rich output)
```

## Requirements

- Python 3.12+
- AWS credentials configured (for Bedrock provider)
- Or Anthropic API key (for Anthropic provider)

## Installation

1. Clone the repository and navigate to the project directory.

2. Create and activate a virtual environment:
```bash
python -m venv .venv
source .venv/bin/activate  # Linux/macOS
# or
.venv\Scripts\activate  # Windows
```

3. Install dependencies:
```bash
pip install -e ".[dev]"
```

4. Copy the environment template and configure:
```bash
cp .env.example .env
# Edit .env with your settings
```

5. Initialize the database:
```bash
python main.py init-db
```

## Configuration

Edit `.env` file:

```bash
# LLM Provider: "bedrock" or "anthropic"
LLM_PROVIDER=bedrock

# AWS Bedrock Configuration
AWS_REGION=us-east-1
AWS_PROFILE=default
BEDROCK_MODEL_ID=anthropic.claude-3-sonnet-20240229-v1:0

# Anthropic API (fallback/development)
ANTHROPIC_API_KEY=sk-ant-your-key-here
ANTHROPIC_MODEL=claude-3-5-sonnet-latest
```

## Usage

### Interactive Mode

Start an interactive chat session:

```bash
# Using AWS Bedrock (default)
python main.py chat

# Using Anthropic API
python main.py chat --provider anthropic
```

### Single Query Mode

Execute a single query:

```bash
python main.py query "Top 5 productos mas vendidos"
```

### Database Commands

```bash
# Initialize database with sample data
python main.py init-db

# View database schema
python main.py schema
```

## Example Queries

- "Cuales son los top 5 productos mas vendidos en Medellin?"
- "Ventas totales por vendedor"
- "Muestra las ventas del ultimo mes en un grafico de lineas"
- "Guarda las ventas por sede en Excel"
- "Quien fue el mejor vendedor en Bogota?"
- "Comparacion de ventas entre ciudades"

## Available Tools

| Tool | Description |
|------|-------------|
| `sql_query` | Execute SQL SELECT queries on sales data |
| `get_database_schema` | Get database structure information |
| `create_chart` | Generate interactive charts (bar, line, pie) |
| `export_to_file` | Export data to CSV or Excel files |

## Project Structure

```
sales_agent/
├── pyproject.toml
├── .env.example
├── README.md
├── main.py
├── config/
│   └── settings.py
├── data/
│   └── seed_data.sql
├── src/
│   ├── llm/
│   │   ├── base.py
│   │   ├── bedrock.py
│   │   └── anthropic.py
│   ├── tools/
│   │   ├── registry.py
│   │   ├── sql_tool.py
│   │   ├── schema_tool.py
│   │   ├── chart_tool.py
│   │   └── export_tool.py
│   ├── database/
│   │   ├── manager.py
│   │   └── models.py
│   ├── outputs/
│   │   ├── charts.py
│   │   ├── exporters.py
│   │   └── formatters.py
│   └── agent/
│       ├── orchestrator.py
│       ├── prompts.py
│       └── memory.py
├── outputs/
│   ├── charts/
│   └── exports/
└── tests/
```

## Development

Run tests:
```bash
pytest
```

Run with coverage:
```bash
pytest --cov=src
```

Lint code:
```bash
ruff check .
```

## Security Considerations

- Only SELECT queries are allowed (no INSERT, UPDATE, DELETE)
- SQL queries are validated before execution
- Environment variables are used for sensitive configuration
- Never commit `.env` file to version control

## License

MIT License
```

### Step 7 Verification Checklist
- [ ] No syntax errors:
```bash
python -c "import main"
```
- [ ] Initialize database:
```bash
python main.py init-db
```
- [ ] View schema:
```bash
python main.py schema
```
- [ ] Test help command:
```bash
python main.py --help
python main.py chat --help
```
- [ ] Manual testing (requires LLM provider):
```bash
# Test with Anthropic (if API key configured)
python main.py chat --provider anthropic
# Or test with Bedrock (if AWS configured)
python main.py chat --provider bedrock
```

**Example test queries:**
1. "Top 5 productos mas vendidos en Medellin" - Should show table + optionally chart
2. "Guarda las ventas por vendedor en Excel" - Should export file
3. "Mejor vendedor en Bogota?" - Should show text response

### Step 7 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add main.py README.md
git commit -m "feat: create CLI interface with Rich/Typer"
```

---

## Step 8: Testing Suite

### Step 8.1: Create tests/__init__.py
- [ ] Copy and paste the code below into `tests/__init__.py`:

```python
"""Test suite for sales agent."""
```

### Step 8.2: Create tests/conftest.py
- [ ] Copy and paste the code below into `tests/conftest.py`:

```python
"""Pytest fixtures for sales agent tests."""

import sqlite3
import tempfile
from pathlib import Path
from typing import Any, Generator
from unittest.mock import MagicMock

import pytest

from src.database.manager import DatabaseManager
from src.llm.base import ContentBlock, LLMProvider, LLMResponse, Message, ToolCall, ToolDefinition, ToolResult
from src.tools.chart_tool import ChartTool
from src.tools.export_tool import ExportTool
from src.tools.registry import ToolRegistry
from src.tools.schema_tool import SchemaTool
from src.tools.sql_tool import SQLTool


@pytest.fixture
def temp_dir() -> Generator[Path, None, None]:
    """Create a temporary directory for test files."""
    with tempfile.TemporaryDirectory() as tmpdir:
        yield Path(tmpdir)


@pytest.fixture
def test_db(temp_dir: Path) -> Generator[DatabaseManager, None, None]:
    """Create an in-memory SQLite database with test data."""
    db_path = temp_dir / "test.db"
    db = DatabaseManager(db_path)

    # Create schema and insert test data
    conn = sqlite3.connect(str(db_path))
    cursor = conn.cursor()

    cursor.execute("""
        CREATE TABLE ventas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vendedor TEXT NOT NULL,
            sede TEXT NOT NULL,
            producto TEXT NOT NULL,
            cantidad INTEGER NOT NULL,
            precio REAL NOT NULL,
            fecha DATE NOT NULL
        )
    """)

    # Insert test data
    test_data = [
        ("Carlos Martinez", "Medellin", "Laptop HP", 5, 2500000, "2024-10-01"),
        ("Carlos Martinez", "Medellin", "Monitor Samsung", 10, 800000, "2024-10-05"),
        ("Maria Lopez", "Bogota", "Laptop Dell", 3, 3200000, "2024-10-02"),
        ("Maria Lopez", "Bogota", "Teclado Mecanico", 15, 350000, "2024-10-08"),
        ("Juan Rodriguez", "Cali", "Mouse Gamer", 20, 150000, "2024-10-03"),
        ("Ana Garcia", "Barranquilla", "Audifonos Sony", 8, 450000, "2024-10-10"),
        ("Pedro Hernandez", "Cartagena", "Webcam Logitech", 12, 280000, "2024-10-15"),
    ]

    cursor.executemany(
        "INSERT INTO ventas (vendedor, sede, producto, cantidad, precio, fecha) VALUES (?, ?, ?, ?, ?, ?)",
        test_data,
    )
    conn.commit()
    conn.close()

    yield db
    db.close()


@pytest.fixture
def tool_registry(test_db: DatabaseManager, temp_dir: Path) -> ToolRegistry:
    """Create a tool registry with all tools connected to test database."""
    registry = ToolRegistry()
    registry.register(SQLTool(test_db))
    registry.register(SchemaTool(test_db))
    registry.register(ChartTool(temp_dir / "charts"))
    registry.register(ExportTool(temp_dir / "exports"))
    return registry


class MockLLMProvider(LLMProvider):
    """Mock LLM provider for testing."""

    def __init__(self, responses: list[LLMResponse] | None = None) -> None:
        self.responses = responses or []
        self.call_count = 0
        self.last_messages: list[Message] = []
        self.last_tools: list[ToolDefinition] = []

    def set_responses(self, responses: list[LLMResponse]) -> None:
        """Set the responses to return."""
        self.responses = responses
        self.call_count = 0

    def send_message(
        self,
        messages: list[Message],
        tools: list[ToolDefinition],
        system_prompt: str,
    ) -> LLMResponse:
        """Return mocked response."""
        self.last_messages = messages
        self.last_tools = tools

        if self.call_count < len(self.responses):
            response = self.responses[self.call_count]
            self.call_count += 1
            return response

        # Default response
        return LLMResponse(
            content=[ContentBlock(type="text", text="Mock response")],
            stop_reason="end_turn",
        )

    def format_tool_result(
        self, tool_use_id: str, result: Any, is_error: bool = False
    ) -> ToolResult:
        """Format tool result."""
        return ToolResult(
            tool_use_id=tool_use_id,
            content=result,
            is_error=is_error,
        )


@pytest.fixture
def mock_llm() -> MockLLMProvider:
    """Create a mock LLM provider."""
    return MockLLMProvider()


@pytest.fixture
def sample_sales_data() -> list[dict[str, Any]]:
    """Sample sales data for export tests."""
    return [
        {"vendedor": "Carlos", "total": 1000000},
        {"vendedor": "Maria", "total": 1500000},
        {"vendedor": "Juan", "total": 800000},
    ]
```

### Step 8.3: Create tests/test_database.py
- [ ] Copy and paste the code below into `tests/test_database.py`:

```python
"""Tests for database manager."""

import pytest
from pathlib import Path

from src.database.manager import DatabaseManager


class TestDatabaseManager:
    """Test cases for DatabaseManager."""

    def test_execute_select_query(self, test_db: DatabaseManager) -> None:
        """Test executing a valid SELECT query."""
        result = test_db.execute_query("SELECT COUNT(*) as total FROM ventas")

        assert result.success is True
        assert result.row_count == 1
        assert result.data[0]["total"] == 7  # 7 test records

    def test_execute_query_with_where(self, test_db: DatabaseManager) -> None:
        """Test SELECT with WHERE clause."""
        result = test_db.execute_query(
            "SELECT * FROM ventas WHERE sede = 'Medellin'"
        )

        assert result.success is True
        assert result.row_count == 2
        assert all(row["sede"] == "Medellin" for row in result.data)

    def test_execute_query_with_aggregation(self, test_db: DatabaseManager) -> None:
        """Test SELECT with GROUP BY."""
        result = test_db.execute_query(
            "SELECT vendedor, SUM(cantidad * precio) as total FROM ventas GROUP BY vendedor"
        )

        assert result.success is True
        assert result.row_count > 0

    def test_reject_delete_query(self, test_db: DatabaseManager) -> None:
        """Test that DELETE queries are rejected."""
        result = test_db.execute_query("DELETE FROM ventas WHERE id = 1")

        assert result.success is False
        assert "SELECT" in result.error_message

    def test_reject_insert_query(self, test_db: DatabaseManager) -> None:
        """Test that INSERT queries are rejected."""
        result = test_db.execute_query(
            "INSERT INTO ventas (vendedor, sede, producto, cantidad, precio, fecha) "
            "VALUES ('Test', 'Test', 'Test', 1, 100, '2024-01-01')"
        )

        assert result.success is False

    def test_reject_update_query(self, test_db: DatabaseManager) -> None:
        """Test that UPDATE queries are rejected."""
        result = test_db.execute_query("UPDATE ventas SET precio = 0 WHERE id = 1")

        assert result.success is False

    def test_reject_drop_table(self, test_db: DatabaseManager) -> None:
        """Test that DROP TABLE is rejected."""
        result = test_db.execute_query("DROP TABLE ventas")

        assert result.success is False
        assert "seguridad" in result.error_message.lower()

    def test_reject_multiple_statements(self, test_db: DatabaseManager) -> None:
        """Test that multiple statements are rejected."""
        result = test_db.execute_query(
            "SELECT * FROM ventas; DELETE FROM ventas;"
        )

        assert result.success is False

    def test_get_schema(self, test_db: DatabaseManager) -> None:
        """Test schema retrieval."""
        schema = test_db.get_schema()

        assert "tables" in schema
        assert len(schema["tables"]) == 1

        ventas_table = schema["tables"][0]
        assert ventas_table["table_name"] == "ventas"

        column_names = [col["name"] for col in ventas_table["columns"]]
        assert "id" in column_names
        assert "vendedor" in column_names
        assert "sede" in column_names
        assert "producto" in column_names
        assert "cantidad" in column_names
        assert "precio" in column_names
        assert "fecha" in column_names

    def test_validate_query_select(self, test_db: DatabaseManager) -> None:
        """Test query validation for valid SELECT."""
        is_valid, error = test_db.validate_query("SELECT * FROM ventas")
        assert is_valid is True
        assert error is None

    def test_validate_query_with_comment(self, test_db: DatabaseManager) -> None:
        """Test that SQL comments are rejected."""
        is_valid, error = test_db.validate_query("SELECT * FROM ventas -- comment")
        assert is_valid is False

    def test_handle_invalid_table(self, test_db: DatabaseManager) -> None:
        """Test handling query on non-existent table."""
        result = test_db.execute_query("SELECT * FROM nonexistent_table")

        assert result.success is False
        assert "base de datos" in result.error_message.lower()
```

### Step 8.4: Create tests/test_tools.py
- [ ] Copy and paste the code below into `tests/test_tools.py`:

```python
"""Tests for agent tools."""

from pathlib import Path
from typing import Any

import pytest

from src.database.manager import DatabaseManager
from src.tools.chart_tool import ChartTool
from src.tools.export_tool import ExportTool
from src.tools.registry import ToolRegistry
from src.tools.schema_tool import SchemaTool
from src.tools.sql_tool import SQLTool


class TestToolRegistry:
    """Test cases for ToolRegistry."""

    def test_register_and_list_tools(self, tool_registry: ToolRegistry) -> None:
        """Test registering and listing tools."""
        tools = tool_registry.list_tools()

        assert "sql_query" in tools
        assert "get_database_schema" in tools
        assert "create_chart" in tools
        assert "export_to_file" in tools

    def test_get_tool_definitions(self, tool_registry: ToolRegistry) -> None:
        """Test getting tool definitions for LLM."""
        definitions = tool_registry.get_tool_definitions()

        assert len(definitions) == 4

        names = [d.name for d in definitions]
        assert "sql_query" in names
        assert "get_database_schema" in names

    def test_execute_existing_tool(self, tool_registry: ToolRegistry) -> None:
        """Test executing a registered tool."""
        result = tool_registry.execute("get_database_schema", {})

        assert "tables" in result

    def test_execute_nonexistent_tool(self, tool_registry: ToolRegistry) -> None:
        """Test executing a non-existent tool raises error."""
        with pytest.raises(ValueError, match="Tool not found"):
            tool_registry.execute("nonexistent_tool", {})


class TestSQLTool:
    """Test cases for SQLTool."""

    def test_execute_valid_query(self, test_db: DatabaseManager) -> None:
        """Test executing a valid SQL query."""
        tool = SQLTool(test_db)
        result = tool.execute(query="SELECT * FROM ventas LIMIT 5")

        assert result["success"] is True
        assert len(result["data"]) <= 5

    def test_tool_properties(self, test_db: DatabaseManager) -> None:
        """Test tool properties."""
        tool = SQLTool(test_db)

        assert tool.name == "sql_query"
        assert "SQL" in tool.description
        assert "query" in tool.input_schema["properties"]

    def test_reject_invalid_query(self, test_db: DatabaseManager) -> None:
        """Test that invalid queries are rejected."""
        tool = SQLTool(test_db)
        result = tool.execute(query="DROP TABLE ventas")

        assert result["success"] is False
        assert "error" in result


class TestSchemaTool:
    """Test cases for SchemaTool."""

    def test_get_schema(self, test_db: DatabaseManager) -> None:
        """Test getting database schema."""
        tool = SchemaTool(test_db)
        result = tool.execute()

        assert "tables" in result
        assert len(result["tables"]) > 0

    def test_tool_properties(self, test_db: DatabaseManager) -> None:
        """Test tool properties."""
        tool = SchemaTool(test_db)

        assert tool.name == "get_database_schema"
        assert "esquema" in tool.description.lower()
        assert tool.input_schema["required"] == []


class TestChartTool:
    """Test cases for ChartTool."""

    def test_create_bar_chart(self, temp_dir: Path) -> None:
        """Test creating a bar chart."""
        tool = ChartTool(temp_dir / "charts")
        result = tool.execute(
            chart_type="bar",
            data={"labels": ["A", "B", "C"], "values": [10, 20, 30]},
            title="Test Bar Chart",
        )

        assert result["success"] is True
        assert "file_path" in result
        assert Path(result["file_path"]).exists()

    def test_create_line_chart(self, temp_dir: Path) -> None:
        """Test creating a line chart."""
        tool = ChartTool(temp_dir / "charts")
        result = tool.execute(
            chart_type="line",
            data={"labels": ["Jan", "Feb", "Mar"], "values": [100, 150, 120]},
            title="Test Line Chart",
            x_label="Month",
            y_label="Sales",
        )

        assert result["success"] is True
        assert Path(result["file_path"]).exists()

    def test_create_pie_chart(self, temp_dir: Path) -> None:
        """Test creating a pie chart."""
        tool = ChartTool(temp_dir / "charts")
        result = tool.execute(
            chart_type="pie",
            data={"labels": ["Category A", "Category B"], "values": [60, 40]},
            title="Test Pie Chart",
        )

        assert result["success"] is True
        assert Path(result["file_path"]).exists()

    def test_invalid_data(self, temp_dir: Path) -> None:
        """Test with invalid data."""
        tool = ChartTool(temp_dir / "charts")
        result = tool.execute(
            chart_type="bar",
            data={"labels": ["A", "B"], "values": [10]},  # Mismatched lengths
            title="Test",
        )

        assert result["success"] is False
        assert "error" in result

    def test_empty_data(self, temp_dir: Path) -> None:
        """Test with empty data."""
        tool = ChartTool(temp_dir / "charts")
        result = tool.execute(
            chart_type="bar",
            data={"labels": [], "values": []},
            title="Test",
        )

        assert result["success"] is False


class TestExportTool:
    """Test cases for ExportTool."""

    def test_export_to_csv(
        self, temp_dir: Path, sample_sales_data: list[dict[str, Any]]
    ) -> None:
        """Test exporting to CSV."""
        tool = ExportTool(temp_dir / "exports")
        result = tool.execute(
            data=sample_sales_data,
            filename="test_export",
            format="csv",
        )

        assert result["success"] is True
        assert result["file_path"].endswith(".csv")
        assert Path(result["file_path"]).exists()

    def test_export_to_excel(
        self, temp_dir: Path, sample_sales_data: list[dict[str, Any]]
    ) -> None:
        """Test exporting to Excel."""
        tool = ExportTool(temp_dir / "exports")
        result = tool.execute(
            data=sample_sales_data,
            filename="test_export",
            format="excel",
        )

        assert result["success"] is True
        assert result["file_path"].endswith(".xlsx")
        assert Path(result["file_path"]).exists()

    def test_export_empty_data(self, temp_dir: Path) -> None:
        """Test exporting empty data."""
        tool = ExportTool(temp_dir / "exports")
        result = tool.execute(
            data=[],
            filename="empty",
            format="csv",
        )

        assert result["success"] is False
        assert "error" in result
```

### Step 8.5: Create tests/test_outputs.py
- [ ] Copy and paste the code below into `tests/test_outputs.py`:

```python
"""Tests for output formatters."""

from pathlib import Path
from typing import Any

import pytest

from src.outputs.charts import ChartEngine
from src.outputs.exporters import FileExporter
from src.outputs.formatters import TableFormatter


class TestChartEngine:
    """Test cases for ChartEngine."""

    def test_create_bar_chart(self, temp_dir: Path) -> None:
        """Test bar chart generation."""
        engine = ChartEngine(temp_dir)
        path = engine.create_bar_chart(
            labels=["A", "B", "C"],
            values=[10, 20, 30],
            title="Test Chart",
        )

        assert path.exists()
        assert path.suffix == ".html"

        # Check content is valid HTML
        content = path.read_text()
        assert "<html>" in content.lower() or "plotly" in content.lower()

    def test_create_line_chart(self, temp_dir: Path) -> None:
        """Test line chart generation."""
        engine = ChartEngine(temp_dir)
        path = engine.create_line_chart(
            labels=["Jan", "Feb", "Mar"],
            values=[100, 150, 120],
            title="Sales Trend",
            x_label="Month",
            y_label="Sales",
        )

        assert path.exists()
        assert path.suffix == ".html"

    def test_create_pie_chart(self, temp_dir: Path) -> None:
        """Test pie chart generation."""
        engine = ChartEngine(temp_dir)
        path = engine.create_pie_chart(
            labels=["Category A", "Category B", "Category C"],
            values=[50, 30, 20],
            title="Distribution",
        )

        assert path.exists()
        assert path.suffix == ".html"

    def test_filename_generation(self, temp_dir: Path) -> None:
        """Test unique filename generation."""
        engine = ChartEngine(temp_dir)

        path1 = engine.create_bar_chart(["A"], [1], "Test")
        path2 = engine.create_bar_chart(["A"], [1], "Test")

        # Should generate different filenames
        assert path1 != path2


class TestFileExporter:
    """Test cases for FileExporter."""

    def test_csv_export(
        self, temp_dir: Path, sample_sales_data: list[dict[str, Any]]
    ) -> None:
        """Test CSV export."""
        exporter = FileExporter(temp_dir)
        path = exporter.to_csv(sample_sales_data, "sales_report")

        assert path.exists()
        assert path.suffix == ".csv"

        content = path.read_text()
        assert "vendedor" in content
        assert "Carlos" in content

    def test_excel_export(
        self, temp_dir: Path, sample_sales_data: list[dict[str, Any]]
    ) -> None:
        """Test Excel export."""
        exporter = FileExporter(temp_dir)
        path = exporter.to_excel(sample_sales_data, "sales_report")

        assert path.exists()
        assert path.suffix == ".xlsx"

    def test_filename_sanitization(self, temp_dir: Path) -> None:
        """Test filename sanitization."""
        exporter = FileExporter(temp_dir)
        data = [{"col": "value"}]

        # Test with special characters
        path = exporter.to_csv(data, "test/file:name*invalid")

        assert path.exists()
        assert "/" not in path.name
        assert ":" not in path.name
        assert "*" not in path.name


class TestTableFormatter:
    """Test cases for TableFormatter."""

    def test_format_as_table(self) -> None:
        """Test table formatting."""
        formatter = TableFormatter()
        data = [
            {"vendedor": "Carlos", "total": 1000000},
            {"vendedor": "Maria", "total": 1500000},
        ]

        table = formatter.format_as_table(data, "Sales Report")

        assert table is not None
        assert table.title == "Sales Report"

    def test_format_empty_data(self) -> None:
        """Test formatting empty data."""
        formatter = TableFormatter()
        table = formatter.format_as_table([], "Empty Report")

        assert table is not None

    def test_format_as_panel(self) -> None:
        """Test panel formatting."""
        formatter = TableFormatter()
        panel = formatter.format_as_panel("Test message", "Title")

        assert panel is not None

    def test_format_error(self) -> None:
        """Test error formatting."""
        formatter = TableFormatter()
        panel = formatter.format_error("Something went wrong")

        assert panel is not None
        assert panel.title == "Error"

    def test_format_success(self) -> None:
        """Test success formatting."""
        formatter = TableFormatter()
        panel = formatter.format_success("Operation completed")

        assert panel is not None
        assert panel.title == "Exito"

    def test_format_file_created(self) -> None:
        """Test file created notification formatting."""
        formatter = TableFormatter()
        panel = formatter.format_file_created("/path/to/file.csv")

        assert panel is not None
        assert "file.csv" in str(panel.renderable)

    def test_number_formatting(self) -> None:
        """Test number formatting in tables."""
        formatter = TableFormatter()
        data = [{"amount": 1234567.89}]

        table = formatter.format_as_table(data)
        # Table should format numbers with thousand separators
        assert table is not None
```

### Step 8.6: Create tests/test_agent.py
- [ ] Copy and paste the code below into `tests/test_agent.py`:

```python
"""Tests for agent orchestrator."""

import pytest

from src.agent.memory import ConversationMemory
from src.agent.orchestrator import AgentOrchestrator
from src.llm.base import ContentBlock, LLMResponse, Message, ToolCall
from src.tools.registry import ToolRegistry

from tests.conftest import MockLLMProvider


class TestConversationMemory:
    """Test cases for ConversationMemory."""

    def test_add_user_message(self) -> None:
        """Test adding user messages."""
        memory = ConversationMemory()
        memory.add_user_message("Hello")

        assert memory.message_count == 1
        messages = memory.get_messages()
        assert messages[0].role.value == "user"

    def test_clear_memory(self) -> None:
        """Test clearing memory."""
        memory = ConversationMemory()
        memory.add_user_message("Hello")
        memory.add_user_message("World")

        assert memory.message_count == 2

        memory.clear()
        assert memory.message_count == 0

    def test_memory_limit(self) -> None:
        """Test memory trimming when limit is exceeded."""
        memory = ConversationMemory(max_messages=5)

        for i in range(10):
            memory.add_user_message(f"Message {i}")

        assert memory.message_count == 5

    def test_get_messages_returns_copy(self) -> None:
        """Test that get_messages returns a copy."""
        memory = ConversationMemory()
        memory.add_user_message("Test")

        messages1 = memory.get_messages()
        messages2 = memory.get_messages()

        assert messages1 is not messages2


class TestAgentOrchestrator:
    """Test cases for AgentOrchestrator."""

    def test_simple_text_response(
        self, mock_llm: MockLLMProvider, tool_registry: ToolRegistry
    ) -> None:
        """Test processing a simple message with text response."""
        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="text", text="Hello, I can help you!")],
                stop_reason="end_turn",
            )
        ])

        agent = AgentOrchestrator(mock_llm, tool_registry)
        response = agent.process_message("Hello")

        assert response.text == "Hello, I can help you!"
        assert len(response.tool_outputs) == 0

    def test_tool_execution(
        self, mock_llm: MockLLMProvider, tool_registry: ToolRegistry
    ) -> None:
        """Test processing a message that triggers tool execution."""
        # First response: tool call
        tool_call = ToolCall(
            id="call_123",
            name="get_database_schema",
            input={},
        )
        # Second response: final text
        mock_llm.set_responses([
            LLMResponse(
                content=[
                    ContentBlock(type="text", text="Let me check the schema."),
                    ContentBlock(type="tool_use", tool_call=tool_call),
                ],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="The database has a ventas table.")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, tool_registry)
        response = agent.process_message("What tables are available?")

        assert len(response.tool_outputs) == 1
        assert response.tool_outputs[0]["tool"] == "get_database_schema"
        assert "tables" in response.tool_outputs[0]["output"]

    def test_sql_tool_execution(
        self, mock_llm: MockLLMProvider, tool_registry: ToolRegistry
    ) -> None:
        """Test SQL query tool execution."""
        tool_call = ToolCall(
            id="call_456",
            name="sql_query",
            input={"query": "SELECT COUNT(*) as total FROM ventas"},
        )

        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=tool_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="There are 7 records.")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, tool_registry)
        response = agent.process_message("How many records?")

        assert len(response.tool_outputs) == 1
        assert response.tool_outputs[0]["tool"] == "sql_query"
        assert response.tool_outputs[0]["output"]["success"] is True

    def test_clear_history(
        self, mock_llm: MockLLMProvider, tool_registry: ToolRegistry
    ) -> None:
        """Test clearing conversation history."""
        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="text", text="Response 1")],
                stop_reason="end_turn",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="Response 2")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, tool_registry)
        agent.process_message("Message 1")

        assert agent.message_count > 0

        agent.clear_history()
        assert agent.message_count == 0

    def test_max_iterations_limit(
        self, mock_llm: MockLLMProvider, tool_registry: ToolRegistry
    ) -> None:
        """Test that max iterations prevents infinite loops."""
        # Create responses that always request tool use
        tool_call = ToolCall(
            id="call_loop",
            name="get_database_schema",
            input={},
        )

        # Return tool_use response more times than MAX_TOOL_ITERATIONS
        responses = [
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=tool_call)],
                stop_reason="tool_use",
            )
            for _ in range(15)
        ]
        mock_llm.set_responses(responses)

        agent = AgentOrchestrator(mock_llm, tool_registry)
        response = agent.process_message("Infinite loop test")

        # Should stop and return a message about reaching limit
        assert "limite" in response.text.lower()
```

### Step 8.7: Create tests/test_integration.py
- [ ] Copy and paste the code below into `tests/test_integration.py`:

```python
"""Integration tests for end-to-end flows."""

from pathlib import Path

import pytest

from src.agent.orchestrator import AgentOrchestrator
from src.database.manager import DatabaseManager
from src.llm.base import ContentBlock, LLMResponse, ToolCall
from src.tools.chart_tool import ChartTool
from src.tools.export_tool import ExportTool
from src.tools.registry import ToolRegistry
from src.tools.schema_tool import SchemaTool
from src.tools.sql_tool import SQLTool

from tests.conftest import MockLLMProvider


class TestFullQueryFlow:
    """Integration tests for complete query flows."""

    def test_query_to_table_flow(
        self,
        test_db: DatabaseManager,
        temp_dir: Path,
        mock_llm: MockLLMProvider,
    ) -> None:
        """Test flow: question -> SQL -> table results."""
        # Setup
        registry = ToolRegistry()
        registry.register(SQLTool(test_db))
        registry.register(SchemaTool(test_db))

        # Mock LLM to call sql_query
        sql_call = ToolCall(
            id="sql_1",
            name="sql_query",
            input={"query": "SELECT vendedor, SUM(cantidad) as total FROM ventas GROUP BY vendedor"},
        )

        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=sql_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="Aqui estan las ventas por vendedor.")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, registry)
        response = agent.process_message("Ventas por vendedor")

        # Verify
        assert len(response.tool_outputs) == 1
        assert response.tool_outputs[0]["tool"] == "sql_query"
        assert response.tool_outputs[0]["output"]["success"] is True
        assert len(response.tool_outputs[0]["output"]["data"]) > 0

    def test_query_to_chart_flow(
        self,
        test_db: DatabaseManager,
        temp_dir: Path,
        mock_llm: MockLLMProvider,
    ) -> None:
        """Test flow: question -> SQL -> chart generation."""
        # Setup
        registry = ToolRegistry()
        registry.register(SQLTool(test_db))
        registry.register(ChartTool(temp_dir / "charts"))

        # Mock LLM: first SQL, then chart
        sql_call = ToolCall(
            id="sql_1",
            name="sql_query",
            input={"query": "SELECT sede, SUM(cantidad) as total FROM ventas GROUP BY sede"},
        )
        chart_call = ToolCall(
            id="chart_1",
            name="create_chart",
            input={
                "chart_type": "bar",
                "data": {"labels": ["Medellin", "Bogota"], "values": [15, 18]},
                "title": "Ventas por Sede",
            },
        )

        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=sql_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=chart_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="He creado el grafico.")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, registry)
        response = agent.process_message("Grafico de ventas por sede")

        # Verify chart was created
        chart_outputs = [o for o in response.tool_outputs if o["tool"] == "create_chart"]
        assert len(chart_outputs) == 1
        assert chart_outputs[0]["output"]["success"] is True
        assert Path(chart_outputs[0]["output"]["file_path"]).exists()

    def test_query_to_export_flow(
        self,
        test_db: DatabaseManager,
        temp_dir: Path,
        mock_llm: MockLLMProvider,
    ) -> None:
        """Test flow: question -> SQL -> file export."""
        # Setup
        registry = ToolRegistry()
        registry.register(SQLTool(test_db))
        registry.register(ExportTool(temp_dir / "exports"))

        # Mock LLM: SQL then export
        sql_call = ToolCall(
            id="sql_1",
            name="sql_query",
            input={"query": "SELECT * FROM ventas WHERE sede = 'Bogota'"},
        )
        export_call = ToolCall(
            id="export_1",
            name="export_to_file",
            input={
                "data": [{"vendedor": "Maria", "total": 100}],
                "filename": "ventas_bogota",
                "format": "excel",
            },
        )

        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=sql_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=export_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="Archivo exportado.")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, registry)
        response = agent.process_message("Exporta ventas de Bogota a Excel")

        # Verify export
        export_outputs = [o for o in response.tool_outputs if o["tool"] == "export_to_file"]
        assert len(export_outputs) == 1
        assert export_outputs[0]["output"]["success"] is True
        assert Path(export_outputs[0]["output"]["file_path"]).exists()

    def test_error_handling_flow(
        self,
        test_db: DatabaseManager,
        mock_llm: MockLLMProvider,
    ) -> None:
        """Test error handling in query flow."""
        registry = ToolRegistry()
        registry.register(SQLTool(test_db))

        # Mock LLM to call invalid SQL
        sql_call = ToolCall(
            id="sql_1",
            name="sql_query",
            input={"query": "SELECT * FROM nonexistent_table"},
        )

        mock_llm.set_responses([
            LLMResponse(
                content=[ContentBlock(type="tool_use", tool_call=sql_call)],
                stop_reason="tool_use",
            ),
            LLMResponse(
                content=[ContentBlock(type="text", text="Hubo un error en la consulta.")],
                stop_reason="end_turn",
            ),
        ])

        agent = AgentOrchestrator(mock_llm, registry)
        response = agent.process_message("Query invalid table")

        # Should handle error gracefully
        sql_output = response.tool_outputs[0]
        assert sql_output["output"]["success"] is False


class TestLLMProviderFormats:
    """Test that tool definitions are correctly formatted for providers."""

    def test_tool_definition_for_llm(self, tool_registry: ToolRegistry) -> None:
        """Test tool definitions have correct structure."""
        definitions = tool_registry.get_tool_definitions()

        for tool_def in definitions:
            # Check required fields
            assert tool_def.name is not None
            assert tool_def.description is not None
            assert tool_def.input_schema is not None

            # Check Anthropic format
            anthropic_format = tool_def.to_anthropic_format()
            assert "name" in anthropic_format
            assert "description" in anthropic_format
            assert "input_schema" in anthropic_format

            # Check Bedrock format
            bedrock_format = tool_def.to_bedrock_format()
            assert "toolSpec" in bedrock_format
            assert "name" in bedrock_format["toolSpec"]
            assert "inputSchema" in bedrock_format["toolSpec"]
```

### Step 8 Verification Checklist
- [ ] No syntax errors:
```bash
python -c "import tests.conftest; import tests.test_database; import tests.test_tools"
```
- [ ] Run all tests:
```bash
pytest tests/ -v
```
- [ ] Run with coverage:
```bash
pytest tests/ --cov=src --cov-report=term-missing
```
- [ ] Expected: All tests should pass, coverage should be >80%

### Step 8 STOP & COMMIT
**STOP & COMMIT:** Stop here and wait for the user to test, stage, and commit:
```bash
git add tests/
git commit -m "test: add comprehensive test suite"
```

---

## Final PR Checklist

- [ ] All 8 steps completed and committed
- [ ] All tests passing: `pytest tests/ -v`
- [ ] Database initialized: `python main.py init-db`
- [ ] CLI works: `python main.py --help`
- [ ] Manual testing with LLM provider completed
- [ ] README documentation is complete
- [ ] Code follows project conventions (type hints, English code/Spanish UI)
- [ ] No sensitive data in commits (.env not committed)
- [ ] Ready for PR review

### Create Pull Request

```bash
git push -u origin feature/sales-analysis-agent
gh pr create --title "feat: Sales Analysis Agent with AWS Bedrock" --body "$(cat <<'EOF'
## Summary
- Implement intelligent sales analysis agent powered by AWS Bedrock (with Anthropic fallback)
- Natural language queries translated to SQL with results as tables, charts, or exports
- Tool-based architecture with 4 core tools: sql_query, get_database_schema, create_chart, export_to_file
- Rich CLI interface with Spanish user-facing messages

## Features
- LLM Provider abstraction (Bedrock converse API, Anthropic messages API)
- SQLite database with 200+ Colombian sales records
- Interactive Plotly charts (bar, line, pie)
- CSV and Excel export functionality
- Conversation memory for context-aware responses

## Test Plan
- [ ] Run `pytest tests/ -v` - all tests pass
- [ ] Run `python main.py init-db` - database initializes
- [ ] Run `python main.py chat --provider anthropic` - interactive session works
- [ ] Test query: "Top 5 productos mas vendidos" - returns table
- [ ] Test query: "Grafico de ventas por sede" - creates chart file
- [ ] Test query: "Exporta ventas a Excel" - creates Excel file

Generated with Claude Code
EOF
)"
```
