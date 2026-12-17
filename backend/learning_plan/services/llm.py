"""大模型调用与学习计划解析。

任何兼容 OpenAI Chat Completions 协议的服务都可以使用：
- DeepSeek:      https://api.deepseek.com/v1        (deepseek-chat)
- 通义千问:       https://dashscope.aliyuncs.com/compatible-mode/v1 (qwen-plus)
- 智谱 GLM:      https://open.bigmodel.cn/api/paas/v4 (glm-4-plus)
- Moonshot:      https://api.moonshot.cn/v1         (moonshot-v1-8k)
- 本地 Ollama:   http://localhost:11434/v1          (qwen2.5:7b)
"""

from __future__ import annotations

import asyncio
import json
import re
from dataclasses import dataclass
from typing import Any

import httpx

from ..config import AppSettings, load_settings
from ..domain.curriculum import CURRICULUM
from ..error_codes import ErrorCode
from .prompt_builder import build_messages


class LLMError(Exception):
    """面向用户的大模型调用错误（message 可直接展示在前端）。"""

    def __init__(self, message: str, code: ErrorCode = ErrorCode.LLM_UPSTREAM) -> None:
        super().__init__(message)
        self.code = code


@dataclass
class LLMSettings:
    api_key: str
    base_url: str
    model: str
    timeout: float
    temperature: float
    json_mode: bool
    mock: bool

    @classmethod
    def from_settings(cls, settings: AppSettings) -> "LLMSettings":
        return cls(
            api_key=settings.llm_api_key,
            base_url=settings.llm_base_url,
            model=settings.llm_model,
            timeout=settings.llm_timeout,
            temperature=settings.llm_temperature,
            json_mode=settings.llm_json_mode,
            mock=settings.mock_llm,
        )

    @classmethod
    def from_env(cls) -> "LLMSettings":
        return cls.from_settings(load_settings())


@dataclass
class PlanResult:
    plan: dict[str, Any]
    raw_text: str


def llm_status(settings: AppSettings | None = None) -> dict[str, Any]:
    """返回可公开的大模型配置状态（绝不包含 API Key），供健康检查排查问题。"""
    current = settings or load_settings()
    return {
        "configured": bool(current.llm_api_key) or current.mock_llm,
        "mock": current.mock_llm,
        "model": current.llm_model,
    }


async def _chat_completion(settings: LLMSettings, messages: list[dict[str, str]]) -> str:
    url = f"{settings.base_url}/chat/completions"
    headers = {
        "Authorization": f"Bearer {settings.api_key}",
        "Content-Type": "application/json",
    }
    payload: dict[str, Any] = {
        "model": settings.model,
        "messages": messages,
        "temperature": settings.temperature,
    }
    if settings.json_mode:
        payload["response_format"] = {"type": "json_object"}

    retryable_status = {429, 500, 502, 503, 504}
    try:
        async with httpx.AsyncClient(timeout=settings.timeout) as client:
            for attempt in range(2):
                response = await client.post(url, headers=headers, json=payload)
                if response.status_code == 400 and "response_format" in payload:
                    payload.pop("response_format")
                    response = await client.post(url, headers=headers, json=payload)
                if response.status_code in retryable_status and attempt == 0:
                    await asyncio.sleep(1.0)
                    continue
                break
    except httpx.TimeoutException as exc:
        raise LLMError("大模型响应超时，请稍后重试。", ErrorCode.LLM_TIMEOUT) from exc
    except httpx.HTTPError as exc:
        raise LLMError("无法连接大模型服务，请检查后端网络或 LLM_BASE_URL 配置。") from exc

    if response.status_code == 401:
        raise LLMError("大模型服务鉴权失败，请检查后端 .env 中的 LLM_API_KEY。")
    if response.status_code == 403:
        raise LLMError("大模型服务拒绝访问，请检查 API Key 权限或模型名称。")
    if response.status_code == 404:
        raise LLMError(f"大模型接口或模型不存在，请检查 LLM_BASE_URL 与 LLM_MODEL（当前模型：{settings.model}）。")
    if response.status_code == 429:
        raise LLMError("大模型服务请求过于频繁或额度不足，请稍后再试。")
    if response.status_code >= 400:
        detail = _extract_error_message(response)
        raise LLMError(f"大模型服务返回异常（HTTP {response.status_code}）{('：' + detail) if detail else ''}")

    try:
        data = response.json()
        content = data["choices"][0]["message"]["content"]
    except (ValueError, KeyError, IndexError, TypeError) as exc:
        raise LLMError("大模型返回格式异常，未能读取到生成内容。") from exc

    if not isinstance(content, str) or not content.strip():
        raise LLMError("大模型返回了空内容，请稍后重试。")
    return content.strip()


