import json
import re
import base64
from pathlib import Path
from typing import Any
from uuid import uuid4

import httpx

from ..config import Settings
from ..schemas import AgentPlan, AgentPlanStep, CreativeResult, Slide

AGENT_OUTPUT_DEFINITIONS = {
    0: ("文案Agent", "DeepSeek文案工具", "形成标题、口号、正文、卖点与行动号召"),
    1: ("视觉Agent", "火山Seedream生图工具", "生成继承品牌与文案语义的主视觉"),
    2: ("PPT Agent", "PPTX排版导出工具", "组织完整演示结构并导出可下载文件"),
    3: ("视频Agent", "火山Seedance视频工具", "生成分秒脚本、分镜与视频任务"),
    4: ("对话Agent", "需求澄清与上下文记忆", "把模糊想法整理成可执行创作目标"),
    5: ("语音Agent", "TTS脚本文案规划", "生成适合配音合成的口播文稿、语气与停顿建议"),
    6: ("音乐Agent", "音乐生成提示词规划", "生成背景音乐风格、节奏、情绪与使用场景说明"),
    7: ("数据Agent", "数据分析规划器", "输出数据指标、分析维度、图表建议和结论框架"),
    8: ("PDF Agent", "PDF解析与摘要规划", "规划PDF提取、摘要、问答和知识库入库流程"),
    9: ("Excel Agent", "Excel处理与图表规划", "规划表格清洗、公式检查、图表和经营结论"),
    10: ("思维导图Agent", "结构化大纲工具", "把项目拆成主题、分支、行动项和验收节点"),
    11: ("知识库Agent", "RAG检索增强", "检索本地资料并把引用来源注入创作上下文"),
}

EMOJI_PATTERN = re.compile(
    "[\U0001F1E6-\U0001F1FF\U0001F300-\U0001FAFF\u2600-\u27BF\uFE0F\u200D]+"
)


def sanitize_display_text(value: str) -> str:
    cleaned = EMOJI_PATTERN.sub("", value)
    return re.sub(r"[ \t]{2,}", " ", cleaned).strip()


def normalize_text_field(value: Any) -> str:
    if isinstance(value, str):
        return value
    if isinstance(value, list):
        return "；".join(normalize_text_field(item) for item in value)
    if isinstance(value, dict):
        return "，".join(
            f"{key}：{normalize_text_field(item)}"
            for key, item in value.items()
        )
    return str(value)


def sanitize_result(result: CreativeResult) -> CreativeResult:
    result.title = sanitize_display_text(result.title)
    result.slogan = sanitize_display_text(result.slogan)
    result.body = sanitize_display_text(result.body)
    result.posterDescription = sanitize_display_text(result.posterDescription)
    result.videoScript = sanitize_display_text(result.videoScript)
    for slide in result.slides:
        slide.title = sanitize_display_text(slide.title)
        slide.summary = sanitize_display_text(slide.summary)
    return result


def requested_slide_count(text: str, fallback: int = 12) -> int:
    match = re.search(r"(\d{1,2})\s*页", text)
    if not match:
        return fallback
    count = int(match.group(1))
    return count if 5 <= count <= 30 else fallback


def requested_video_duration(text: str, fallback: int = 5) -> int:
    match = re.search(r"(\d{1,2})\s*秒", text)
    if not match:
        return fallback
    duration = int(match.group(1))
    return duration if duration in (5, 6, 60) else fallback


def requested_video_ratio(text: str, fallback: str = "16:9") -> str:
    for ratio in ("16:9", "9:16", "1:1"):
        if ratio in text:
            return ratio
    return fallback


