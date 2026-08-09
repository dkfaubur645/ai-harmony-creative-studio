from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_env: str = "development"
    host: str = "0.0.0.0"
    port: int = 8787
    database_url: str = "sqlite:///./data/ai_studio.db"
    redis_url: str = ""
    ai_provider: str = "hybrid"
    ai_api_key: str = ""
    deepseek_api_key: str = ""
    volcengine_api_key: str = ""
    ai_text_model: str = "deepseek-chat"
    ai_vision_model: str = "doubao-seed-2-0-lite-260215"
    ai_image_model: str = "doubao-seedream-5-0-lite-260128"
    ai_video_model: str = "doubao-seedance-2-0-fast-260128"
    public_base_url: str = "http://127.0.0.1:8787"
    generated_dir: Path = Path("generated")
    pdftoppm_path: str = "pdftoppm"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def configured(self) -> bool:
        return self.text_configured

    @property
    def text_api_key(self) -> str:
        if self.deepseek_api_key:
            return self.deepseek_api_key
        return self.ai_api_key if self.ai_provider == "deepseek" else ""

    @property
    def media_api_key(self) -> str:
        if self.volcengine_api_key:
            return self.volcengine_api_key
        return self.ai_api_key if self.ai_provider in ("volcengine", "hybrid") else ""

    @property
    def text_configured(self) -> bool:
        return bool(self.text_api_key)

    @property
    def media_configured(self) -> bool:
        return bool(self.media_api_key)


@lru_cache
def get_settings() -> Settings:
    settings = Settings()
    settings.generated_dir.mkdir(parents=True, exist_ok=True)
    if settings.database_url.startswith("sqlite"):
        Path("data").mkdir(parents=True, exist_ok=True)
    return settings
