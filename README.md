# AI 学习规划师 · 鸿蒙应用 + Python 大模型后端

一个「填写学习档案 → 大模型生成个性化学习计划」的完整项目：

- **前端**：HarmonyOS 应用，ArkTS / ArkUI（API 26，HarmonyOS 7.0.0）
- **后端**：Python FastAPI，负责校验、固定课程拼接、调用兼容 OpenAI 协议的大模型

| 填写档案 | 生成中 | 学习计划 | 起步建议 |
| --- | --- | --- | --- |
| ![填写档案](docs/screenshots/02-form-filled.jpeg) | ![生成中](docs/screenshots/04-loading.jpeg) | ![学习计划](docs/screenshots/05-plan.jpeg) | ![起步建议](docs/screenshots/07-reject.jpeg) |

更多截图见 [docs/screenshots](docs/screenshots)。

---

## 一、功能

### 前端
- 学习档案表单：姓名、性别、年龄、学历、知识基础、学习习惯，支持标签快速填入与字数统计。
- 提交前必须勾选《隐私说明》；未满 14 周岁显示监护人提示。
- 学习计划页：总览、档案摘要、8 个阶段路线、每周节奏（自动高亮今天）、学习建议、复制为 Markdown、重新生成。
- 学历选择「其他」时展示「起步建议」页，不调用大模型。
- 服务器面板：修改后端地址、测试连接、清除本机草稿与最近计划。
- 本地持久化：表单草稿、隐私同意状态、最近一次学习计划、服务器地址。
- 加载中遮罩、统一错误横幅、空态页；重新生成失败不丢失已有计划。

### 后端
- `POST /api/plan`：参数校验 → 学历「其他」分支 → 固定课程 + 学生信息拼接 → 大模型 → 结构化计划。
- 固定 8 个课程阶段，模型改名或漏阶段时按 `CURRICULUM` 顺序校准。
- 每周节奏规整为周一至周日 7 天，超长字段自动截断；非 JSON 输出降级为原文。
- 集中配置校验、内存限流、统一错误码、JSON 结构化日志与 `X-Request-ID`。
- 真实姓名不发送给大模型；日志不记录姓名与自由文本；不落库。

---

## 二、架构

### 前端分层（`entry/src/main/ets`）

| 层 | 目录 | 职责 |
| --- | --- | --- |
| 页面 | `pages/` | `Index` 仅承载 Navigation；`FormPage`、`PlanPage`、`RejectPage` 各自管理页面状态 |
| 组件 | `components/` | 表单、结果、错误/加载/空态、隐私弹窗、服务器面板等可复用 UI |
| 仓库 | `repository/` | `PlanRepository`、`FormRepository`、`SettingsRepository` 编排用例 |
| 服务 | `service/` | `ApiService` 只做 HTTP 端点；`HttpClient` 负责传输；`JsonMapper` 唯一 JSON 反序列化边界；`LocalStore` / `ServerConfig` 只做 Preferences |
| 模型 | `model/` | 接口 DTO、本地存储模型、路由参数、计划结果 |
| 公共 | `common/` | 主题、表单规则、格式化、错误码、URL 工具、Toast、事件 |

- 状态管理统一 **V1**：`@State` / `@Prop` / `@Watch` / `@StorageLink`，未混用 V2。
- 路由使用系统路由表 `router_map.json`，目标页根节点为 `NavDestination`。
- Preferences 键名与 JSON 结构保持兼容：`learning_plan_local`（`draft` / `last_plan` / `privacy_consent_v1`）、`learning_plan_settings`（`server_url`）。

### 后端分层（`backend/learning_plan`）

| 层 | 目录 | 职责 |
| --- | --- | --- |
| 入口 | `main.py` | `create_app()`、CORS、请求上下文、异常注册、路由挂载 |
| 配置 | `config.py` | 环境变量集中读取与启动校验 |
| 路由 | `routers/` | `meta`（`/`、`/api/health`、`/api/curriculum`）、`plan` |
| 服务 | `services/` | `plan_service` 业务编排、`llm` 大模型调用与解析、`prompt_builder` 提示词 |
| 领域 | `domain/curriculum.py` | 固定课程、学历选项、起步建议文案 |
| 安全 | `security/rate_limit.py` | 有界、可配置窗口的内存限流 |
| 模型/错误 | `schemas.py`、`errors.py`、`error_codes.py` | Pydantic 请求模型、统一响应信封、错误码与异常处理 |

