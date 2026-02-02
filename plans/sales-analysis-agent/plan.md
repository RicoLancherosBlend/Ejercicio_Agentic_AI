# Sales Analysis Agent

**Branch:** `feature/sales-analysis-agent`
**Description:** Implement an intelligent sales analysis agent that translates natural language questions into SQL queries and returns results as tables, charts, or exportable files.

## Goal

Build a conversational AI agent powered by AWS Bedrock (with Anthropic API fallback) that enables users to analyze sales data through natural language queries. The agent uses a tool-based architecture to execute SQL queries, generate visualizations, and export data, providing an intuitive CLI experience for business intelligence.

---

## Implementation Steps

### Step 1: Project Foundation and Configuration

**Files:**
- `pyproject.toml`
- `.env.example`
- `.gitignore`
- `config/__init__.py`
- `config/settings.py`
- `src/__init__.py`

**What:** Set up the Python project structure with pyproject.toml for dependency management (using modern Python packaging), environment configuration with pydantic-settings, and basic project scaffolding. This establishes the foundation for all subsequent development.

**Dependencies to install:**
- Core: `boto3`, `anthropic`, `pydantic`, `pydantic-settings`, `plotly`, `pandas`, `openpyxl`, `rich`, `typer`, `python-dotenv`
- Dev: `pytest`, `ruff`

**Configuration Settings (pydantic-settings):**
```python
class Settings(BaseSettings):
    # LLM Provider
    llm_provider: Literal["bedrock", "anthropic"] = "bedrock"

    # AWS Bedrock
    aws_region: str = "us-east-1"
    aws_profile: str | None = None
    bedrock_model_id: str = "anthropic.claude-3-sonnet-20240229-v1:0"  # Use Haiku for cost optimization in production

    # Anthropic
    anthropic_api_key: str | None = None
    anthropic_model: str = "claude-3-5-sonnet-latest"

    # Database
    database_path: Path = Path("./data/ventas.db")

    # Outputs
    outputs_dir: Path = Path("./outputs")
    charts_dir: Path = Path("./outputs/charts")
    exports_dir: Path = Path("./outputs/exports")
```

**Testing:** Run `python -c "from config.settings import get_settings; print(get_settings())"` to verify configuration loads correctly.

---

### Step 2: Database Layer and Seed Data

**Files:**
- `src/database/__init__.py`
- `src/database/manager.py`
- `src/database/models.py`
- `data/seed_data.sql`
- `data/.gitkeep`

**What:** Implement the DatabaseManager class for SQLite operations including connection management, query execution (SELECT only for security), and schema introspection. Create seed data with 200+ realistic sales records covering 8 vendors, 5 Colombian cities, and 15+ products over 6 months.

**DatabaseManager Interface:**
```python
class DatabaseManager:
    def __init__(self, db_path: Path)
    def execute_query(self, query: str) -> list[dict]  # SELECT only
    def get_schema(self) -> dict  # Table structure info
    def validate_query(self, query: str) -> bool  # Security check
```

**Seed Data Requirements:**
- Vendors: 8 Colombian names (e.g., Carlos Martinez, Maria Lopez, etc.)
- Cities: Medellin, Bogota, Cali, Barranquilla, Cartagena
- Products: 15+ items (electronics, office supplies, etc.)
- Records: 200+ with dates spanning last 6 months
- Prices: 10,000 - 500,000 COP range

**Testing:** Run `pytest tests/test_database.py` with tests for query execution, schema retrieval, and SQL injection prevention.

---

### Step 3: LLM Provider Abstraction Layer

**Files:**
- `src/llm/__init__.py`
- `src/llm/base.py`
- `src/llm/bedrock.py`
- `src/llm/anthropic.py`

**What:** Create an abstract LLMProvider interface and implement concrete providers for AWS Bedrock (converse API) and Anthropic (messages API). Both must support tool_use with a unified interface for the orchestrator.

**LLMProvider Interface:**
```python
class LLMProvider(ABC):
    @abstractmethod
    def send_message(
        self,
        messages: list[Message],
        tools: list[Tool],
        system_prompt: str
    ) -> LLMResponse

    @abstractmethod
    def format_tool_result(
        self,
        tool_use_id: str,
        result: Any
    ) -> ToolResult
```

**Bedrock Implementation Notes:**
- Use `boto3.client('bedrock-runtime')` with `converse()` API
- Tools defined in `toolConfig` with `toolSpec` structure
- Handle `stop_reason == 'tool_use'` for tool execution
- Return tool results via `toolResult` in user message

**Anthropic Implementation Notes:**
- Use `anthropic.Anthropic()` client with `messages.create()`
- Tools defined in `tools` parameter with `input_schema`
- Handle `stop_reason == 'tool_use'` and `tool_use` content blocks
- Return tool results via `tool_result` content block

