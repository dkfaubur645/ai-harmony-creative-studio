# AI鸿蒙创意工坊 FastAPI 后端

## 已实现

- FastAPI API Gateway
- LangGraph 创作工作流
- Chat、Image、PPT、Video Agent 统一调度
- 火山方舟与 DeepSeek 兼容调用
- `python-pptx` 动态页数 PPTX 导出
- SQLite 本地开发数据库
- PostgreSQL、Redis、Docker Compose 生产配置
- 聊天记录与作品表
- 与 HarmonyOS App 当前接口兼容

## 本地运行

```powershell
cd backend
Copy-Item .env.example .env
.\.venv\Scripts\python.exe -m uvicorn app.main:app --host 0.0.0.0 --port 8787
```

未配置 `AI_API_KEY` 时使用离线演示，配置后调用真实模型。禁止把真实密钥提交到仓库。

## 测试

```powershell
.\.venv\Scripts\python.exe -m pytest -q
```

## 智能体 API

- `POST /api/agent/plan`：DeepSeek 分析目标，动态选择 RAG、文案、图片、PPTX 和视频工具。
- `POST /api/agent/run`：执行 LangGraph 的 Planner、Tool Executor、Quality Reviewer 节点。
- `GET /api/agent/runs`：读取数据库中的运行历史。

运行请求示例：

```json
{
  "goal": "为校园AI创意节制作完整传播方案",
  "outputs": [0, 1, 2, 3],
  "useKnowledge": true,
  "saveWorks": true
}
```

`outputs` 中 `0/1/2/3` 分别代表文案、主视觉、PPTX 和 5 秒视频。媒体任务只在明确勾选后执行，避免无意产生 API 费用。

## Docker

复制 `.env.example` 为 `.env`，填写强密码与服务器端密钥，然后运行：

```powershell
docker compose up -d --build
```

生产环境还需要 Nginx HTTPS、对象存储和域名。App 发布版应将
`ApiConfig.API_BASE_URL` 改成正式 HTTPS 域名，不再依赖 `hdc rport`。
