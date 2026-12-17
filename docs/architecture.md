# 架构说明

## 总览

```mermaid
flowchart LR
  subgraph APP[鸿蒙 App]
    P[pages<br/>Index / FormPage / PlanPage / RejectPage] --> C[components<br/>表单 / 结果 / 弹窗 / 封面]
    P --> R[repository<br/>Plan / Form / Settings]
    R --> S[service<br/>ApiService / HttpClient / JsonMapper / LocalStore / ServerConfig]
    R --> M[model<br/>DTO / 本地模型 / 路由参数]
    C --> T[common<br/>Theme / 规则 / 错误码 / 工具]
  end
  S -- HTTP JSON --> B[FastAPI 后端]
  B -- OpenAI 兼容协议 --> L[大模型服务]
  B --> K[(固定课程 CURRICULUM)]
```

## 前端分层（entry/src/main/ets）

| 层 | 职责 |
| --- | --- |
| `pages/` | `Index` 仅承载 `Navigation` 与启动封面；`FormPage`、`PlanPage`、`RejectPage` 各自管理页面状态 |
| `components/` | 可复用 UI：`FormCard`、`PlanResultView`、`WeeklyPlanCard`、`LaunchCover`、`PrivacyDialog` 等 |
| `repository/` | 用例编排：`PlanRepository`（生成/保存计划）、`FormRepository`（草稿/同意状态）、`SettingsRepository`（服务器地址） |
| `service/` | `ApiService` 只做 HTTP 端点；`HttpClient` 负责传输；`JsonMapper` 唯一反序列化边界；`LocalStore`/`ServerConfig` 只做 Preferences |
| `model/` | 接口 DTO、本地存储模型、路由参数、计划结果 |
| `common/` | 主题、表单规则、格式化、错误码、URL 工具、Toast、事件 |

约定：

- 状态管理统一 **V1**（`@State` / `@Prop` / `@Watch` / `@StorageLink`），不混用 V2；
- 路由使用系统路由表 `router_map.json`，目标页根节点为 `NavDestination`；
- Preferences 键：`learning_plan_local`（`draft` / `last_plan` / `privacy_consent_v1`）、`learning_plan_settings`（`server_url`）。

## 后端分层（backend/learning_plan）

| 层 | 职责 |
| --- | --- |
| `main.py` | `create_app()`、CORS、请求上下文、异常注册、路由挂载 |
| `config.py` | 环境变量集中读取与启动校验 |
| `routers/` | `meta`（`/`、`/api/health`、`/api/curriculum`）、`plan` |
| `services/` | `plan_service` 业务编排、`llm` 调用与解析、`prompt_builder` 提示词 |
| `domain/curriculum.py` | 固定课程、学历选项、起步建议文案 |
| `security/rate_limit.py` | 有界、可配置窗口的内存限流 |
| `schemas.py` / `errors.py` / `error_codes.py` | Pydantic 请求模型、统一响应信封、错误码与异常处理 |

## 一次「生成学习计划」的调用链

1. `FormPage` 收集并校验表单，写草稿到 Preferences；
2. `PlanRepository.generatePlan` 调用 `ApiService` → `HttpClient` 发送 `POST /api/plan`；
3. 后端校验参数；学历为「其他」时直接返回起步建议，不调用大模型；
4. 其余情况拼接提示词调用大模型，解析 JSON 并按 `CURRICULUM` 校准 8 个阶段、7 天周节奏；
5. 前端 `JsonMapper` 逐字段校验后进入 `PlanPage`，并保存最近一次计划到本地。