def _extract_error_message(response: httpx.Response) -> str:
    try:
        body = response.json()
        error = body.get("error", body)
        if isinstance(error, dict):
            message = error.get("message") or error.get("msg") or ""
            return str(message)[:160]
    except ValueError:
        pass
    return response.text.strip()[:160]


def _strip_code_fence(text: str) -> str:
    cleaned = text.strip()
    fence = re.match(r"^```(?:json)?\s*(.*?)\s*```$", cleaned, flags=re.DOTALL | re.IGNORECASE)
    if fence:
        return fence.group(1).strip()
    start = cleaned.find("{")
    end = cleaned.rfind("}")
    if start != -1 and end > start:
        return cleaned[start : end + 1]
    return cleaned


def _as_text(value: Any, fallback: str = "") -> str:
    if value is None:
        return fallback
    if isinstance(value, str):
        return value.strip()
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, list):
        return "；".join(_as_text(item) for item in value if _as_text(item))
    if isinstance(value, dict):
        return "；".join(_as_text(item) for item in value.values() if _as_text(item))
    return fallback


def _as_text_list(value: Any, limit: int = 12) -> list[str]:
    if isinstance(value, list):
        items = [_as_text(item) for item in value]
    elif isinstance(value, str):
        items = [part.strip() for part in re.split(r"[\n；;]+", value)]
    else:
        items = []
    result = [item for item in items if item]
    return result[:limit]


WEEKDAYS: list[str] = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]


def _clip(text: str, limit: int) -> str:
    value = (text or "").strip()
    if len(value) <= limit:
        return value
    return value[: limit - 1].rstrip() + "…"


def _normalize_weekly_plan(raw_weekly: Any) -> list[dict[str, str]]:
    by_day: dict[str, dict[str, str]] = {}
    if isinstance(raw_weekly, list):
        for item in raw_weekly:
            if not isinstance(item, dict):
                continue
            day = _as_text(item.get("day"))
            if not day:
                continue
            canonical = next((name for name in WEEKDAYS if name in day), day)
            if canonical == day:
                normalized_day = day.replace("星期", "周").replace("礼拜", "周").replace("周天", "周日")
                canonical = next((name for name in WEEKDAYS if name in normalized_day), day)
            if canonical in by_day and canonical in WEEKDAYS:
                continue
            by_day[canonical] = {
                "day": canonical if canonical in WEEKDAYS else _clip(day, 12),
                "focus": _clip(_as_text(item.get("focus"), "日常学习"), 20),
                "tasks": _clip(_as_text(item.get("tasks", item.get("task"))), 160),
            }

    weekly_plan: list[dict[str, str]] = []
    for day in WEEKDAYS:
        if day in by_day:
            weekly_plan.append(by_day[day])
        else:
            weekly_plan.append(
                {
                    "day": day,
                    "focus": "巩固与复盘",
                    "tasks": "回顾本周学过的内容，补齐未完成的练习，整理笔记并留出休息时间。",
                }
            )
    return weekly_plan