def mock_result(prompt: str, slide_count: int) -> CreativeResult:
    short = prompt[:24] + ("…" if len(prompt) > 24 else "")
    slides = [
        Slide(
            index=index,
            title=["项目愿景", "需求洞察", "解决方案", "产品能力", "技术架构",
                   "应用场景", "核心优势", "商业模式", "实施计划", "阶段成果",
                   "发展规划", "未来展望"][(index - 1) % 12],
            summary=f"围绕“{short}”的第 {index} 部分核心内容",
        )
        for index in range(1, slide_count + 1)
    ]
    return CreativeResult(
        title=short or "AI创作方案",
        slogan="让灵感成为作品，让创作高效发生",
        body=f"围绕“{prompt}”，AI Agent 已完成需求理解、受众分析、内容结构和传播表达设计。",
        posterDescription="深色科技背景，蓝紫霓虹光效，中心主体清晰，适合商业展示。",
        videoScript="0-5秒提出需求；5-15秒展示产品；15-25秒呈现能力；25-30秒品牌收尾。",
        slides=slides,
    )


def infer_outputs(goal: str, requested_outputs: list[int]) -> list[int]:
    explicit = list(dict.fromkeys(
        item for item in requested_outputs if item in AGENT_OUTPUT_DEFINITIONS
    ))
    if explicit:
        return explicit
    business_mapping = [
        ((0, 1, 2, 3, 7, 10), ("创业", "路演", "融资", "bp", "商业计划", "创新赛", "答辩")),
        ((4, 0, 2, 8, 10, 11), ("教育", "课件", "课堂", "教学", "学习", "作业", "课程")),
        ((0, 1, 3, 5, 6), ("电商", "小红书", "直播", "种草", "商品", "新品", "营销")),
        ((7, 8, 9, 10, 11), ("办公", "会议", "周报", "月报", "报销", "合同", "文档")),
        ((4, 0, 7, 11), ("企业运营", "客服", "faq", "私域", "用户反馈", "社群")),
        ((0, 1, 3, 5, 6), ("多媒体", "宣传片", "口播", "短视频", "bgm", "配乐")),
        ((7, 9, 2), ("数据经营", "销售", "销售额", "excel", "报表", "图表")),
        ((4, 8, 11), ("知识库", "rag", "检索", "资料库", "问答")),
    ]
    mapping = [
        (0, ("文案", "文章", "脚本", "营销")),
        (1, ("图片", "海报", "视觉", "生图")),
        (2, ("ppt", "演示", "路演", "课件")),
        (3, ("视频", "短片", "分镜")),
        (4, ("对话", "需求", "沟通")),
        (5, ("语音", "配音", "tts", "朗读")),
        (6, ("音乐", "bgm", "背景音乐")),
        (7, ("数据", "分析", "报表")),
        (8, ("pdf", "文件", "文档")),
        (9, ("excel", "xlsx", "表格")),
        (10, ("思维导图", "脑图", "导图")),
        (11, ("知识库", "rag", "检索")),
    ]
    lowered = goal.lower()
    for outputs, words in business_mapping:
        if any(word in lowered for word in words):
            return list(outputs)
    inferred = [index for index, words in mapping if any(word in lowered for word in words)]
    return inferred or [0, 1, 2, 3]


def mock_plan(
    goal: str,
    requested_outputs: list[int],
    knowledge_sources: list[str] | None = None,
) -> AgentPlan:
    outputs = infer_outputs(goal, requested_outputs)
    definitions = AGENT_OUTPUT_DEFINITIONS
    steps = [
        AgentPlanStep(
            id=1,
            name="需求理解",
            agent="规划Agent",
            tool="目标分析与共享记忆",
            objective="识别目标、受众、交付物和统一创作约束",
            dependsOn=[],
        )
    ]
    for index, output in enumerate(outputs, start=2):
        agent, tool, objective = definitions[output]
        steps.append(AgentPlanStep(
            id=index,
            name=agent.replace("Agent", "").strip() or agent,
            agent=agent,
            tool=tool,
            objective=objective,
            dependsOn=[index - 1],
        ))
    steps.append(AgentPlanStep(
        id=len(steps) + 1,
        name="质量检查",
        agent="审校Agent",
        tool="一致性与完整性检查",
        objective="检查四类成果是否共享事实、受众、卖点和视觉方向",
        dependsOn=[len(steps)],
    ))
    return AgentPlan(
        goal=goal,
        audience="学生、教师、创业团队和小微企业",
        strategy="先明确目标与受众，再让所需创作工具共享同一项目上下文，最后统一审校并保存成果。",
        outputs=outputs,
        steps=steps,
        knowledgeSources=knowledge_sources or [],
    )


