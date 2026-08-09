# AI鸿蒙创意工坊多端适配方案

## 目标

把 `AI鸿蒙创意工坊` 从单一 HarmonyOS Demo 扩展成一套多端 AI Agent 产品：

`统一后端 Agent API + 多端客户端适配 + 统一作品数据`

当前已可演示端：

- HarmonyOS NEXT / ArkTS 真机 App
- Web / PWA 实操端

后续可扩展端：

- Android Native：Kotlin + Jetpack Compose
- React Native：TypeScript 跨 Android / iOS
- Flutter：Dart 跨 Android / iOS / Desktop
- 小程序：微信小程序 / 鸿蒙元服务轻量入口
- PC / 2in1：Web 桌面端或 Electron 桌面壳

## 总体架构

```text
HarmonyOS ArkTS
Android Kotlin
React Native
Flutter
Web / PWA
小程序 / PC
      ↓
统一 API SDK
      ↓
FastAPI Gateway
      ↓
LangGraph Agent Orchestrator
      ↓
DeepSeek 文本模型 + 火山引擎图片/视频模型
      ↓
SQLite/PostgreSQL + 文件存储 + 作品库
```

## 多端职责划分

| 端 | 技术 | 当前状态 | 适合场景 |
|---|---|---|---|
| HarmonyOS NEXT | ArkTS + ArkUI | 已实现 | 比赛真机演示、鸿蒙原生体验 |
| Web / PWA | HTML/CSS/JS | 已实现 | 电脑实操、课堂展示、快速分享 |
| Android Native | Kotlin + Compose | 规划 | Android 手机原生发布 |
| React Native | TypeScript | 规划 | 快速同时覆盖 Android / iOS |
| Flutter | Dart | 规划 | 统一 UI、移动端和桌面端 |
| 小程序 | Mini Program | 规划 | 轻量获客和分享入口 |
| PC / 2in1 | Web / Electron | 规划 | 文件处理、批量生成、企业办公 |

## 统一 API 能力

多端不重复实现 AI 逻辑，只调用同一组接口。

| 功能 | API |
|---|---|
| 服务状态 | `GET /api/health` |
| AI 对话 | `POST /api/chat` |
| 智能体规划 | `POST /api/agent/plan` |
| 智能体执行 | `POST /api/agent/run` |
| 文案/图片/PPT/视频生成 | `POST /api/create` |
| 视频状态查询 | `GET /api/video/status` |
| 作品库列表 | `GET /api/works` |
| 保存作品 | `POST /api/works` |
| 删除作品 | `DELETE /api/works/{id}` |
| 知识库上传 | `POST /api/knowledge/upload` |
| 知识库列表 | `GET /api/knowledge` |

## 共享数据模型

所有客户端统一使用这几个核心模型：

- `CreativeResult`
  - `title`
  - `slogan`
  - `body`
  - `posterDescription`
  - `videoScript`
  - `slides`
  - `posterUrl`
  - `pptUrl`
  - `videoUrl`
- `AgentPlan`
  - `goal`
  - `audience`
  - `strategy`
  - `outputs`
  - `steps`
  - `knowledgeSources`
- `WorkItem`
  - `id`
  - `type`
  - `title`
  - `prompt`
  - `content`
  - `contentUrl`

## 各端落地策略

### 1. HarmonyOS NEXT

当前主端。继续保持：

- ArkTS / ArkUI 原生页面
- 底部导航
- 单列手机布局
- 折叠屏和平板可升级双栏布局
- Preferences 保存本地作品
- 通过电脑代理或正式服务器访问后端 API

### 2. Android Native

建议目录：

```text
android-client/
  app/
  data/
    api/
    model/
    repository/
  feature/
    agent/
    copy/
    image/
    ppt/
    video/
    works/
  ui/
    theme/
    components/
```

技术建议：

- Kotlin
- Jetpack Compose
- Retrofit / Ktor Client
- Room 本地缓存
- Coil 图片加载
- ExoPlayer 视频播放

### 3. React Native

建议目录：

```text
rn-client/
  src/
    api/
    models/
    stores/
    screens/
    components/
    navigation/
    theme/
```

技术建议：

- TypeScript
- React Navigation
- Zustand / Redux Toolkit
- React Query
- expo-av 或 react-native-video
- react-native-fs 用于下载 PPT/视频

适合快速做 Android / iOS 双端，但原生文件选择、下载和分享需要平台适配。

### 4. Flutter

建议目录：

```text
flutter_client/
  lib/
    api/
    models/
    repositories/
    pages/
    widgets/
    theme/
```

技术建议：

- Dio 网络请求
- Riverpod / Bloc 状态管理
- Hive / Drift 本地缓存
- video_player 播放视频
- file_picker / share_plus 文件处理

适合做统一视觉体验，移动端和桌面端一致性更强。

### 5. Web / PWA

当前已实现。后续增强：

- Service Worker 离线缓存
- PWA 安装到桌面
- 响应式大屏布局
- 企业版文件拖拽上传
- 浏览器端作品下载和分享

## UI 多端布局规则

### 手机端

- 单列滚动
- 一个页面一个核心任务
- 底部导航
- 主按钮固定在可触达区域

### 平板 / 折叠屏

- 左侧输入，右侧预览
- Agent 计划和结果并排
- 作品库可使用两列或三列卡片

### PC / Web

- 左侧导航
- 中间工作区
- 右侧结果/历史/知识库面板
- 支持批量文件处理

## 开发优先级

### V1 已完成

- HarmonyOS App
- Web 实操端
- 后端 Agent API
- 文案、图片、PPT、视频主流程
- 12 类 Agent 工具规划

### V2 建议下一步

1. 把 API 类型定义抽成 `shared-api-contract`
2. 先做 Android Native 或 RN 二选一
3. 完成登录和云端作品同步
4. 接入对象存储，统一图片/PPT/视频 URL
5. 再做 Flutter 或小程序

## 答辩可用一句话

本项目不是只做一个鸿蒙页面，而是采用“统一 AI Agent 后端 + 多端客户端适配”的架构：当前已经跑通 HarmonyOS 和 Web，后续 Android、React Native、Flutter、小程序和 PC 端都可以复用同一套 Agent API 与作品数据。
