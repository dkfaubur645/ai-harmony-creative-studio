# Changes

## 2026-07-27｜AI创意工作台 V1.0

### 完成内容

- 重构 HarmonyOS 首页及 AI 对话、文案、图片、PPT、视频独立页面。
- 新增 `backend/` FastAPI 工程。
- 新增 LangGraph 创作工作流与 OpenAI 兼容模型适配层。
- 新增 SQLite/PostgreSQL 数据模型、Redis/Docker Compose 配置。
- 新增动态页数 PPTX 生成与下载接口。
- 保持 `/health`、`/api/create`、`/api/ppt/chat`、`/api/ppt/generate`、
  `/api/video/status`、`/files/*` 与现有 App 兼容。

### 验证

- `python -m pytest -q`：passed，4 tests（包含 Excel 文件上传解析）。
- `GET http://127.0.0.1:8787/health`：passed。
- `node --check server/server.mjs`：passed。
- HarmonyOS `assembleHap`：passed。
- FastAPI 本地服务 `127.0.0.1:8787`：running，SQLite 离线模式。
- Docker Compose 文件：已生成；本机 Docker Desktop 未安装，未运行容器验证。

### 真机与真实模型验证

- 已启用火山引擎真实模型配置，健康检查显示已连接。
- 使用 `hdc rport tcp:8790 tcp:8787` 接通真机和电脑后端。
- 修复首页卡片高度与主视觉尺寸，6 个功能入口和 5 个底部分类在真机完整显示。
- 已验证真实 AI 对话、文案、图片和 10 页 `.pptx` 生成。
- 真机 AI 对话已成功收到模型回复。
- AI 对话已从通用创作接口切换到 `/api/chat`，客户端保存 `conversationId`，
  服务端按父会话链回溯最多 8 轮用户与助手消息。
- 新增 `/api/conversations` 与会话详情接口，以及 HarmonyOS 历史对话页面；
  可从历史列表恢复完整消息并沿原会话继续追问。
- PPT 页面不再尝试直接打开 HTTP 地址，而是下载二进制 `.pptx`，通过
  `DocumentViewPicker.save()` 让用户选择真机保存位置，并写入授权 URI。
- PPT 页数文案改为读取实际生成页数，不再固定显示 12 页。
- 文件导出服务已通用于 PPT、图片和视频；图片生成后可保存真实文件，
  视频任务成功后可轮询状态并保存 MP4。
- 图片页不再把同一结果重复显示成 4 张；当前真实能力明确为单图生成。
- 视频页参数收敛为 Seedance 接口实际使用的 5/6 秒及三种比例；
  视频模型未开通时仍返回真实生成的视频脚本，并显示 `unavailable`。
- 扫描 PDF 无文本层时，后端使用 Poppler 渲染前 10 页，再调用现有豆包
  多模态模型进行 OCR；真实扫描 PDF 上传联调已通过，结果可进入 RAG 知识库。
- 新增 `/api/knowledge` 资料保存与列表接口，以及关键词召回的轻量 RAG。
- 新增鸿蒙端“文件记忆”页面，支持删除确认；AI 对话可开关知识库检索，
  并用独立标签显示实际引用的知识库资料。
- 创作中心新增 8 个扩展入口：语音合成、音乐生成、数据分析、Excel 处理、
  PDF 处理、思维导图、知识库问答、会议纪要。
- 数据分析、思维导图、会议纪要可调用真实文本模型；音乐明确显示“待接模型”，
  没有伪造生成结果。
- 语音合成已接入华为 Core Speech Kit：新增独立朗读页面，支持最长 10000 字中文播报、
  朗读状态反馈、停止播放和页面退出时释放引擎；文案页与创作结果页可直接朗读生成内容。
- Excel/PDF 已升级为真文件模式：HarmonyOS `DocumentViewPicker` 选择文件，
  Network Kit multipart 上传，FastAPI 使用 `openpyxl` / `pypdf` 解析，
  解析结果自动保存到知识库并可用于对话检索。
- 新增旧版 `.xls` 支持：HarmonyOS 文件选择器、MIME 类型及后端 `xlrd`
  解析链路均已接通，读取前 5 个工作表、每表前 200 行和 30 列。
- 增强 `.xlsx` 知识提取：同时读取公式与缓存结果，并从 OOXML 图表文件提取
  柱状图、折线图、饼图等图表类型及标题，作为可检索的图表摘要。
- 文件限制为 `.xlsx`、文字型 `.pdf`、20MB；扫描版 PDF 会明确提示需要 OCR。
- 作品库分类标签已改为真实筛选，支持分类空状态；删除作品增加二次确认，
  删除结果继续通过 HarmonyOS Preferences 持久化。
- 截图：`docs/qa/screenshots/home_real_device_compact.jpeg`、
  `docs/qa/screenshots/chat_reply_real_device.jpeg`。

