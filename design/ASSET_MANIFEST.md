# AI 鸿蒙创意工坊设计资产清单

## 设计基准

- 来源：用户提供的新版六屏高保真设计总览图
- Design ID：`AI-STUDIO-SIX-SCREENS`
- 原图：`docs/design/assets/AI-STUDIO-SIX-SCREENS.png`
- 页面参考图：`docs/design/references/home.png`、`chat.png`、`copy.png`、`image.png`、`ppt.png`、`video.png`
- 视觉方向：深海蓝黑背景、蓝紫渐变、星空科技感、圆角卡片
- 目标设备：HarmonyOS NEXT 手机端，兼顾平板与 2in1 自适应

## 页面映射

| 设计区域 | ArkUI 页面 | 实现状态 |
| --- | --- | --- |
| 首页与一句话创作入口 | `pages/Index.ets` | 已重构 |
| 独立 AI 对话 | `pages/ChatPage.ets` | 已实现 |
| 独立 AI 文案 | `pages/CopyPage.ets` | 已实现 |
| 独立 AI 图片 | `pages/ImagePage.ets` | 已实现 |
| 独立 AI PPT | `pages/PPTStudio.ets` | 已实现 |
| 独立 AI 视频 | `pages/VideoPage.ets` | 已实现 |
| 创作类型与需求输入 | `pages/Category.ets`、`pages/Create.ets` | 已接通 |
| Agent 任务执行进度 | `pages/Agent.ets` | 已接通 |
| 文案/图片/PPT/视频结果 | `pages/Result.ets`、`pages/PPT.ets` | 已接通 |
| 作品管理 | `pages/Works.ets` | 已重构 |

## 交互闭环

需求输入 → 选择输出类型 → Agent 执行 → 结果预览 → 保存作品。

说明：API 密钥只配置在电脑端代理服务的环境变量中，不写入 HAP 或仓库。
