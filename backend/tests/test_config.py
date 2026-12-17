from __future__ import annotations

import pytest

from learning_plan.config import SettingsError, load_settings

ENV_KEYS = (
    "API_RATE_LIMIT_PER_MIN",
    "LLM_API_KEY",
    "LLM_BASE_URL",
    "LLM_MODEL",
    "LLM_TIMEOUT",
    "LLM_TEMPERATURE",
    "LLM_JSON_MODE",
    "MOCK_LLM",
)


@pytest.fixture(autouse=True)
def clear_settings_env(monkeypatch):
    for key in ENV_KEYS:
        monkeypatch.delenv(key, raising=False)


def test_default_settings():
    settings = load_settings()
    assert settings.rate_limit_per_min == 30
    assert settings.llm_api_key == ""
    assert settings.llm_base_url == "https://api.deepseek.com/v1"
    assert settings.llm_model == "deepseek-chat"
    assert settings.llm_timeout == 90.0
    assert settings.llm_temperature == 0.7
    assert settings.llm_json_mode is True
    assert settings.mock_llm is False


def test_rate_limit_zero_disables_limit(monkeypatch):
    monkeypatch.setenv("API_RATE_LIMIT_PER_MIN", "0")
    assert load_settings().rate_limit_per_min == 0


def test_bool_values_are_parsed(monkeypatch):
    monkeypatch.setenv("MOCK_LLM", "yes")
    monkeypatch.setenv("LLM_JSON_MODE", "off")
    settings = load_settings()
    assert settings.mock_llm is True
    assert settings.llm_json_mode is False


@pytest.mark.parametrize(
    "key, value, fragment",
    [
        ("API_RATE_LIMIT_PER_MIN", "abc", "API_RATE_LIMIT_PER_MIN"),
        ("API_RATE_LIMIT_PER_MIN", "-1", "不能小于 0"),
        ("LLM_TIMEOUT", "abc", "LLM_TIMEOUT"),
        ("LLM_TIMEOUT", "0", "必须大于 0"),
        ("LLM_TEMPERATURE", "3", "0 到 2"),
        ("LLM_TEMPERATURE", "nan", "有限数字"),
        ("LLM_BASE_URL", "ftp://example.com", "LLM_BASE_URL"),
        ("LLM_MODEL", "   ", "LLM_MODEL"),
        ("MOCK_LLM", "maybe", "MOCK_LLM"),
        ("LLM_JSON_MODE", "maybe", "LLM_JSON_MODE"),
    ],
)
def test_invalid_settings_fail_fast(monkeypatch, key, value, fragment):
    monkeypatch.setenv(key, value)
    with pytest.raises(SettingsError) as exc_info:
        load_settings()
    assert fragment in str(exc_info.value)