**Testing:** Run `pytest tests/test_llm.py` with mocked API responses to verify both providers handle tool_use correctly.

---

### Step 4: Tool Definitions and Registry

**Files:**
- `src/tools/__init__.py`
- `src/tools/registry.py`
- `src/tools/sql_tool.py`
- `src/tools/schema_tool.py`
- `src/tools/chart_tool.py`
- `src/tools/export_tool.py`

**What:** Implement the four core tools (sql_query, get_database_schema, create_chart, export_to_file) with their JSON schemas and execution logic. Create a ToolRegistry that manages tool registration and execution dispatch.

**Tool Definitions:**

1. **sql_query**
   - Input: `query: str` (SELECT statement)
   - Output: `list[dict]` of results
   - Validation: Only SELECT allowed, parameterized execution

2. **get_database_schema**
   - Input: None
   - Output: `dict` with table names, columns, types

3. **create_chart**
   - Input: `chart_type: enum[bar, line, pie]`, `data: {labels, values}`, `title`, `x_label?`, `y_label?`
   - Output: `str` file path to generated HTML chart

4. **export_to_file**
   - Input: `data: list[dict]`, `filename: str`, `format: enum[csv, excel]`
   - Output: `str` file path to exported file

**ToolRegistry Interface:**
```python
class ToolRegistry:
    def register(self, tool: Tool) -> None
    def get_tool_definitions(self) -> list[dict]  # For LLM
    def execute(self, tool_name: str, inputs: dict) -> Any
```

**Testing:** Run `pytest tests/test_tools.py` with tests for each tool's execution and schema validation.

---

### Step 5: Output Formatters (Charts, Exports, Tables)

**Files:**
- `src/outputs/__init__.py`
- `src/outputs/charts.py`
- `src/outputs/exporters.py`
- `src/outputs/formatters.py`
- `outputs/charts/.gitkeep`
- `outputs/exports/.gitkeep`

**What:** Implement output generation modules: Plotly-based chart engine (bar, line, pie), file exporters (CSV via pandas, Excel via openpyxl), and Rich-based table formatter for CLI display.

**ChartEngine (Plotly):**
```python
class ChartEngine:
    def create_bar_chart(data, title, x_label, y_label) -> Path
    def create_line_chart(data, title, x_label, y_label) -> Path
    def create_pie_chart(data, title) -> Path
```

**FileExporter:**
```python
class FileExporter:
    def to_csv(data: list[dict], filename: str) -> Path
    def to_excel(data: list[dict], filename: str) -> Path
```

**TableFormatter (Rich):**
```python
class TableFormatter:
    def format_as_table(data: list[dict], title: str | None) -> Table
    def format_as_text(message: str) -> Panel
```

**Testing:** Run `pytest tests/test_outputs.py` to verify chart generation, file export, and table formatting.

---

### Step 6: Agent Orchestrator and Conversation Memory

**Files:**
- `src/agent/__init__.py`
- `src/agent/orchestrator.py`
- `src/agent/prompts.py`
- `src/agent/memory.py`

**What:** Implement the AgentOrchestrator that manages the conversation loop, coordinates LLM calls with tool execution, and maintains conversation history. Include the system prompt and message memory management.

**AgentOrchestrator Flow:**
1. Receive user message
2. Add to conversation history
3. Send history + tools to LLM
4. If response contains `tool_use`:
   - Execute tool(s) via ToolRegistry
   - Send tool results back to LLM
   - Repeat until no more tool calls
5. Format and return final response

**ConversationMemory:**
```python
class ConversationMemory:
    def add_user_message(self, content: str) -> None
    def add_assistant_message(self, content: list) -> None
    def add_tool_result(self, tool_use_id: str, result: Any) -> None
    def get_messages(self) -> list[Message]
    def clear(self) -> None
```

**System Prompt:** (from context document - sales analysis expert, SQL generation, visualization decisions)

**Testing:** Run `pytest tests/test_agent.py` with mocked LLM to verify orchestration loop handles tool_use correctly.

---

### Step 7: CLI Interface with Rich/Typer

**Files:**
- `main.py`
- `README.md`

**What:** Create the interactive CLI using Typer for commands and Rich for beautiful output. Implement the main conversation loop with commands for exit and history clearing, spinner feedback during operations, and formatted output display.

**CLI Features:**
- Welcome banner with Rich Panel
- Input prompt with `>` indicator
- Spinner during LLM/tool operations
- Formatted table output
- File creation notifications
- Commands: `salir`/`exit`, `limpiar`/`clear`
- Error handling with friendly messages