def _normalize_plan(data: dict[str, Any]) -> dict[str, Any]:
    raw_stages: list[dict[str, Any]] = []
    stages_value = data.get("stages")
    if isinstance(stages_value, list):
        for stage in stages_value:
            if not isinstance(stage, dict):
                continue
            name = _as_text(stage.get("name"))
            if not name:
                continue
            topics = [_clip(topic, 40) for topic in _as_text_list(stage.get("topics"), limit=6)]
            raw_stages.append(
                {
                    "name": name,
                    "duration": _clip(_as_text(stage.get("duration"), "按计划推进"), 24),
                    "goal": _clip(_as_text(stage.get("goal")), 160),
                    "topics": [topic for topic in topics if topic],
                    "practice": _clip(_as_text(stage.get("practice")), 240),
                }
            )

    stages: list[dict[str, Any]] = []
    used: set[int] = set()
    for course in CURRICULUM:
        course_name = course["name"]
        matched_index = -1
        for index, stage in enumerate(raw_stages):
            if index in used:
                continue
            stage_name = stage["name"]
            if stage_name == course_name or course_name in stage_name or stage_name in course_name:
                matched_index = index
                break
        if matched_index >= 0:
            used.add(matched_index)
            matched = dict(raw_stages[matched_index])
            matched["name"] = course_name
            stages.append(matched)
        elif raw_stages:
            stages.append(
                {
                    "name": course_name,
                    "duration": "按计划推进",
                    "goal": f"完成「{course_name}」阶段的核心学习目标。",
                    "topics": [course["focus"]],
                    "practice": f"完成「{course_name}」阶段的实战产出并整理到作品集。",
                }
            )

    weekly_plan = _normalize_weekly_plan(data.get("weeklyPlan", data.get("weekly_plan")))

    tips = [_clip(tip, 160) for tip in _as_text_list(data.get("tips"), limit=6)]
    tips = [tip for tip in tips if tip]
    tags = [_clip(tag, 16) for tag in _as_text_list(data.get("tags"), limit=6)]
    deduped_tags: list[str] = []
    for tag in tags:
        if tag and tag not in deduped_tags:
            deduped_tags.append(tag)
    return {
        "title": _clip(_as_text(data.get("title"), "你的专属学习计划"), 40),
        "summary": _clip(_as_text(data.get("summary")), 320),
        "tags": deduped_tags[:5],
        "stages": stages,
        "weeklyPlan": weekly_plan,
        "tips": tips[:5],
        "rawText": "",
    }


def parse_plan_content(content: str) -> dict[str, Any]:
    """把模型返回的文本解析为前端需要的结构化计划；失败时降级为原文展示。"""
    candidate = _strip_code_fence(content)
    try:
        parsed = json.loads(candidate)
    except (ValueError, TypeError):
        parsed = None

    if isinstance(parsed, dict):
        plan = _normalize_plan(parsed)
        if plan["stages"]:
            return plan

    text = content.strip()
    return {
        "title": "你的专属学习计划",
        "summary": "大模型返回的内容未按结构化格式输出，以下为完整原文，供你参考。",
        "tags": [],
        "stages": [],
        "weeklyPlan": [],
        "tips": [],
        "rawText": text,
    }