### 当前阻塞

- 火山方舟账号未开通 Seedance 2.0 视频模型，官方接口返回 `ModelNotOpen`。
- 最新 HAP 已覆盖安装并成功启动；用户使用真机期间不再执行自动点击。
- 设计源图与真机视口比例不同，因此当前完成的是高保真真机验收，不宣称严格像素级 100% 一比一。

## 2026-07-28｜全链路 UI 精改与交互修复

### 完成内容

- 重排 AI 文案、AI 图片、AI PPT、AI 视频四个创作窗口，取消不适合手机竖屏的左右分栏。
- 四个窗口继续共享项目主题、目标用户、文案和视觉方向，不改为彼此孤立的工具。
- 修复新建项目、类型/风格/比例/页数选择、生成、重试、保存、历史和知识库等交互状态。
- 智能体执行页增加明确的失败态、重试入口和运行中禁用状态。
- 对话历史空状态增加直达对话页的按钮，知识库操作补充按压反馈。
- 统一主要页面字体与文字层级，移除真机容易异常显示的 Emoji 和特殊符号。
- 作品库新增 6 条演示数据，并通过一次性迁移保证已有安装也能看到新增内容。

### 验证

- HarmonyOS `assembleHap`：passed，`BUILD SUCCESSFUL`。
- FastAPI `pytest -q`：passed，8 tests。
- 最新签名 HAP：已生成；真机运行截图需设备解锁后补验。

### 真机补验

- 最新签名 HAP 已覆盖安装并成功启动。
- 首页、AI 文案、AI 图片、AI PPT、AI 视频路由点击均通过。
- AI 文案通过电脑后端和 `hdc rport tcp:8790 tcp:8787` 完成真实生成，按钮运行中禁用和生成完成状态正常。
- 修复 AI 文案首个类型标签在真机上的省略问题，显示为“营销”，提交给模型的完整类型仍为“营销文案”。
- 真机证据：
  - `docs/qa/screenshots/ai_final.jpeg`
  - `docs/qa/screenshots/copy_generated_done.jpeg`
  - `docs/qa/screenshots/image_refined.jpeg`
  - `docs/qa/screenshots/ppt_refined.jpeg`
  - `docs/qa/screenshots/video_refined.jpeg`

## 2026-07-29｜Web 端四流程与现场演示

### 完成内容

- 完善 `web/index.html`、`web/styles.css`、`web/app.js`，增加真实四流程流水线、
  阶段进度、失败重试、成果恢复和 30 秒自动演示。
- 文案、图片、PPT、视频四个窗口共享项目上下文，并分别保存独立成果，避免后续
  阶段覆盖前一阶段内容。
- PPT 阶段生成 5 页图文 `.pptx`，复用已生成主视觉以缩短现场等待。
- 视频任务支持自动轮询、三次瞬时错误重试、手动继续查询；成功后服务端下载并
  保存本地 MP4。
- 新增 Web 作品删除接口和删除确认；作品库支持四类筛选、打开成果与图片缩略图。
- 新增奥特曼特摄、国风非遗、新能源汽车和社区咖啡预设。
- 新增桌面启动文件：
  - `现场演示_AI鸿蒙创意工坊Web端.cmd`
  - `手动操作_AI鸿蒙创意工坊Web端.cmd`

### 验证

- `node --check web/app.js`：passed。
- `pytest -q`：passed，10 tests。
- 真实流程：文案、图片、5 页/5 张媒体 PPTX、5.09 秒 MP4：passed。
- Playwright 桌面端、390px 手机端和自动四窗口演示：passed。
- 截图：`docs/qa/screenshots/web_four_flow_verified.png`、
  `docs/qa/screenshots/web_mobile_home_verified.png`、
  `docs/qa/screenshots/web_demo_four_windows.png`、
  `docs/qa/screenshots/web_demo_ultraman_video_frame.png`。

### 已处理问题

- 火山视频任务遇到奥特曼官方角色时返回版权策略限制。服务端现自动将视频提示词
  改写为原创光之巨人，并移除官方角色参考图；预生成演示视频用于现场稳定展示。

## 2026-07-29 Web 手动模式状态修复

- 手动模式不再自动恢复或展示演示成果，文案、图片、PPT、视频结果区初始为空。
- 只有本次点击“生成”完成的窗口才显示结果；30 秒演示数据不再写入手动模式存储。
- 题材预设同步到文案、图片、PPT、视频四个窗口，避免各窗口主题不一致。
- 作品库为文案、图片、PPT、视频统一补齐预览与具体成果描述。
- 强化 DeepSeek 结构化生成要求：完整正文、可执行生图提示词、具体 PPT 页内容与分秒视频脚本。
- 验证：`node --check web/app.js` passed；后端 `10 passed`；浏览器手动空状态、点击后显示和演示隔离 passed。