class AIProvider:
    def __init__(self, settings: Settings):
        self.settings = settings
        self.text_base_url = "https://api.deepseek.com"
        self.media_base_url = "https://ark.cn-beijing.volces.com/api/v3"

    async def create(
        self,
        prompt: str,
        outputs: list[int],
        reference_image_url: str = "",
    ) -> CreativeResult:
        slide_count = requested_slide_count(prompt)
        if not self.settings.text_configured:
            return mock_result(prompt, slide_count)
        result = await self._generate_text(prompt, slide_count)
        if reference_image_url:
            result.posterUrl = reference_image_url
        if 1 in outputs and self.settings.media_configured:
            result.posterUrl = await self._generate_image(result.posterDescription)
        if 2 in outputs and result.posterUrl:
            for slide in result.slides:
                if not slide.imageUrl:
                    slide.imageUrl = result.posterUrl
        if (
            2 in outputs
            and self.settings.media_configured
            and len(result.slides) <= 5
            and not result.posterUrl
        ):
            await self._generate_slide_images(result)
        if 3 in outputs and self.settings.media_configured:
            duration = requested_video_duration(prompt)
            if duration == 60:
                result.videoStatus = "storyboard_ready"
                return result
            try:
                protected_character = bool(re.search(r"奥特曼|ultraman", prompt, re.IGNORECASE))
                video_prompt = re.sub(
                    r"奥特曼|ultraman",
                    "原创光之巨人",
                    result.videoScript,
                    flags=re.IGNORECASE,
                )
                if protected_character:
                    video_prompt += " 采用原创英雄造型，不使用任何官方角色外观、标志、名称或商标。"
                result.videoTaskId = await self._create_video(
                    video_prompt,
                    "" if protected_character else result.posterUrl,
                    duration,
                    requested_video_ratio(prompt),
                )
                result.videoStatus = "queued" if result.videoTaskId else "failed"
            except Exception:
                result.videoStatus = "unavailable"
        return result

    async def plan(
        self,
        goal: str,
        requested_outputs: list[int],
        knowledge_context: str = "",
        knowledge_sources: list[str] | None = None,
    ) -> AgentPlan:
        outputs = infer_outputs(goal, requested_outputs)
        sources = knowledge_sources or []
        if not self.settings.text_configured:
            return mock_plan(goal, outputs, sources)
        system = (
            "你是AI鸿蒙创意工坊的规划智能体。只返回JSON，不要Markdown。"
            "字段必须包含goal,audience,strategy,outputs,steps。"
            "outputs只能从0到11选择，分别代表文案、图片、PPT、视频、对话、语音合成、音乐生成、数据分析、PDF处理、Excel处理、思维导图、知识库RAG。"
            "steps每项必须包含id,name,agent,tool,objective,dependsOn。"
            "当前可真实产出文件的工具是：DeepSeek文案、Seedream单张主视觉生图、"
            "PPTX结构与排版导出、Seedance 5或6秒视频任务、知识库检索。"
            "语音、音乐、数据、PDF、Excel和思维导图在当前版本作为规划型Agent输出结构化方案，"
            "不得承诺已经自动导出真实音频、音乐、PDF、Excel或脑图文件。"
            "步骤控制在4至12步，PPT页数和视频时长必须服从用户原始要求。"
            "计划必须体现目标理解、动态工具选择、共享上下文和最终质量检查，"
            "但不要输出隐藏思维过程，只输出简洁可执行计划。"
        )
        user = (
            f"用户目标：{goal}\n"
            f"指定交付物：{outputs}\n"
            f"知识库摘要：{knowledge_context[:6000] or '无'}"
        )
        payload = {
            "model": self.settings.ai_text_model,
            "messages": [
                {"role": "system", "content": system},
                {"role": "user", "content": user},
            ],
            "response_format": {"type": "json_object"},
            "stream": False,
            "temperature": 0.3,
        }
        data = await self._post_json(
            self.text_base_url,
            self.settings.text_api_key,
            "/chat/completions",
            payload,
            timeout=120,
        )
        content = str(data["choices"][0]["message"]["content"]).strip()
        content = re.sub(r"^```(?:json)?\s*|\s*```$", "", content)
        raw = json.loads(content)
        raw["goal"] = goal
        raw["audience"] = normalize_text_field(raw.get("audience", "目标用户"))
        raw["strategy"] = normalize_text_field(raw.get("strategy", "共享上下文协同创作"))
        raw["outputs"] = outputs
        raw["knowledgeSources"] = sources
        raw_steps = raw.get("steps")
        if not isinstance(raw_steps, list) or not raw_steps:
            return mock_plan(goal, outputs, sources)
        raw_steps = raw_steps[:8]
        for index, step in enumerate(raw_steps, start=1):
            if not isinstance(step, dict):
                return mock_plan(goal, outputs, sources)
            step["id"] = index
            for key in ("name", "agent", "tool", "objective"):
                step[key] = normalize_text_field(step.get(key, ""))
            depends = step.get("dependsOn", [])
            step["dependsOn"] = [int(item) for item in depends if str(item).isdigit()]
        return AgentPlan.model_validate(raw)

    async def _generate_slide_images(self, result: CreativeResult) -> None:
        for slide in result.slides:
            visual_prompt = (
                f"为《{result.title}》PPT第{slide.index}页生成一张16:9横版配图。"
                f"本页主题：{slide.title}。内容重点：{slide.summary}。"
                f"统一延续品牌口号“{result.slogan}”的视觉气质，"
                "采用高级商业发布会摄影与电影级光影，主体位于画面右侧，左侧保留深色干净留白，"
                "画面中不要出现文字、字母、数字、水印、边框或界面元素。"
            )
            slide.imageUrl = await self._generate_image(visual_prompt)

    async def chat(self, message: str, history: list[dict[str, str]] | None = None) -> str:
        if not self.settings.text_configured:
            return mock_result(message, 12).body
        messages: list[dict[str, str]] = [
            {
                "role": "system",
                "content": "你是AI鸿蒙创意工坊助手，回答清晰、准确、简洁，使用简体中文。",
            }
        ]
        messages.extend(history or [])
        messages.append({"role": "user", "content": message})
        payload = {
            "model": self.settings.ai_text_model,
            "messages": messages,
            "stream": False,
            "temperature": 0.6,
        }
        data = await self._post_json(
            self.text_base_url,
            self.settings.text_api_key,
            "/chat/completions",
            payload,
            timeout=120,
        )
        return sanitize_display_text(str(data["choices"][0]["message"]["content"]))

    async def ocr_images(self, images: list[bytes]) -> str:
        if not self.settings.media_configured:
            raise ValueError("OCR需要配置火山引擎多模态模型")
        content: list[dict[str, Any]] = [{
            "type": "text",
            "text": (
                "请按图片顺序识别扫描文档中的全部可见文字。"
                "保留标题、段落、列表和表格关系，只输出识别结果，不要解释。"
            ),
        }]
        for image in images:
            encoded = base64.b64encode(image).decode("ascii")
            content.append({
                "type": "image_url",
                "image_url": {
                    "url": "data:image/png;base64," + encoded,
                    "detail": "high",
                },
            })
        payload = {
            "model": self.settings.ai_vision_model,
            "messages": [{"role": "user", "content": content}],
            "stream": False,
            "temperature": 0.1,
        }
        data = await self._post_json(
            self.media_base_url,
            self.settings.media_api_key,
            "/chat/completions",
            payload,
            timeout=180,
        )
        result = str(data["choices"][0]["message"]["content"]).strip()
        if not result:
            raise ValueError("OCR模型未返回文字")
        return result[:100_000]

    async def video_status(self, task_id: str) -> dict[str, str]:
        if not self.settings.media_configured:
            return {"status": "unavailable", "videoUrl": ""}
        data = await self._get_json(
            self.media_base_url,
            self.settings.media_api_key,
            f"/contents/generations/tasks/{task_id}",
        )
        status = str(data.get("status", "unknown"))
        remote_url = str(data.get("content", {}).get("video_url", ""))
        video_url = remote_url
        if remote_url and status in ("succeeded", "success", "completed"):
            safe_task_id = re.sub(r"[^a-zA-Z0-9_-]", "", task_id)[-80:]
            self.settings.generated_dir.mkdir(parents=True, exist_ok=True)
            video_path = self.settings.generated_dir / f"ai-video-{safe_task_id}.mp4"
            if not video_path.exists():
                async with httpx.AsyncClient(timeout=120) as client:
                    response = await client.get(remote_url)
                    response.raise_for_status()
                video_path.write_bytes(response.content)
            video_url = f"/files/{video_path.name}"
        return {
            "status": status,
            "videoUrl": video_url,
        }

    async def _generate_text(self, prompt: str, slide_count: int) -> CreativeResult:
        system = (
            "你是AI鸿蒙创意工坊创作总监。只返回JSON，不要Markdown。"
            "字段必须包含title,slogan,body,posterDescription,videoScript,slides。"
            f"slides必须恰好{slide_count}项，每项包含index,title,summary。使用简体中文。"
            "title、slogan、body、posterDescription、videoScript、每页title和summary都必须是字符串，"
            "不得把任何一个字段返回为数组或对象。"
            "所有字段禁止使用Emoji、颜文字或装饰性特殊符号，只使用普通中文、英文、数字和标点。"
            "所有字段属于同一个创作项目，不得生成彼此孤立的内容："
            "title、slogan和body定义共享的品牌、受众、卖点与叙事主线；"
            "posterDescription必须继承这些内容与统一视觉风格；"
            "slides必须沿用相同名称、事实、卖点和故事结构；"
            "videoScript必须继续使用同一品牌口号、视觉主体和叙事顺序。"
            "body必须是可直接发布的完整正文，建议160至360个中文字符，"
            "至少包含目标受众洞察、三个具体卖点和明确行动号召，禁止空泛套话。"
            "posterDescription必须是可直接交给生图模型的80至180字视觉提示词，"
            "明确主体、环境、构图、色彩、光线、镜头和负面约束；"
            "除非用户明确要求，画面不得出现文字、标志、水印或界面元素。"
            "每页summary必须包含2至4个具体信息点和一个视觉建议，"
            "不得只写一句泛泛说明。"
            "当用户要求5秒或6秒视频时，videoScript必须覆盖完整秒数，"
            "按时间段写清主体动作、镜头运动、光影变化和收尾画面。"
            "当用户要求60秒演示时，videoScript必须严格覆盖0-60秒，"
            "依次包含AI文案、AI图片、AI PPT、AI视频四个窗口，并写明时间、画面、操作和旁白。"
        )
        payload = {
            "model": self.settings.ai_text_model,
            "messages": [
                {"role": "system", "content": system},
                {"role": "user", "content": prompt},
            ],
            "response_format": {"type": "json_object"},
            "stream": False,
            "temperature": 0.7,
        }
        data = await self._post_json(
            self.text_base_url,
            self.settings.text_api_key,
            "/chat/completions",
            payload,
            timeout=120,
        )
        content = str(data["choices"][0]["message"]["content"]).strip()
        content = re.sub(r"^```(?:json)?\s*|\s*```$", "", content)
        raw_result = json.loads(content)
        for key in ("title", "slogan", "body", "posterDescription", "videoScript"):
            raw_result[key] = normalize_text_field(raw_result.get(key, ""))
        for slide in raw_result.get("slides", []):
            if isinstance(slide, dict):
                slide["title"] = normalize_text_field(slide.get("title", ""))
                slide["summary"] = normalize_text_field(slide.get("summary", ""))
        result = sanitize_result(CreativeResult.model_validate(raw_result))
        if len(result.slides) != slide_count:
            raise ValueError(f"模型未返回完整的{slide_count}页PPT结构")
        return result

    async def _generate_image(self, prompt: str) -> str:
        payload = {
            "model": self.settings.ai_image_model,
            "prompt": prompt,
            "size": "2560x1440",
            "response_format": "url",
            "watermark": False,
        }
        data = await self._post_json(
            self.media_base_url,
            self.settings.media_api_key,
            "/images/generations",
            payload,
            timeout=120,
        )
        remote_url = str(data.get("data", [{}])[0].get("url", ""))
        if not remote_url:
            return ""
        async with httpx.AsyncClient(timeout=60) as client:
            response = await client.get(remote_url)
            response.raise_for_status()
        self.settings.generated_dir.mkdir(parents=True, exist_ok=True)
        image_path = self.settings.generated_dir / f"ai-image-{uuid4().hex[:10]}.png"
        image_path.write_bytes(response.content)
        image_path.with_suffix(".url").write_text(remote_url, encoding="utf-8")
        return f"/files/{image_path.name}"

    async def _create_video(
        self,
        prompt: str,
        image_url: str,
        duration: int,
        ratio: str,
    ) -> str:
        content: list[dict[str, Any]] = [{"type": "text", "text": prompt}]
        resolved_image_url = image_url
        if image_url.startswith("/files/"):
            image_name = Path(image_url).name
            source_url_path = (self.settings.generated_dir / image_name).with_suffix(".url")
            if source_url_path.exists():
                resolved_image_url = source_url_path.read_text(encoding="utf-8").strip()
        if resolved_image_url.startswith(("http://", "https://")):
            content.append({
                "type": "image_url",
                "image_url": {"url": resolved_image_url},
                "role": "first_frame",
            })
        payload = {
            "model": self.settings.ai_video_model,
            "content": content,
            "ratio": ratio,
            "duration": duration,
            "watermark": False,
        }
        data = await self._post_json(
            self.media_base_url,
            self.settings.media_api_key,
            "/contents/generations/tasks",
            payload,
            timeout=90,
        )
        return str(data.get("id", ""))

    async def _post_json(
        self,
        base_url: str,
        api_key: str,
        path: str,
        payload: dict[str, Any],
        timeout: float,
    ) -> dict[str, Any]:
        async with httpx.AsyncClient(timeout=timeout) as client:
            response = await client.post(
                base_url + path,
                headers={
                    "Authorization": f"Bearer {api_key}",
                    "Content-Type": "application/json",
                },
                json=payload,
            )
            if response.is_error:
                try:
                    error_payload = response.json().get("error", {})
                    error_message = str(error_payload.get("message", ""))
                except (ValueError, AttributeError):
                    error_message = response.text
                if error_message:
                    raise RuntimeError(error_message)
            response.raise_for_status()
            return response.json()

    async def _get_json(self, base_url: str, api_key: str, path: str) -> dict[str, Any]:
        async with httpx.AsyncClient(timeout=30) as client:
            response = await client.get(
                base_url + path,
                headers={"Authorization": f"Bearer {api_key}"},
            )
            response.raise_for_status()
            return response.json()