_MOCK_PLAN_TEMPLATE = {
    "title": "稳扎稳打 · AI 全栈进阶计划",
    "summary": "结合你的学历背景与知识基础，前两个阶段以补齐工程基础为主，中段集中攻克 RAG 与微服务智能体，最后通过评估调优和面试冲刺形成闭环。",
    "tags": ["基础定位", "节奏适配", "项目驱动", "就业导向"],
    "stages": [
        {
            "name": "vibecoding项目开发",
            "duration": "第 1 周",
            "goal": "体验用 AI 协作完成一个小项目，建立信心和学习节奏。",
            "topics": ["需求拆解与提示词表达", "AI 辅助编码流程", "版本管理与代码阅读", "小项目部署上线"],
            "practice": "独立完成一个可访问的个人工具页或待办应用，并写好 README。",
        },
        {
            "name": "AI应用全栈开发基础",
            "duration": "第 2-3 周",
            "goal": "补齐前端、后端、数据库与接口调用的全栈基础。",
            "topics": ["HTML/CSS/JavaScript 核心", "Python 后端与 RESTful API", "MySQL 基础与表设计", "大模型 API 调用"],
            "practice": "完成一个带数据库的前后端分离小应用，并接入一个大模型接口。",
        },
        {
            "name": "RAG智能体开发",
            "duration": "第 4-5 周",
            "goal": "掌握知识库、检索增强生成与智能体工作流。",
            "topics": ["文档切分与向量化", "向量数据库检索", "Prompt 模板与多轮对话", "工具调用与智能体编排"],
            "practice": "搭建一个可基于个人资料问答的 RAG 知识库助手。",
        },
        {
            "name": "企业工程化能力（Java）",
            "duration": "第 6-7 周",
            "goal": "具备 Java 企业级开发与团队协作的工程化能力。",
            "topics": ["Java 核心语法与面向对象", "Spring Boot 基础", "Maven/Git/日志规范", "接口设计与异常处理"],
            "practice": "用 Spring Boot 重构一个课程项目，补齐统一异常、日志和接口文档。",
        },
        {
            "name": "AI工程化-微服务智能体实战",
            "duration": "第 8-9 周",
            "goal": "在微服务架构下完成智能体的开发、部署与联调。",
            "topics": ["微服务拆分与通信", "服务注册与配置", "智能体服务容器化", "链路日志与监控"],
            "practice": "把 RAG 助手拆分为多个微服务并完成 Docker 部署与联调。",
        },
        {
            "name": "传统项目的智能化升级",
            "duration": "第 10-11 周",
            "goal": "学会为既有系统设计低侵入的 AI 升级方案。",
            "topics": ["存量系统调研与切入点", "AI 能力封装与网关接入", "灰度发布与回滚", "数据安全与权限"],
            "practice": "选择一个传统管理系统，输出智能化升级方案并实现核心 AI 模块。",
        },
        {
            "name": "AI应用评估与模型调优",
            "duration": "第 12 周",
            "goal": "建立评估意识，能持续优化 AI 应用效果。",
            "topics": ["评测集构建与指标设计", "Prompt 迭代方法", "检索与生成质量分析", "成本与延迟优化"],
            "practice": "为你的智能体建立 20 条评测用例，完成一轮调优并记录前后对比。",
        },
        {
            "name": "面试指导与就业加强",
            "duration": "第 13-14 周",
            "goal": "沉淀项目亮点，完成简历与面试冲刺。",
            "topics": ["简历项目包装", "项目复盘与架构表达", "高频面试题演练", "投递策略与复盘"],
            "practice": "完成一页简历、3 分钟项目介绍和 10 道高频题模拟面试。",
        },
    ],
    "weeklyPlan": [
        {"day": "周一", "focus": "新知识输入", "tasks": "精力较好时学习新概念并完成示例跟练，晚上整理 3 条笔记。"},
        {"day": "周二", "focus": "核心难点攻坚", "tasks": "安排在最清醒的时段攻克本周最难的知识点，遇到问题先查文档再提问。"},
        {"day": "周三", "focus": "编码练习", "tasks": "把周二的知识点写成可运行代码，完成一个小练习并提交 Git。"},
        {"day": "周四", "focus": "项目推进", "tasks": "推进阶段项目的一个完整功能，记录踩坑与解决方案。"},
        {"day": "周五", "focus": "知识串联", "tasks": "画一张本周知识思维导图，回看错题和笔记，补齐薄弱环节。"},
        {"day": "周六", "focus": "综合实战", "tasks": "用大块时间完成阶段产出，按验收标准自查并做一次演示。"},
        {"day": "周日", "focus": "复盘与轻学习", "tasks": "整理项目 README 和作品集素材，轻度预习下周内容，保证休息。"},
    ],
    "tips": [
        "把最难的任务放在你一天中精力最好的时段，犯困时段只安排看视频、整理笔记等轻量学习。",
        "每天固定 30 分钟回顾前一天的内容，比熬夜突击更能巩固记忆。",
        "每个阶段都要留下可展示的产出（代码仓库、README 或演示视频），为简历积累素材。",
        "遇到卡点先限时 20 分钟自查，再带着报错和已尝试的方法向 AI 或同学提问。",
    ],
}


async def generate_study_plan(student: dict) -> PlanResult:
    settings = LLMSettings.from_settings(load_settings())

    if settings.mock:
        mock = dict(_MOCK_PLAN_TEMPLATE)
        mock["title"] = f"{student['name']}的专属学习计划"
        mock["summary"] = (
            f"（本地演示模式）结合你「{student['education']}」的学历背景，"
            f"以及「{student['habits']}」的作息特点：{_MOCK_PLAN_TEMPLATE['summary']}"
        )
        return PlanResult(plan=parse_plan_content(json.dumps(mock, ensure_ascii=False)), raw_text="")

    if not settings.api_key:
        raise LLMError(
            "后端尚未配置大模型 API Key：请在 backend/.env 中设置 LLM_API_KEY 后重启服务"
            "（本地联调可临时设置 MOCK_LLM=1 使用演示计划）。",
            ErrorCode.LLM_NOT_CONFIGURED,
        )

    content = await _chat_completion(settings, build_messages(student))
    return PlanResult(plan=parse_plan_content(content), raw_text=content)
