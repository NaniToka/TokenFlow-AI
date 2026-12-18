from fastapi.testclient import TestClient

from app.core.config import Settings
from app.main import app

client = TestClient(app)


def test_health_and_root_support_get_and_head():
    assert client.get("/health").status_code == 200
    assert client.head("/health").status_code == 200
    assert client.get("/api/v1/health").status_code == 200
    assert client.head("/api/v1/health").status_code == 200
    assert client.get("/").status_code == 200
    assert client.head("/").status_code == 200


def test_settings_supports_render_env_vars(monkeypatch):
    monkeypatch.setenv("GEMINI_API_KEY", "test_render_gemini_key_12345")
    monkeypatch.setenv("RENDER_EXTERNAL_URL", "https://tokenflow-ai.onrender.com/")
    cfg = Settings()
    assert cfg.llm.GEMINI_API_KEY == "test_render_gemini_key_12345"
    assert "https://tokenflow-ai.onrender.com" in cfg.cors_origins
