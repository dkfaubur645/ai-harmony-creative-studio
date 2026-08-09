# Design QA

## Source

- Board: `docs/design/assets/AI-STUDIO-SIX-SCREENS.png`
- Design ID: `AI-STUDIO-SIX-SCREENS`
- Target: HarmonyOS NEXT phone, dark mode
- Covered routes: 首页、AI对话、AI文案、AI图片、AI PPT、AI视频、作品库、我的

## Current result

`runtime passed / strict pixel comparison pending`

The signed HAP installs and launches on the connected phone. The home page now fits all six
creation cards and all five bottom navigation categories without overlap. The AI chat page
also reached the configured backend and displayed a real model response.

Evidence:

- `docs/qa/screenshots/home_real_device_compact.jpeg`
- `docs/qa/screenshots/chat_real_device.jpeg`
- `docs/qa/screenshots/chat_reply_real_device.jpeg`

Strict `100%` restoration is not claimed because the supplied design is a multi-screen board
whose home crop has a different aspect ratio from the 1256×2760 device viewport. A viewport-
matched source frame is required for meaningful pixel diff and heatmap generation.

## 2026-07-28 refined pass

- Code review: passed for the four vertical creation windows, agent retry state, chat-history empty action, and knowledge-base button feedback.
- Build: passed.
- Backend regression: passed, 8 tests.
- Real-device visual and click regression: pending because the connected phone is locked.
- Acceptance rule: no fake preview controls; unavailable actions remain visibly disabled and explain their prerequisite.

## 2026-07-28 real-device completion

- HAP install and application launch: passed.
- Home and four creation-window route clicks: passed.
- Copy generation with the configured backend: passed.
- Loading, disabled, generated, empty-preview and save-prerequisite states: passed.
- Evidence:
  - `docs/qa/screenshots/ai_final.jpeg`
  - `docs/qa/screenshots/copy_generated_done.jpeg`
  - `docs/qa/screenshots/image_refined.jpeg`
  - `docs/qa/screenshots/ppt_refined.jpeg`
  - `docs/qa/screenshots/video_refined.jpeg`

## 2026-07-29 Web four-flow completion

- Desktop viewport 1440×1000: passed.
- Mobile viewport 390×844: passed; document width equals viewport width, no horizontal overflow.
- Model status: DeepSeek text and Volcengine image/video configured.
- Real workflow: copy, image, five-slide illustrated PPTX and five-second MP4 passed.
- Automatic 30-second presentation: passed; visited four creation windows and ended in works library.
- Works library: four creation types, open-result links, filters, refresh and delete confirmation passed.
- Evidence:
  - `docs/qa/screenshots/web_four_flow_verified.png`
  - `docs/qa/screenshots/web_mobile_home_verified.png`
  - `docs/qa/screenshots/web_demo_four_windows.png`
  - `docs/qa/screenshots/web_demo_ultraman_video_frame.png`

## 2026-07-29 Real Agent completion

- Desktop Agent workspace: passed.
- Mobile viewport 390×844: passed; document width equals viewport width.
- Mobile primary navigation reduced to Home, Agent, Chat and Works.
- Planner, dynamic tool selection, shared memory, step states and quality review are visible.
- HarmonyOS signed HAP build: passed.
- Real-device reinstall in this final pass: blocked because HDC currently reports no connected target.
- Evidence:
  - `docs/qa/screenshots/web_real_agent_completed.png`
  - `docs/qa/screenshots/web_real_agent_mobile.png`