`backend/app.py` 仅为 `uvicorn app:app` 的兼容入口；根目录 `curriculum.py`、`llm_service.py`、`prompt_builder.py` 为兼容 re-export。

### 目录结构

```
arkdemo/
├── entry/src/main/ets/
│   ├── pages/            # Index / FormPage / PlanPage / RejectPage
│   ├── components/       # 表单、结果、错误/加载/空态、弹窗
│   ├── repository/       # Plan / Form / Settings Repository
│   ├── service/          # ApiService / HttpClient / JsonMapper / LocalStore / ServerConfig
│   ├── model/            # Models / LocalModels / PlanOutcome / RouteParams
│   └── common/           # Theme / 规则 / 错误码 / 工具
├── entry/src/main/resources/base/profile/router_map.json
├── backend/
│   ├── app.py            # 兼容入口
│   ├── learning_plan/    # 分层主代码
│   ├── tests/            # pytest（54 用例）
│   ├── requirements.txt  # 运行时依赖
│   ├── requirements-dev.txt
│   └── .env.example
├── docs/
│   ├── error-codes.md
│   └── screenshots/
├── scripts/check-frontend.ps1
├── .github/workflows/backend-tests.yml
└── README.md
```

---

## 三、快速开始

### 1. 启动后端

```bash
cd backend

python -m venv .venv
.venv\Scripts\python -m pip install -r requirements-dev.txt

copy .env.example .env
```

编辑 `backend/.env`：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `API_RATE_LIMIT_PER_MIN` | `30` | 同一来源每分钟生成次数；`0` 关闭限流 |
| `LLM_API_KEY` | 空 | 大模型 API Key |
| `LLM_BASE_URL` | `https://api.deepseek.com/v1` | 需以 `http://` / `https://` 开头 |
| `LLM_MODEL` | `deepseek-chat` | 模型名 |
| `LLM_TIMEOUT` | `90` | 秒，必须大于 0 |
| `LLM_TEMPERATURE` | `0.7` | 0–2 |
| `LLM_JSON_MODE` | `true` | 是否携带 `response_format` |
| `MOCK_LLM` | `0` | 设为 `1` 时返回内置演示计划，不调用大模型 |

启动：

```bash
.venv\Scripts\python -m uvicorn app:app --host 0.0.0.0 --port 8000
```

- 健康检查：<http://localhost:8000/api/health>
- 接口文档：<http://localhost:8000/docs>

**无 API Key 演示模式**：

```powershell
$env:MOCK_LLM="1"
.venv\Scripts\python -m uvicorn app:app --host 0.0.0.0 --port 8000
```

常见兼容服务：

| 服务商 | `LLM_BASE_URL` | `LLM_MODEL` 示例 |
| --- | --- | --- |
| DeepSeek | `https://api.deepseek.com/v1` | `deepseek-chat` |
| 通义千问 | `https://dashscope.aliyuncs.com/compatible-mode/v1` | `qwen-plus` |
| 智谱 GLM | `https://open.bigmodel.cn/api/paas/v4` | `glm-4-plus` |
| Moonshot | `https://api.moonshot.cn/v1` | `moonshot-v1-8k` |
| 本地 Ollama | `http://localhost:11434/v1` | `qwen2.5:7b` |

配置非法时服务会在启动阶段直接失败，并输出具体变量名与当前值。

### 2. 运行鸿蒙应用

1. 用 DevEco Studio（API 26 / HarmonyOS 7.0.0）打开项目根目录。
2. 等待 Sync 完成，启动模拟器或连接真机。
3. 运行 `entry` 模块。

后端地址：

- **模拟器**：默认 `http://10.0.2.2:8000`，无需修改。
- **真机**：手机与电脑同一 Wi-Fi，在首页右上角「服务器」填写 `http://<电脑局域网IP>:8000`，并确认防火墙放行 8000 端口。

### 3. 命令行构建（可选）

```powershell
devecocli build
```

或使用本地门禁脚本（先静态检查全部 `.ets`，再构建）：