## 2026-07-29 真正智能体升级

### 完成内容

- 新增 DeepSeek Planner：根据自然语言目标和用户勾选的交付物动态选择文案、主视觉、PPTX、视频与知识库工具。
- 将 LangGraph 升级为“规划 → 工具执行 → 质量审查”三节点工作流，返回可展示的执行计划和质量评分。
- 新增 `/api/agent/plan`、`/api/agent/run`、`/api/agent/runs`，并持久化智能体运行记录、计划、结果和审查报告。
- Web 新增独立智能体工作台，支持预览计划、一键运行、逐步状态、知识来源、质量评分和成果保存。
- HarmonyOS 智能体页改为调用真实 `/api/agent/run`，展示服务端动态计划，不再使用固定步骤假装执行。
- 四个创作窗口继续共享同一项目上下文；智能体完成后可把文案、图片、PPTX、视频写入对应窗口和作品库。

### 验证

- DeepSeek 实际智能体运行：`completed`，运行记录 `runId=1`，质量评分 `100`。
- FastAPI：`11 passed`。
- Web JavaScript：`node --check web/app.js` passed。
- Web 桌面与 390×844 手机布局：passed，无横向溢出。
- HarmonyOS `assembleHap`：`BUILD SUCCESSFUL`。
- 本轮真机复装：blocked，HDC 当前无在线设备；项目代码与签名 HAP 已准备好。
## 2026-07-29 继续验收与健康检查兼容

### 完成内容

- 后端新增 `/api/health` 兼容路由，保留原 `/health` 不变。
- 重启本地 `127.0.0.1:8787` FastAPI 服务，确认 DeepSeek + 火山引擎配置仍为可用状态。
- 重新检查 HDC，当前仍未发现在线真机，未执行覆盖安装。

### 验证

- `backend\.venv\Scripts\python.exe -m pytest tests\test_app.py -q`：passed，11 passed。
- `node --check web\app.js`：passed。
- `hvigorw.bat --no-daemon assembleHap`：passed，BUILD SUCCESSFUL。
- `GET http://127.0.0.1:8787/api/health`：passed。
- `hdc list targets -v`：blocked，返回 `[Empty]`。

## 2026-07-29 真机恢复安装与入口点击验收

### 完成内容

- 真机重新上线后执行 `.\run-device.ps1`，完成 HAP 覆盖安装、端口映射和应用启动。
- 确认 `tcp:8790 -> tcp:8787 [Reverse]` 仍存在，真机可访问电脑端后端。
- 保存最新真机截图：`docs/qa/screenshots/device_latest_after_install.jpeg`。
- 使用 `uitest uiInput click` 验收首页入口路由：
  - AI文案：`pages/CopyPage`
  - AI图片：`pages/ImagePage`
  - AI PPT：`pages/PPTStudio`
  - AI视频：`pages/VideoPage`
  - AI对话：`pages/ChatPage`
  - 我的作品：`pages/Works`

### 验证

- `.\run-device.ps1`：passed，`install bundle successfully`，`start ability successfully`。
- `hdc fport ls`：passed，显示 `[Reverse] tcp:8790 tcp:8787`。
- 真机截图：passed，首页显示模型在线。

## 2026-07-29 AI Agent 平台化扩展

### 完成内容

- 后端 `AIProvider` 的 Agent Planner 从 4 类交付物扩展为 12 类工具：文案、图片、PPT、视频、对话、语音、音乐、数据、PDF、Excel、思维导图、知识库RAG。
- 后端 `run_agent` 保存逻辑改为安全映射，扩展工具可作为结构化 Agent 成果保存，不再因输出编号超过 3 报错。
- Web AI Agent 工作台新增 12 个可勾选工具、工具库说明、多端适配矩阵，并修复扩展工具的成果映射边界。
- HarmonyOS 首页新增语音合成、音乐生成、数据分析、PDF处理、Excel处理、思维导图等扩展 Agent 入口，全部进入同一 Agent 工作台。
- HarmonyOS Agent 页新增 12 类工具库、多端适配说明和 8 步执行链路，更明确体现“规划 → 选工具 → 调用 → 审校 → 保存”的智能体流程。

### 能力边界

- 当前真实文件生成链路：文案、图片、PPTX、5/6秒视频。
- 当前规划型 Agent：语音、音乐、数据、PDF、Excel、思维导图。它们会进入计划和作品记录，但未承诺自动导出真实音频、音乐、PDF、Excel 或脑图文件。

### 验证

