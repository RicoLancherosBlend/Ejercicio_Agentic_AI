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
```

3. Install dependencies:
```bash
pip install -e ".[dev]"
```

4. Copy the environment template and configure:
```bash
cp .env.example .env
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

```bash
python main.py chat
python main.py chat --provider anthropic
```

### Single Query Mode

```bash
python main.py query "Top 5 productos mas vendidos"
```

### Database Commands

```bash
python main.py init-db
python main.py schema
```

## Available Tools

| Tool | Description |
|------|-------------|
| sql_query | Execute SQL SELECT queries on sales data |
| get_database_schema | Get database structure information |
| create_chart | Generate interactive charts (bar, line, pie) |
| export_to_file | Export data to CSV or Excel files |

## Development

Run tests:
```bash
pytest tests/ -v
```

Run with coverage:
```bash
pytest tests/ --cov=src
```

## License

MIT License
# Ejercicio_Agentic_AI