```powershell
.\scripts\check-frontend.ps1
```

---

## 四、后端接口

### `POST /api/plan`

请求：

```json
{
  "name": "小明",
  "gender": "男",
  "age": 21,
  "education": "本科",
  "knowledge": "MySQL，C语言基础语法",
  "habits": "早上昏昏欲睡，中午吃完饭犯困，晚上精神百倍"
}
```

成功：

```json
{
  "success": true,
  "resultType": "plan",
  "message": "学习计划生成成功",
  "code": "OK",
  "plan": {
    "title": "从零到 offer 的 AI 全栈进阶计划",
    "summary": "……",
    "tags": ["基础扎实", "作息适配"],
    "stages": [
      {
        "name": "vibecoding项目开发",
        "duration": "第 1 周",
        "goal": "……",
        "topics": ["……"],
        "practice": "……"
      }
    ],
    "weeklyPlan": [{ "day": "周一", "focus": "新知识输入", "tasks": "……" }],
    "tips": ["……"],
    "rawText": ""
  }
}
```

学历「其他」：

```json
{
  "success": true,
  "resultType": "rejected",
  "message": "学习编程没有学历门槛，……",
  "code": "OK",
  "plan": null,
  "starterSteps": [{ "title": "打好基础", "detail": "……" }]
}
```

失败：

```json
{
  "success": false,
  "resultType": "error",
  "message": "请填写姓名",
  "plan": null,
  "code": "INVALID_PARAM"
}
```

错误码与请求追踪见 [docs/error-codes.md](docs/error-codes.md)。

其他接口：

- `GET /api/health`：健康检查，返回 `llm: { configured, mock, model }`（不含密钥）。
- `GET /api/curriculum`：固定课程安排。

---

## 五、测试与 CI

### 后端

```bash
cd backend
.venv\Scripts\python -m pytest -q
```

当前 **54 个用例**，覆盖：

- 配置默认值、布尔解析、非法限流/超时/温度/URL/模型启动失败；
- 必填项、年龄、学历、长度校验与中文错误码；
- 学历「其他」不进入大模型分支；
- 真实姓名不进入提示词、日志不含姓名；
- 本地假 OpenAI 服务验证请求地址、鉴权、模型名、`response_format` 与解析；
- LLM 401/429/超时/空内容/500 重试/JSON 模式 400 回退/未配置 Key；
- 阶段校准、每周 7 天排序去重补缺、超长截断、非 JSON 原文兜底；
- 统一信封、`NOT_FOUND`/`INTERNAL`/`RATE_LIMITED` 错误码、`X-Request-ID`；
- 限流窗口重置与客户端数有界；
- 健康检查不泄露 API Key、`Cache-Control: no-store` 与安全响应头。

### CI

`.github/workflows/backend-tests.yml` 在 Python 3.11 / 3.12 上安装 `requirements-dev.txt` 并运行 pytest。前端构建依赖 DevEco SDK，未放入 GitHub 托管 Runner，使用本地 `scripts/check-frontend.ps1` 作为提交门禁。

---

## 六、实现要点

- **前后端分层**：页面只调用 Repository；Repository 编排 ApiService / LocalStore；ApiService 只负责 HTTP 端点。
- **单一 JSON 边界**：前端 `JsonMapper` 集中反序列化并逐字段校验；损坏草稿/计划返回 `null`，不阻塞页面。
- **统一错误模型**：前端 `AppError` + `ErrorCode`；后端统一信封 `code`，前端可直接展示 `message`。
- **固定课程强约束**：即使模型改名、漏阶段，后端也会按 `CURRICULUM` 顺序校正为 8 个阶段。
- **不信任模型格式**：先剥离 ```json 代码块再解析；失败则原文展示，避免白屏。
- **配置安全**：`LLM_API_KEY` 只存在 `backend/.env`（已被忽略）；健康检查与日志均不输出密钥。
- **隐私合规**：提交前隐私同意；真实姓名不发送给大模型；日志不记录姓名与自由文本；不落库；本地缓存可一键清除。
- **可观测性**：JSON 日志包含 `request_id`、`event`、状态码、耗时与计划非身份字段；响应头 `X-Request-ID` 可用于关联排查。
