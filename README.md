# AI 学习规划师

一个「填写学习档案 → 大模型生成个性化学习计划」的鸿蒙应用：根据学历背景、知识基础与作息习惯，生成 8 个课程阶段 + 每周节奏的可执行学习路线。

- **前端**：HarmonyOS 应用（ArkTS / ArkUI，API 26 / HarmonyOS 7.0.0）
- **后端**：Python FastAPI，负责参数校验、固定课程拼接与调用兼容 OpenAI 协议的大模型

![演示](screenshot/demo.gif)

![首页与学习计划](screenshot/main.png)

| 启动封面 | 填写档案 | 学习路线 | 起步建议 | 服务器设置 |
| --- | --- | --- | --- | --- |
| ![封面](screenshot/cover.png) | ![填写档案](screenshot/form.png) | ![学习路线](screenshot/plan-route.png) | ![起步建议](screenshot/reject.png) | ![服务器设置](screenshot/settings.png) |

## 功能

### 鸿蒙应用

- 学习档案表单：姓名、性别、年龄、学历、知识基础、学习习惯，支持标签快速填入与字数统计；
- 提交前必须勾选《隐私说明》，未满 14 周岁提示监护人阅读；
- 学习计划页：总览、档案摘要、8 个阶段路线、每周节奏（自动高亮今天）、学习建议、复制为 Markdown、重新生成；
- 学历选择「其他」时进入「起步建议」页，不调用大模型；
- 服务器面板：修改后端地址、测试连接、一键清除本机草稿与最近计划；
- 本地持久化：表单草稿、隐私同意状态、最近一次学习计划、服务器地址；
- 启动封面与分层应用图标，品牌视觉统一；
- 加载遮罩、统一错误横幅、空态页；重新生成失败不丢失已有计划。

### 后端

- `POST /api/plan`：参数校验 → 学历「其他」分支 → 固定课程 + 学生信息拼接 → 大模型 → 结构化计划；
- 固定 8 个课程阶段，模型改名、漏阶段时按 `CURRICULUM` 顺序校准；
- 每周节奏规整为周一至周日 7 天，超长字段自动截断，非 JSON 输出降级为原文；
- 集中配置校验、内存限流、统一错误码、JSON 结构化日志与 `X-Request-ID`；
- 真实姓名不发送给大模型，日志不记录姓名与自由文本，数据不落库。

## 技术栈与架构

| 层 | 技术 |
| --- | --- |
| UI / 状态 | ArkTS / ArkUI，状态管理统一 V1（`@State` / `@Prop` / `@Watch` / `@StorageLink`） |
| 路由 | `Navigation` + 系统路由表 `router_map.json`，目标页根节点为 `NavDestination` |
| 持久化 | `@ohos.data.preferences`（草稿 / 隐私同意 / 最近计划 / 服务器地址） |
| 网络 | `@kit.NetworkKit` HTTP，`JsonMapper` 作为唯一反序列化边界 |
| 后端 | Python 3.12 / FastAPI / Pydantic，OpenAI 兼容协议调用大模型 |
| 测试 / CI | pytest（54 用例）+ GitHub Actions；前端使用 `devecocli check arkts` + 构建门禁脚本 |

```mermaid
flowchart LR
  subgraph APP[鸿蒙 App]
    P[pages<br/>Form / Plan / Reject] --> C[components<br/>表单 / 结果 / 弹窗]
    P --> R[repository<br/>Plan / Form / Settings]
    R --> S[service<br/>ApiService / HttpClient / JsonMapper / LocalStore]
    R --> M[model<br/>DTO / 本地模型 / 路由参数]
  end
  S -- HTTP JSON --> B[FastAPI 后端]
  B -- OpenAI 兼容协议 --> L[大模型服务]
  B --> DB[(固定课程 CURRICULUM)]
```

### 目录结构

```
arkdemo/
├── entry/src/main/ets/
│   ├── pages/            # Index / FormPage / PlanPage / RejectPage
│   ├── components/       # 表单、结果、错误/加载/空态、启动封面、弹窗
│   ├── repository/       # Plan / Form / Settings Repository
│   ├── service/          # ApiService / HttpClient / JsonMapper / LocalStore / ServerConfig
│   ├── model/            # Models / LocalModels / PlanOutcome / RouteParams
│   └── common/           # Theme / 规则 / 错误码 / 工具
├── AppScope/resources/   # 分层应用图标（前景 + 背景）
├── backend/
│   ├── learning_plan/    # 分层主代码（routers / services / domain / security）
│   ├── tests/            # pytest（54 用例）
│   └── requirements.txt
├── screenshot/           # 演示 GIF 与精选截图
├── docs/                 # 架构说明、踩坑记录、错误码
└── scripts/              # 前端检查脚本
```