**CLI Structure:**
```python
@app.command()
def chat(provider: str = "bedrock"):
    """Start interactive sales analysis session"""

@app.command()
def init_db():
    """Initialize database with seed data"""

@app.command()
def query(question: str):
    """Single question mode (non-interactive)"""
```

**README Contents:**
- Project overview
- Installation instructions (pyproject.toml)
- Configuration (.env setup)
- Usage examples
- Architecture diagram
- Tool descriptions

**Testing:** Manual testing with example queries:
1. "Top 5 productos mas vendidos en Medellin" -> Table + Chart
2. "Guarda las ventas por vendedor en CSV" -> File export
3. "Mejor vendedor en Bogota?" -> Text response

---

### Step 8: Testing Suite and Final Polish

**Files:**
- `tests/__init__.py`
- `tests/conftest.py`
- `tests/test_database.py`
- `tests/test_tools.py`
- `tests/test_llm.py`
- `tests/test_outputs.py`
- `tests/test_agent.py`
- `tests/test_integration.py`

**What:** Complete the test suite with unit tests for all components and integration tests for end-to-end flows. Add pytest fixtures for database, mocked LLM responses, and test data.

**Test Categories:**
1. **Unit Tests:**
   - DatabaseManager query execution and security
   - Each tool's execution logic
   - LLM provider response parsing
   - Output formatters

2. **Integration Tests:**
   - Full query flow (question -> SQL -> response)
   - Chart generation flow
   - File export flow
   - Error handling paths

**Fixtures:**
```python
@pytest.fixture
def test_db():
    """In-memory SQLite with test data"""

@pytest.fixture
def mock_llm():
    """Mocked LLM provider with predefined responses"""

@pytest.fixture
def tool_registry(test_db):
    """Registry with tools connected to test DB"""
```

**Testing:** Run `pytest --cov=src` to verify >80% code coverage.

---

## Architecture Summary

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
    |         +---> sql_tool -----> DatabaseManager
    |         +---> schema_tool --> DatabaseManager
    |         +---> chart_tool ---> ChartEngine
    |         +---> export_tool --> FileExporter
    |
    +---> ConversationMemory
    |
    v
TableFormatter (Rich output)
```

## File Structure (Final)

```
sales_agent/
├── pyproject.toml
├── .env.example
├── .gitignore
├── README.md
├── main.py
├── config/
│   ├── __init__.py
│   └── settings.py
├── data/
│   ├── ventas.db (generated)
│   └── seed_data.sql
├── src/
│   ├── __init__.py
│   ├── llm/
│   │   ├── __init__.py
│   │   ├── base.py
│   │   ├── bedrock.py
│   │   └── anthropic.py
│   ├── tools/
│   │   ├── __init__.py
│   │   ├── registry.py
│   │   ├── sql_tool.py
│   │   ├── chart_tool.py
│   │   ├── export_tool.py
│   │   └── schema_tool.py
│   ├── database/
│   │   ├── __init__.py
│   │   ├── manager.py
│   │   └── models.py
│   ├── outputs/
│   │   ├── __init__.py
│   │   ├── charts.py
│   │   ├── exporters.py
│   │   └── formatters.py
│   └── agent/
│       ├── __init__.py
│       ├── orchestrator.py
│       ├── prompts.py
│       └── memory.py
├── outputs/
│   ├── charts/
│   └── exports/
└── tests/
    ├── __init__.py
    ├── conftest.py
    ├── test_database.py
    ├── test_tools.py
    ├── test_llm.py
    ├── test_outputs.py
    ├── test_agent.py
    └── test_integration.py
```

## Commit Strategy

| Step | Commit Message |
|------|----------------|
| 1 | `feat: initialize project structure and configuration` |
| 2 | `feat: implement database layer with seed data` |
| 3 | `feat: add LLM provider abstraction (Bedrock + Anthropic)` |
| 4 | `feat: implement tool definitions and registry` |
| 5 | `feat: add output formatters (charts, exports, tables)` |
| 6 | `feat: implement agent orchestrator with conversation memory` |
| 7 | `feat: create CLI interface with Rich/Typer` |
| 8 | `test: add comprehensive test suite` |

## Language Guidelines

- **Code, comments, README:** English (professional standard)
- **CLI messages, user-facing text:** Spanish (target users are Colombian)

## Security Considerations

1. **SQL Injection Prevention:**
   - Only allow SELECT statements
   - Use parameterized queries where possible
   - Validate query structure before execution

2. **Environment Variables:**
   - Never commit `.env` file
   - Use `.env.example` as template
   - AWS credentials via boto3 profile or environment

3. **Error Handling:**
   - Don't expose SQL errors to users
   - Log errors internally
   - Return friendly error messages

## Dependencies (pyproject.toml)

```toml
[project]
name = "sales-agent"
version = "0.1.0"
requires-python = ">=3.12"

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
```
