# 错误码规范

所有 `/api/*` 业务响应使用统一信封：

```json
{
  "success": false,
  "resultType": "error",
  "message": "可直接展示给用户的中文提示",
  "plan": null,
  "code": "INVALID_PARAM"
}
```

`code` 为稳定错误码；`message` 用于直接展示，前端不应依赖文案做逻辑判断。

## 后端错误码

| code | HTTP | 触发场景 | 处理建议 |
| --- | --- | --- | --- |
| `OK` | 200 | 成功；`resultType` 为 `plan` 或 `rejected` | 正常渲染 |
| `INVALID_PARAM` | 400 | 字段缺失、类型错误、年龄越界、学历不在选项内、姓名/知识基础/习惯为空或超长 | 按 `message` 提示用户修改 |
| `RATE_LIMITED` | 429 | 同一来源超过 `API_RATE_LIMIT_PER_MIN` | 提示稍后重试 |
| `LLM_NOT_CONFIGURED` | 502 | 后端未配置 `LLM_API_KEY` 且未开启 `MOCK_LLM` | 管理员配置 Key 或开启演示模式 |
| `LLM_UPSTREAM` | 502 | 大模型 401/403/404/429/5xx、网络不可达、返回格式异常或空内容 | 查看后端 JSON 日志中的 `error_code` |
| `LLM_TIMEOUT` | 502 | 大模型请求超时（`LLM_TIMEOUT`） | 稍后重试或调大超时 |
| `INTERNAL` | 500 | 未预期异常 | 查看 `request_id` 对应日志 |
| `NOT_FOUND` | 404 | 路由不存在 | 检查接口路径 |
| `HTTP_ERROR` | 其他 4xx/5xx | 其他 HTTP 异常（如 405） | 按 `message` 排查 |

## 前端本地错误码

前端 `common/ErrorCode.ets` 用于网络/协议/存储层错误，不直接对应后端 HTTP 状态：

| code | 枚举值 | 场景 |
| --- | --- | --- |
| `UNKNOWN` | 0 | 未归类异常 |
| `INVALID_SERVER_URL` | 1001 | 服务器地址不是 `http://` / `https://` |
| `INVALID_INPUT` | 1002 | 本地表单校验失败 |
| `NETWORK_UNREACHABLE` | 2001 | 无法连接后端、超时或传输异常 |
| `HTTP_ERROR` | 2002 | 后端返回非 2xx 且无可用信封 |
| `INVALID_RESPONSE` | 2003 | 响应不是本应用的 JSON 结构 |
| `SERVER_BUSINESS` | 3001 | 后端 `success=false` 的业务失败 |
| `STORAGE_ERROR` | 4001 | 本地 Preferences 读写失败 |

## 请求追踪

所有响应带 `X-Request-ID`。后端 JSON 日志中的 `request_id` 与响应头一致，可用于关联一次请求的 `plan_start`、`plan_generated`、`request completed` 等事件。