## 运行方式

### 环境

- DevEco Studio（API 26 / HarmonyOS 7.0.0），模拟器或 HarmonyOS 真机；
- Python 3.12（后端）。

### 1. 启动后端

```bash
cd backend

python -m venv .venv
.venv\Scripts\python -m pip install -r requirements-dev.txt

copy .env.example .env
```

编辑 `backend/.env`（无 Key 时可设 `MOCK_LLM=1` 使用内置演示计划）：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `LLM_API_KEY` | 空 | 大模型 API Key |
| `LLM_BASE_URL` | `https://api.deepseek.com/v1` | 兼容 OpenAI 协议的服务地址 |
| `LLM_MODEL` | `deepseek-chat` | 模型名 |
| `MOCK_LLM` | `0` | 设为 `1` 时不调用大模型，返回演示计划 |
| `API_RATE_LIMIT_PER_MIN` | `30` | 每分钟生成次数，`0` 关闭限流 |

```bash
.venv\Scripts\python -m uvicorn app:app --host 0.0.0.0 --port 8000
```

- 健康检查：<http://localhost:8000/api/health>
- 接口文档：<http://localhost:8000/docs>

### 2. 运行鸿蒙应用

1. 用 DevEco Studio 打开项目根目录，等待 Sync 完成；
2. 启动模拟器或连接真机，运行 `entry` 模块；
3. 后端地址：模拟器默认 `http://10.0.2.2:8000`；真机在首页右上角「服务器」填写 `http://<电脑局域网IP>:8000`。

命令行构建（可选）：

```powershell
devecocli check arkts entry\src\main\ets\pages\Index.ets
devecocli build
```

或使用门禁脚本（静态检查全部 `.ets` 后构建）：

```powershell
.\scripts\check-frontend.ps1
```

后端测试：

```bash
cd backend
.venv\Scripts\python -m pytest -q
```

## 我做了什么 / 难点

### 主要模块

- 鸿蒙端全链路：档案表单、计划结果页、起步建议页、服务器设置面板、本地持久化与错误处理；
- 组件化 UI：表单卡片、阶段卡片、周计划卡片、空态/错误/加载、隐私弹窗等；
- 分层架构：页面只调用 Repository，Repository 编排 ApiService 与 LocalStore，`JsonMapper` 收敛所有反序列化；
- 品牌视觉：启动封面、分层应用图标、统一主题（靛紫主色 + 白色大圆角卡片）；
- FastAPI 后端：路由/服务/领域/安全分层、8 阶段强约束、限流与统一错误信封。

### 最大的问题与解决思路

1. **大模型输出不可控**：提示词要求 JSON，但模型可能改名、漏阶段或输出代码块包裹的文本。做法是多层兜底：剥离 ` ```json ` 代码块再解析 → 按 `CURRICULUM` 顺序校准 8 个阶段 → 周节奏强制 7 天排序去重补缺 → 解析失败降级展示原文，保证页面不白屏。
2. **启动体验白屏闪烁**：系统启动窗与 ArkUI 封面衔接。将 `startWindowBackground` 改为品牌色，封面组件沿用同一渐变色，封面停留后淡出；封面阶段同步导航栏配色，结束后恢复页面底色，冷启动视觉连续。
3. **ArkTS 严格模式限制**：禁止 `any` / 类型断言 / 结构类型，JSON 数据无法直接赋值。采用「命名模型 + 逐字段校验 + `typeof` 判空」的规范化流程，坏数据返回 `null` 不阻塞页面。
4. **隐私与可观测性平衡**：真实姓名不进入提示词，日志与健康检查不输出密钥、姓名与自由文本；错误码 + `X-Request-ID` 保证问题可追溯。

更多细节见 [docs/architecture.md](docs/architecture.md) 与 [docs/pitfalls.md](docs/pitfalls.md)。

## 接口

- `POST /api/plan`：生成学习计划 / 起步建议；统一响应信封 `{ success, resultType, message, code, plan, starterSteps }`；
- `GET /api/health`：健康检查（返回模型配置状态，不含密钥）；
- `GET /api/curriculum`：固定 8 阶段课程安排。

错误码与请求追踪见 [docs/error-codes.md](docs/error-codes.md)。

## CI

`.github/workflows/backend-tests.yml` 在 Python 3.11 / 3.12 上运行 pytest；前端构建依赖 DevEco SDK，使用本地 `scripts/check-frontend.ps1` 作为提交门禁。

## 后续计划

- 真机签名发布与 AppGallery 上架准备；
- 计划导出 PDF / 日历提醒；
- 历史计划版本对比与阶段打卡；
- 后端流式输出（SSE），缩短首字等待；
- 深色模式与多语言支持。

## License

[MIT](LICENSE)
