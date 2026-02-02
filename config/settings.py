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
