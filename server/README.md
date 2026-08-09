# DeepSeek 安全代理

1. 在 DeepSeek 控制台创建新的 API Key。
2. PowerShell 中进入本目录并设置当前终端环境变量：
   `$env:DEEPSEEK_API_KEY='你的新Key'`
3. 启动：`npm start`
4. 连接真机或启动模拟器后执行 `hdc rport tcp:8787 tcp:8787`。
5. 应用固定访问 `http://127.0.0.1:8787`，无需修改电脑 IPv4。

## 通用PPT生成

App 输入任意主题后，服务端会让模型生成12页结构，并在
`server/generated/` 下导出真实 `.pptx`。在App的PPT预览页点击
“下载真实PPT”即可通过本地代理打开生成文件。

生成文件只保存在本机，不会写入HAP。正式部署时应将代理部署到
HTTPS服务，并定期清理生成文件。
6. 使用应用首页的连接状态完成检查。

真机和模拟器统一使用 HDC 反向端口转发。

API Key 只保存在代理进程环境变量中，禁止写入 ArkTS、Git 或安装包。