- `node --check web\app.js`：passed。
- `backend\.venv\Scripts\python.exe -m pytest tests\test_app.py -q --tb=short`：passed，11 passed。
- 扩展输出推断：`生成语音音乐数据PDF Excel思维导图` → `[5, 6, 7, 8, 9, 10]`。
- HarmonyOS `hvigorw.bat --no-daemon assembleHap`：passed，BUILD SUCCESSFUL。
- 真机复装：blocked，当前 `hdc` 无在线设备；连接并解锁后运行 `.\run-device.ps1`。

## 2026-07-29 业务 Agent 闭环增强

### 完成内容

- Web 首页增加 6 类业务智能体：教育课件、创业路演、电商营销、办公文档、企业运营、多媒体内容。
- 业务智能体点击后会自动填写 Agent 目标、选择对应工具组合并进入 AI Agent 工作台。
- 作品库从 4 类筛选扩展为 12 类筛选，所有卡片都提供“打开成果”，无下载链接的结构化成果也能恢复到 Agent 工作台查看和继续创作。
- 后端 `infer_outputs` 增加业务场景映射，并把创业/BP/路演放在教育/学习之前，解决“校园AI学习助手路演”被误判为教育课件的问题。
- HarmonyOS 首页增加业务场景入口，携带 prompt 进入 Agent；Agent 支持空输出列表时由后端/离线规则自动推断工具链。
- HarmonyOS 本地作品保存的 `outputNames` 扩展到 12 类工具，避免扩展输出显示成“作品”。

### 能力边界

- 真实生成闭环仍以文案、图片、PPTX、5/6 秒视频为主。
- 语音、音乐、数据、PDF、Excel、思维导图、知识库当前可以进入 Agent 规划、保存和回看；真实音频/音乐/文件导出需要后续接入对应生成器。

### 验证

- `node --check web\app.js`：passed。
- `backend\.venv\Scripts\python.exe -m pytest tests\test_app.py -q --tb=short`：passed，11 passed。
- 业务推断：教育课件 → `[4,0,2,8,10,11]`；创业路演 → `[0,1,2,3,7,10]`；电商营销 → `[0,1,3,5,6]`；办公文档 → `[7,8,9,10,11]`。
- HarmonyOS `hvigorw.bat --no-daemon assembleHap`：passed，BUILD SUCCESSFUL。
- 真机复装：blocked，`hdc list targets -v` 显示设备 `USB Offline`。

## 2026-07-29 下一步 Web 实操验收

### 完成内容

- 停止旧的 8787 后端进程，并使用当前代码重新启动 FastAPI。
- 确认健康检查返回 `deepseek+volcengine`，文本、图片、视频配置均可用。
- 低成本跑通扩展 Agent：只测试对话、语音、音乐、数据、PDF、Excel、思维导图、知识库，不触发生图和视频额度。
- 后端返回输出编号 `4,5,6,7,8,9,10,11`，说明 12 类工具链传参与规划已生效。
- 作品库新增 8 条扩展工具成果，可在 Web 端按分类查看。

### 验证

- `GET /api/health`：passed。
- `POST /api/agent/run`：passed，`runId=4`，质量分 `100`。
- `GET /api/works`：passed，作品总数 `22`。
- 真机状态：仍为 `USB Offline`，未执行覆盖安装。

## 2026-07-29 多端适配扩展

### 完成内容

- Web 首页增加“多端适配中心”，明确当前可演示端为 HarmonyOS 和 Web，Android Native、React Native、Flutter、小程序/PC 为后续扩展端。
- HarmonyOS 首页的多端说明改为“当前已支持 HarmonyOS 真机与 Web 实操；后续 Android、RN、Flutter、小程序和 PC 端复用同一后端 Agent API”。
- HarmonyOS Agent 页多端矩阵从手机/折叠屏/平板/PC 扩展为 HarmonyOS、折叠屏/平板、PC/2in1、Web/PWA、Android、React Native、Flutter、小程序。
- 新增 `docs/MULTI_PLATFORM_ADAPTATION.md`，记录跨端架构、统一 API、共享数据模型、Android/RN/Flutter 推荐目录和答辩话术。

### 能力边界

- 已落地并可演示：HarmonyOS App、Web/PWA。
- 未创建独立工程：Android Native、React Native、Flutter、小程序。当前是架构和产品适配方案，不是完整跨端源码交付。

### 验证

- `node --check web\app.js`：passed。
- Web 首页检查：`MULTI-PLATFORM` 区块可访问。
- HarmonyOS `hvigorw.bat --no-daemon assembleHap`：passed，BUILD SUCCESSFUL。
# 2026-08-09 GitHub 独立仓库交付

- 从已验证工程复制公开版，移除 `.env`、签名配置、证书密码、生成产物、构建缓存和依赖目录。
- 新增公开安全的无签名 `build-profile.json5`、根目录 `.gitignore`、GitHub Actions 与 MIT License。
- CI 验证 FastAPI 测试和 Node 代理语法；HarmonyOS HAP 在本地 DevEco SDK 上单独构建并记录结果。
