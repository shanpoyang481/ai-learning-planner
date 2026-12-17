# 踩坑记录

开发过程中遇到并解决的问题，按主题整理。

## ArkTS 严格模式

- **禁止 `any` / 类型断言 / 结构类型**：接口 JSON 不能直接赋值给类字段。做法是定义命名 Raw 模型，`JSON.parse` 后逐字段 `typeof` 校验并拷贝，坏数据返回 `null`。
- **对象字面量必须有类型上下文**：统一用具名 `class` / `interface` 承载 DTO，避免 `arkts-no-untyped-obj-literals`。
- **成员名不能与通用属性重名**：`width` / `height` / `value` 等会触发 `10505001`，使用业务前缀（如 `coverOpacity`）。
- **状态管理不混用**：V1 组件内只用 `@State` / `@Prop` / `@Watch` / `@StorageLink`，V2 装饰器仅在 `@ComponentV2` 中使用。

## 启动体验

- 系统启动窗默认白底 + 模板图标，与深色封面衔接时会闪白。将 `startWindowBackground` 改为品牌色 `#4B45D6` 后消失。
- 封面淡出动画不能在 `aboutToAppear` 中直接调用 `animateTo`，用 `setTimeout` 延后并通过 `this.getUIContext().animateTo` 执行。
- 手势导航模式下系统手势区底色不受 `navigationBarColor` 控制，属于系统行为；三键导航模式下可正常设置。

## 路由与状态

- 路由表（`router_map.json`）与手写 `.navDestination()` 互斥，二选一，否则容易出现白屏。
- `NavPathStack` 不通过 `AppStorage` 共享，避免首帧渲染期间改状态。
- Preferences 读取一律异步 `await`，`getPreferences` 返回 Promise，不能直接取属性。

## 大模型输出

- 先剥离 ` ```json ` 代码块再解析；解析失败降级为原文展示，避免白屏。
- 阶段顺序、数量与周节奏在后端强约束，模型改名或漏阶段不影响展示。
- `response_format` JSON 模式在部分兼容服务会 400，需要回退重试。

## 签名与安装

- 命令行安装需要签名配置：`devecocli signature generate` 写入 `build-profile.json5`（含本机证书路径与密码字段，不应提交到仓库）。
- 模拟器首次部署若 `devecocli run` 长时间无输出，可重启模拟器与 hdc 服务后重试。

## 图标资源

- 分层图标 = 1024×1024 透明前景 PNG + 1024 背景 PNG，JSON 资源 `layered-image` 引用；
- 启动页图标 `startWindowIcon` 使用合成后的单层 PNG，与 `startWindowBackground` 搭配展示。
