# AI 鸿蒙创意工坊

面向创作者的 HarmonyOS NEXT 多模态 AI 创作平台。项目将需求输入、Agent 规划、RAG 检索、文案/图片/PPT/视频工具调用、流式反馈、人工确认和作品留存串成完整工作流。

## 技术架构

- HarmonyOS：ArkTS、ArkUI、Stage 模型、Preferences、HTTP/SSE 客户端
- Web：原生响应式页面，与鸿蒙端复用后端契约
- AI 后端：FastAPI、LangGraph、Pydantic、SQLAlchemy、SQLite/PostgreSQL、Redis（可选）
- 模型适配：OpenAI-compatible、DeepSeek、火山方舟；未配置密钥时使用可追踪的离线演示模式
- 产物：动态 PPTX、图片与视频任务、作品库及 Agent 运行记录

## 核心流程

1. 用户提交主题、受众、风格和产物要求。
2. 后端创建 Agent 运行记录并生成执行计划。
3. RAG 检索品牌资料，工具节点依次生成文案、图片、PPT 或视频任务。
4. SSE 返回步骤、Token、错误与结果事件；高风险或付费操作进入人工确认。
5. 结果、来源、模型参数和异常日志落库，客户端可查看历史版本与作品。

主要接口：

- `POST /api/agent/plan`：生成执行计划，不触发付费媒体生成。
- `POST /api/agent/run`：运行多步骤创作工作流。
- `GET /api/agent/runs`：查询历史运行记录。
- 兼容早期客户端的创作与作品库接口保留在 `server/`。

## 本地运行

### 后端

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\pip.exe install -r requirements-dev.txt
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8787
```

访问 `http://127.0.0.1:8787/docs` 查看接口文档。模型密钥只通过环境变量传入，仓库不保存任何真实密钥。

### HarmonyOS

使用 DevEco Studio 打开仓库根目录并同步依赖，选择 API 12+ 设备运行 `entry`。命令行构建：

```powershell
hvigorw --no-daemon assembleHap
```

默认构建未签名 HAP。真机安装需要在本地配置自己的调试签名，签名证书和密码不进入仓库。

### Web 与兼容代理

```powershell
cd server
npm ci
node server.mjs
```

也可以运行根目录的 `run-web.ps1` 启动网页演示。

## 验证

- 后端：`cd backend && python -m pytest -q`
- Node 代理：`cd server && npm ci && node --check server.mjs`
- HarmonyOS：本地 DevEco/Hvigor `assembleHap`
- GitHub Actions 验证后端测试和 Node 语法；公共 Runner 不伪造 HarmonyOS SDK 构建结果。

本次本地验证：后端 11 项测试通过，Node 代理语法检查通过，成功生成未签名 HAP。尚未宣称真机安装、商店发布或真实付费模型调用。

## 仓库边界

公开仓库不包含 `.env`、模型密钥、签名证书、签名密码、生成产物、本地数据库和构建目录。`build-profile.json5` 为无签名公开配置。

## 许可证

MIT
