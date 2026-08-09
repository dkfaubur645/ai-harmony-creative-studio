# Tasks

## AI创意工作台 V1.0

- done：六屏 HarmonyOS NEXT 高保真功能页面
- done：AI 对话、文案、图片、PPT、视频入口与交互
- done：FastAPI API Gateway
- done：LangGraph Creative Agent 工作流
- done：SQLite 开发数据库与作品/聊天表
- done：PostgreSQL、Redis、Docker Compose 配置
- done：动态页数 PPTX 导出
- done：离线模式 API 自动测试
- done：HarmonyOS HAP 构建
- done：真实对话、文案、图片与 10 页 PPTX 全链路测试
- done：真机安装、启动、首页布局及 AI 对话回包验证
- done：AI 对话改用专用接口并支持最多 8 轮链式对话记忆
- done：历史会话列表、完整消息恢复与继续追问
- done：生成后的真实 `.pptx` 下载及真机系统文件选择器导出
- done：真实图片文件保存、视频状态轮询及成功后 MP4 保存
- done：移除重复四图和虚假 15–90 秒选项，UI 与真实接口能力一致
- done：文件记忆知识库与轻量 RAG 检索
- done：知识库检索开关、引用来源标签、资料删除及删除确认
- done：作品库持久化、文案/图片/PPT/视频分类筛选、回看与删除确认
- done：创作中心新增语音、音乐、数据、Excel、PDF、思维导图、知识库、会议纪要入口
- done：Excel/PDF 原文件选择、上传、解析与知识库入库
- done：扫描版 PDF 前 10 页渲染、豆包多模态 OCR 与知识库入库
- done：旧版 `.xls` 工作表解析与知识库上传
- done：`.xlsx` 公式、缓存结果、图表类型和标题摘要解析
- pending：Excel 图表数据系列、样式和图片级还原
- done：华为 Core Speech Kit 文本转语音接入，支持独立朗读页及文案结果朗读/停止
- pending：音乐生成模型接入
- blocked：真实视频生成，火山方舟账号尚未开通 Seedance 视频模型；当前保留真实脚本并明确显示不可用
- pending：严格像素级一比一验收（设计稿与真机视口比例不同）
- pending：云服务器、HTTPS 域名、OSS/COS 对象存储
- pending：账号登录、会员权限、支付与正式隐私合规

## 2026-07-28 UI 精改

- done：文案、图片、PPT、视频四个创作窗口改为手机端纵向布局
- done：四个窗口共享项目上下文，并保留跨窗口创作链路
- done：补齐新建项目、选项切换、生成、重试、保存和返回按钮状态
- done：智能体执行页增加失败提示和重新生成能力
- done：对话历史空状态增加“开始第一次对话”入口
- done：知识库上传、保存、删除按钮增加明确的按压反馈
- done：新增 6 条本地演示作品，并通过一次性迁移写入作品库
- done：HarmonyOS HAP 构建与后端自动化测试
- done：真机完成四个创作窗口逐页截图、路由点击和文案真实生成回归

## 2026-07-29 Web 四流程演示

- done：Web 首页、AI 对话、AI 文案、AI 图片、AI PPT、AI 视频与作品库
- done：同一主题顺序打通文案、主视觉、5 页图文 PPTX 与 5 秒视频
- done：视频任务自动轮询、瞬时错误重试、继续查询与本地 MP4 持久化
- done：作品库四类筛选、打开成果、刷新和删除确认
- done：奥特曼、国风非遗、新能源汽车、社区咖啡四类题材预设
- done：奥特曼校园主题文案、图片、PPT 和稳定演示视频素材
- done：版权受限视频自动切换为原创光之巨人方案
- done：30 秒自动切换四窗口的现场演示模式
- done：桌面一键启动脚本、桌面端和手机浏览器响应式验收
- done：修复演示模式成果污染手动模式，未点击生成时结果区保持为空
- done：四个创作窗口题材输入同步，作品库四类成果均有预览与详细描述

## 2026-07-29 真正智能体升级

- done：DeepSeek 目标理解与动态任务规划
- done：LangGraph 规划、工具执行、质量检查与共享记忆
- done：Web 智能体控制台、计划展示和四窗口联动
- done：后端测试、Web 响应式回归与 HarmonyOS 构建
- blocked：本轮真机复装；HDC 设备由 `Offline` 变为 `[Empty]`，重新连接并解锁后运行 `.\run-device.ps1`
## 2026-07-29 继续验收

