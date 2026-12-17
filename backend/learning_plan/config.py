from __future__ import annotations

import math
import os
from dataclasses import dataclass

DEFAULT_RATE_LIMIT_PER_MIN = 30
DEFAULT_LLM_BASE_URL = "https://api.deepseek.com/v1"
DEFAULT_LLM_MODEL = "deepseek-chat"
DEFAULT_LLM_TIMEOUT = 90.0
DEFAULT_LLM_TEMPERATURE = 0.7

_TRUE_VALUES = {"1", "true", "yes", "on"}
_FALSE_VALUES = {"0", "false", "no", "off", ""}


class SettingsError(ValueError):
    """启动配置不合法（message 可直接展示给运维）。"""


@dataclass(frozen=True)
class AppSettings:
    rate_limit_per_min: int
    llm_api_key: str
    llm_base_url: str
    llm_model: str
    llm_timeout: float
    llm_temperature: float
    llm_json_mode: bool
    mock_llm: bool


def _parse_int(name: str, raw: str) -> int:
    try:
        value = int(raw.strip())
    except ValueError as exc:
        raise SettingsError(f"{name} 必须是整数，当前值：{raw!r}") from exc
    return value


def _parse_float(name: str, raw: str) -> float:
    try:
        value = float(raw.strip())
    except ValueError as exc:
        raise SettingsError(f"{name} 必须是数字，当前值：{raw!r}") from exc
    if not math.isfinite(value):
        raise SettingsError(f"{name} 必须是有限数字，当前值：{raw!r}")
    return value


def _parse_bool(name: str, raw: str) -> bool:
    normalized = raw.strip().lower()
    if normalized in _TRUE_VALUES:
        return True
    if normalized in _FALSE_VALUES:
        return False
    raise SettingsError(f"{name} 必须是 1/0/true/false/yes/no/on/off，当前值：{raw!r}")


def load_settings() -> AppSettings:
    rate_limit_per_min = _parse_int(
        "API_RATE_LIMIT_PER_MIN",
        os.getenv("API_RATE_LIMIT_PER_MIN", str(DEFAULT_RATE_LIMIT_PER_MIN)),
    )
    if rate_limit_per_min < 0:
        raise SettingsError("API_RATE_LIMIT_PER_MIN 不能小于 0（设为 0 可关闭限流）")

    base_url = os.getenv("LLM_BASE_URL", DEFAULT_LLM_BASE_URL).strip().rstrip("/")
    if not base_url.startswith(("http://", "https://")):
        raise SettingsError(f"LLM_BASE_URL 需以 http:// 或 https:// 开头，当前值：{base_url!r}")

    model = os.getenv("LLM_MODEL", DEFAULT_LLM_MODEL).strip()
    if not model:
        raise SettingsError("LLM_MODEL 不能为空")

    timeout = _parse_float("LLM_TIMEOUT", os.getenv("LLM_TIMEOUT", str(DEFAULT_LLM_TIMEOUT)))
    if timeout <= 0:
        raise SettingsError("LLM_TIMEOUT 必须大于 0 秒")

    temperature = _parse_float(
        "LLM_TEMPERATURE",
        os.getenv("LLM_TEMPERATURE", str(DEFAULT_LLM_TEMPERATURE)),
    )
    if not 0 <= temperature <= 2:
        raise SettingsError("LLM_TEMPERATURE 需在 0 到 2 之间")

    return AppSettings(
        rate_limit_per_min=rate_limit_per_min,
        llm_api_key=os.getenv("LLM_API_KEY", "").strip(),
        llm_base_url=base_url,
        llm_model=model,
        llm_timeout=timeout,
        llm_temperature=temperature,
        llm_json_mode=_parse_bool("LLM_JSON_MODE", os.getenv("LLM_JSON_MODE", "true")),
        mock_llm=_parse_bool("MOCK_LLM", os.getenv("MOCK_LLM", "0")),
    )