- done：补充 `/api/health` 兼容健康检查，避免脚本或演示误用 `/api/health` 时返回 404。
- done：后端测试、Web JS 语法检查、HarmonyOS HAP 构建重新通过。
- done：重启本地 FastAPI 服务，确认 `http://127.0.0.1:8787/api/health` 可用。
- blocked：真机当前仍未被 HDC 识别，`hdc list targets -v` 返回 `[Empty]`；需重新插线、解锁并允许 USB 调试后运行 `.\run-device.ps1`。

## 2026-07-29 真机恢复验收

- done：HDC 已恢复在线，设备 `2MH0224429047047` 显示 `USB Connected`。
- done：执行 `.\run-device.ps1` 成功安装 `entry-default-signed.hap` 并启动应用。
- done：确认真机反向端口映射 `tcp:8790 -> tcp:8787 [Reverse]` 存在。
- done：保存真机首页截图到 `docs/qa/screenshots/device_latest_after_install.jpeg`。
- done：真机点击验收 6 个入口：AI文案、AI图片、AI PPT、AI视频、AI对话、我的作品，均进入对应页面。

## 2026-07-29 AI Agent 平台化扩展

- done：后端 Agent Planner 从 4 类交付物扩展为 12 类工具：文案、图片、PPT、视频、对话、语音、音乐、数据、PDF、Excel、思维导图、知识库RAG。
- done：后端保存逻辑支持扩展工具类型，不再因输出编号超过 3 导致保存失败。
- done：Web AI Agent 工作台新增 12 个可勾选工具、工具库说明和多端适配矩阵。
- done：HarmonyOS 首页新增语音、音乐、数据、PDF、Excel、思维导图等扩展 Agent 入口。
- done：HarmonyOS Agent 页新增 12 类工具库、多端适配矩阵和 8 步智能体执行链路。
- done：验证 Web JS、后端测试、扩展输出推断和 HarmonyOS HAP 构建。
- blocked：真机复装本轮未执行；`hdc` 当前无在线设备，连接并解锁后运行 `.\run-device.ps1`。

## 2026-07-29 业务 Agent 闭环增强

- done：Web 首页新增教育课件、创业路演、电商营销、办公文档、企业运营、多媒体内容 6 个业务 Agent 场景。
- done：业务场景点击后自动进入 AI Agent，带入目标和工具组合，减少现场手动配置。
- done：作品库筛选扩展到 12 类工具成果，并统一提供“打开成果”按钮。
- done：扩展工具成果可恢复共享上下文并进入 Agent 工作台继续补全。
- done：后端和鸿蒙离线 Agent 增加业务意图推断，创业/BP/路演优先于教育关键词，避免误判。
- done：HarmonyOS 首页新增业务场景入口，点击后进入 Agent 并让后端自动推断工具链。
- done：验证 Web JS、后端测试、业务场景推断和 HarmonyOS HAP 构建。
- pending：语音真实音频、音乐真实文件、PDF/Excel导出文件和脑图文件仍需接入对应模型/文件生成器。
- blocked：真机当前为 `USB Offline`，需解锁并重新授权 USB 调试后运行 `.\run-device.ps1` 覆盖安装。

## 2026-07-29 下一步 Web 实操验收

- done：重启本地 FastAPI 服务，确认 `http://127.0.0.1:8787/api/health` 返回 DeepSeek + 火山引擎已配置。
- done：复测扩展 Agent：指定输出 `[4,5,6,7,8,9,10,11]` 后端正确返回同一组输出。
- done：扩展 Agent 运行记录 `runId=4`，质量分 `100`。
- done：对话、语音、音乐、数据、PDF、Excel、思维导图、知识库 8 类结构化成果已保存到作品库。
- done：重新打开 Web 实操页 `http://127.0.0.1:8787/web/`。

## 2026-07-29 多端适配扩展

- done：Web 首页新增“多端适配中心”，展示 HarmonyOS、Web、Android Native、React Native、Flutter、小程序/PC。
- done：HarmonyOS 首页“多端工作方式”改为跨端架构口径。
- done：HarmonyOS Agent 页多端矩阵扩展为 App / Web / RN / Flutter / Android / 小程序。
- done：新增 `docs/MULTI_PLATFORM_ADAPTATION.md`，说明统一后端 API、多端职责、目录建议和开发优先级。
- done：验证 Web 多端区块可访问、Web JS 语法通过、HarmonyOS HAP 构建通过。
- pending：实际创建 Android Native、React Native 或 Flutter 独立客户端工程。
