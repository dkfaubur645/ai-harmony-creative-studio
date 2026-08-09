const AUTO_DEMO = new URLSearchParams(location.search).get("demo") === "1";
const STORAGE_SCHEMA = "web-v2";
const OUTPUT_DEFINITIONS = [
  { id: 0, key: "copy", name: "文案", label: "品牌文案" },
  { id: 1, key: "image", name: "图片", label: "主视觉" },
  { id: 2, key: "ppt", name: "PPT", label: "真实PPTX" },
  { id: 3, key: "video", name: "视频", label: "5秒视频" },
  { id: 4, key: "chat", name: "对话需求", label: "需求澄清" },
  { id: 5, key: "voice", name: "语音脚本", label: "语音合成" },
  { id: 6, key: "music", name: "音乐方案", label: "音乐生成" },
  { id: 7, key: "data", name: "数据分析", label: "数据分析" },
  { id: 8, key: "pdf", name: "PDF处理", label: "PDF处理" },
  { id: 9, key: "excel", name: "Excel处理", label: "Excel处理" },
  { id: 10, key: "mindmap", name: "思维导图", label: "思维导图" },
  { id: 11, key: "rag", name: "知识库RAG", label: "知识库RAG" }
];
const OUTPUT_BY_ID = new Map(OUTPUT_DEFINITIONS.map(item => [item.id, item]));
const OUTPUT_BY_NAME = new Map(OUTPUT_DEFINITIONS.map(item => [item.name, item]));

if (localStorage.getItem("aiStudioStorageSchema") !== STORAGE_SCHEMA) {
  localStorage.removeItem("aiStudioProject");
  localStorage.setItem("aiStudioStorageSchema", STORAGE_SCHEMA);
}

const state = {
  page: "home",
  conversationId: null,
  project: AUTO_DEMO ? null : JSON.parse(localStorage.getItem("aiStudioProject") || "null"),
  works: [],
  filter: "全部",
  pipelineRunning: false,
  demoMode: AUTO_DEMO,
  visibleArtifacts: new Set(),
  agentPlan: null
};

if (state.project && !state.project.artifacts) {
  state.project.artifacts = {};
}

const titles = {
  home: ["创意工作台", "一句话，让灵感成为作品"],
  agent: ["AI Agent 工作台", "规划、调用工具、共享记忆并审校成果"],
  chat: ["AI 对话", "梳理需求并建立共享项目上下文"],
  copy: ["AI 文案", "品牌、营销与脚本"],
  image: ["AI 图片", "海报与视觉方案"],
  ppt: ["AI PPT", "结构、内容与真实 PPTX"],
  video: ["AI 视频", "脚本、分镜与模型任务"],
  works: ["作品库", "统一管理全部创作成果"]
};

const $ = (selector, root = document) => root.querySelector(selector);
const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
const esc = (value = "") => String(value).replace(/[&<>"']/g, c => ({
  "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
}[c]));
const absoluteUrl = value => value && value.startsWith("/") ? location.origin + value : value;

function toast(message) {
  const node = $("#toast");
  node.textContent = message;
  node.classList.add("show");
  clearTimeout(toast.timer);
  toast.timer = setTimeout(() => node.classList.remove("show"), 2600);
}

function navigate(page) {
  state.page = page;
  $$(".page").forEach(node => node.classList.toggle("active", node.id === `page-${page}`));
  $$(".nav").forEach(node => node.classList.toggle("active", node.dataset.page === page));
  $("#pageTitle").textContent = titles[page][0];
  $("#pageSubtitle").textContent = titles[page][1];
  if (page === "works") loadWorks();
  const outputIndex = ["copy", "image", "ppt", "video"].indexOf(page);
  const existing = state.project?.artifacts?.[page];
  if (outputIndex >= 0 && existing && state.visibleArtifacts.has(page)) {
    [renderCopy, renderImage, renderPpt, renderVideo][outputIndex](existing);
  }
  window.scrollTo({ top: 0, behavior: "smooth" });
}

function updateContext() {
  const card = $(".context-card");
  const label = $("#contextLabel");
  card.classList.toggle("connected", Boolean(state.project));
  label.textContent = state.project?.result?.title || state.project?.prompt || "尚未创建项目";
  $("#continueLabel").textContent = state.project?.result?.title || state.project?.prompt || "尚未创建项目";
  if (!state.demoMode) {
    localStorage.setItem("aiStudioProject", JSON.stringify(state.project));
  }
}

function selected(group) {
  return $(`[data-group="${group}"] .selected`)?.textContent.trim() || "";
}

function selectChip(group, label) {
  const buttons = $$(`[data-group="${group}"] button`);
  const target = buttons.find(button => button.textContent.trim() === label);
  if (!target) return;
  buttons.forEach(button => button.classList.toggle("selected", button === target));
}

function syncThemeToInputs(theme) {
  const value = theme.trim();
  if (!value) return;
  $("#pipelinePrompt").value = value;
  $("#copyPrompt").value = value;
  $("#imagePrompt").value = `${value}主视觉海报，主体清晰，构图完整，电影级光影，不要文字、标志和水印`;
  $("#pptPrompt").value = value;
  $("#videoPrompt").value = value;
  if (/奥特曼|光之英雄|光之巨人/i.test(value)) {
    $("#copyAudience").value = "校园学生、教师与家长";
    $("#pptAudience").value = "校园学生、教师与活动组织者";
    selectChip("imageStyle", "特摄感");
    selectChip("imageRatio", "16:9");
    selectChip("pptStyle", "特摄风");
    selectChip("videoStyle", "特摄感");
  }
}

function linkedPrompt(extra) {
  const prior = state.project?.artifacts?.copy || state.project?.result;
  if (!prior) return extra.slice(0, 500);
  const visual = state.project?.artifacts?.image?.posterDescription || prior.posterDescription || "";
  const context = `共享项目：${prior.title}；口号：${prior.slogan}；核心内容：${prior.body}；视觉方向：${visual}。`;
  return `${context}本次任务：${extra}`.slice(0, 500);
}

function selectedAgentOutputs() {
  return $$("[data-agent-output].selected").map(button => Number(button.dataset.agentOutput));
}

function selectAgentOutputIds(ids) {
  const selectedIds = new Set(ids);
  $$("[data-agent-output]").forEach(button => {
    button.classList.toggle("selected", selectedIds.has(Number(button.dataset.agentOutput)));
  });
}

function applyBusinessScenario(button) {
  const goal = button.dataset.businessGoal || "";
  const outputs = (button.dataset.businessOutputs || "")
    .split(",")
    .map(value => Number(value.trim()))
    .filter(value => OUTPUT_BY_ID.has(value));
  $("#agentGoal").value = goal;
  selectAgentOutputIds(outputs.length ? outputs : [0, 1, 2, 3]);
  syncThemeToInputs(goal);
  state.agentPlan = null;
  $("#agentSummary").innerHTML = `
    <div class="empty"><b>智</b><p>已选择“${esc($("b", button)?.textContent || "业务 Agent")}”，点击“先看执行计划”或“启动智能体”。</p></div>`;
  $("#agentSteps").innerHTML = "";
  $("#agentReview").hidden = true;
  navigate("agent");
  toast("已带入业务场景和工具组合");
}

function renderAgentPlan(plan) {
  state.agentPlan = plan;
  const sources = (plan.knowledgeSources || []).length
    ? plan.knowledgeSources.map(source => `<span>${esc(source)}</span>`).join("")
    : "<span>当前任务未命中知识库，使用通用创作能力</span>";
  $("#agentSummary").innerHTML = `
    <span class="eyebrow">AGENT PLAN</span>
    <h3>${esc(plan.goal)}</h3>
    <div class="agent-meta"><div><small>目标受众</small><b>${esc(plan.audience)}</b></div><div><small>创作策略</small><b>${esc(plan.strategy)}</b></div></div>
    <div class="agent-sources"><small>知识来源</small>${sources}</div>`;
  $("#agentSteps").innerHTML = (plan.steps || []).map(step => `
    <li data-agent-step="${step.id}">
      <i>${step.id}</i>
      <span><b>${esc(step.name)}</b><small>${esc(step.agent)} · ${esc(step.tool)}</small><p>${esc(step.objective)}</p></span>
      <em>已规划</em>
    </li>`).join("");
  $("#agentReview").hidden = true;
}

async function requestAgentPlan(silent = false) {
  const goal = $("#agentGoal").value.trim();
  const outputs = selectedAgentOutputs();
  if (!goal) throw new Error("请先填写智能体目标");
  if (!outputs.length) throw new Error("请至少选择一种交付成果");
  const payload = await api("/api/agent/plan", {
    method: "POST",
    body: JSON.stringify({
      goal,
      requested_outputs: outputs,
      use_knowledge: $("#agentKnowledge").checked
    })
  });
  renderAgentPlan(payload.plan);
  if (!silent) toast("智能体执行计划已生成");
  return payload.plan;
}

async function planAgent() {
  const button = $("#planAgent");
  const original = button.textContent;
  button.disabled = true;
  button.textContent = "正在规划…";
  try {
    await requestAgentPlan();
  } catch (error) {
    toast(error.message);
  } finally {
    button.disabled = false;
    button.textContent = original;
  }
}

function setAgentSteps(status, text) {
  $$("#agentSteps li").forEach(item => {
    item.classList.remove("running", "done", "error");
    if (status) item.classList.add(status);
    $("em", item).textContent = text;
  });
}

async function runAgent() {
  if (state.pipelineRunning) return;
  const button = $("#runAgent");
  const goal = $("#agentGoal").value.trim();
  state.pipelineRunning = true;
  state.demoMode = false;
  state.visibleArtifacts.clear();
  button.classList.add("loading");
  button.textContent = "智能体执行中…";
  try {
    const outputs = selectedAgentOutputs();
    const cachedOutputs = state.agentPlan?.outputs || [];
    const canReusePlan = state.agentPlan?.goal === goal
      && outputs.length === cachedOutputs.length
      && outputs.every(output => cachedOutputs.includes(output));
    const plan = canReusePlan ? state.agentPlan : await requestAgentPlan(true);
    setAgentSteps("running", "执行中");
    const payload = await api("/api/agent/run", {
      method: "POST",
      body: JSON.stringify({
        goal,
        requested_outputs: outputs,
        use_knowledge: $("#agentKnowledge").checked,
        plan,
        save_outputs: false
      })
    });
    const result = payload.result;
    const artifacts = {};
    payload.plan.outputs.forEach(output => {
      const definition = OUTPUT_BY_ID.get(output);
      if (definition) {
        artifacts[definition.key] = result;
        state.visibleArtifacts.add(definition.key);
      }
    });
    state.project = { prompt: goal, result, artifacts, agentRunId: payload.runId, plan: payload.plan };
    updateContext();
    setAgentSteps("done", "已完成");
    $("#agentReview").hidden = false;
    $("#agentReview").innerHTML = `
      <span class="score">${payload.review.score}</span>
      <div><small>质量审校</small><b>${esc(payload.review.summary)}</b><p>${payload.review.passed ? "结构、上下文和交付内容检查通过。" : esc((payload.review.issues || []).join("；"))}</p></div>
      <button class="ghost" data-page="works">查看作品</button>`;
    for (const output of payload.plan.outputs) {
      const definition = OUTPUT_BY_ID.get(output);
      if (definition && (output !== 3 || !result.videoTaskId)) {
        await saveWork(definition.name, true);
      }
    }
    if (payload.plan.outputs.includes(3) && result.videoTaskId) {
      const completed = await pollVideoTask(result.videoTaskId, result, status => {
        const videoStep = $$("#agentSteps li").find(item => /视频/.test(item.textContent));
        if (videoStep) {
          videoStep.classList.remove("done");
          videoStep.classList.add("running");
          $("em", videoStep).textContent = status;
        }
      });
      state.project.artifacts.video = completed;
      await saveWork("视频", true);
      setAgentSteps("done", "已完成");
    }
    refreshHomeStats();
    toast("智能体已完成规划、工具调用、审校和成果保存");
  } catch (error) {
    setAgentSteps("error", "执行失败");
    $("#agentReview").hidden = false;
    $("#agentReview").innerHTML = `<div><small>执行异常</small><b>${esc(error.message)}</b><p>已完成的中间成果会保留，可直接重试。</p></div>`;
    toast(error.message);
  } finally {
    state.pipelineRunning = false;
    button.classList.remove("loading");
    button.textContent = "启动智能体";
  }
}

function mergeResult(next, prompt, artifactKey = "") {
  const previous = state.project?.result || {};
  const artifacts = { ...(state.project?.artifacts || {}) };
  if (artifactKey) {
    artifacts[artifactKey] = next;
    state.visibleArtifacts.add(artifactKey);
  }
  state.project = {
    prompt: state.project?.prompt || prompt,
    result: {
      ...previous,
      ...next,
      posterUrl: next.posterUrl || previous.posterUrl || "",
      pptUrl: next.pptUrl || previous.pptUrl || "",
      videoUrl: next.videoUrl || previous.videoUrl || "",
      videoTaskId: next.videoTaskId || previous.videoTaskId || "",
      videoStatus: next.videoStatus || previous.videoStatus || ""
    },
    artifacts
  };
  updateContext();
}

function artifactForType(type) {
  const key = OUTPUT_BY_NAME.get(type)?.key;
  return state.project?.artifacts?.[key] || state.project?.result || null;
}

async function api(path, options = {}) {
  const response = await fetch(path, {
    headers: { "Content-Type": "application/json", ...(options.headers || {}) },
    ...options
  });
  const payload = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(payload.detail || `请求失败：${response.status}`);
  return payload;
}

async function checkServer() {
  try {
    const health = await api("/health");
    $(".server-status").classList.add("online");
    $("#serverText").textContent = health.configured ? "模型在线" : "离线演示";
  } catch {
    $(".server-status").classList.remove("online");
    $("#serverText").textContent = "服务未启动";
  }
}

function renderCopy(result) {
  $("#copyResult").innerHTML = `
    <span class="eyebrow">生成结果</span>
    <h3>${esc(result.title)}</h3>
    <p class="slogan">${esc(result.slogan)}</p>
    <p class="body">${esc(result.body)}</p>
    <div class="result-actions"><button class="ghost copy-text">复制文案</button><button class="primary save-work" data-type="文案">保存作品</button></div>`;
  $(".copy-text").onclick = async () => {
    await navigator.clipboard.writeText(`${result.title}\n${result.slogan}\n\n${result.body}`);
    toast("文案已复制");
  };
  wireSave();
}

function renderImage(result) {
  const url = absoluteUrl(result.posterUrl);
  $("#imageResult").innerHTML = url ? `
    <span class="eyebrow">生成结果</span>
    <img class="result-image" src="${esc(url)}" alt="AI生成图片">
    <p class="body">${esc(result.posterDescription)}</p>
    <div class="result-actions"><a class="ghost" href="${esc(url)}" download>下载图片</a><button class="primary save-work" data-type="图片">保存作品</button></div>` :
    `<div class="empty"><b>!</b><p>图片模型未返回图片，请检查额度和模型配置。</p></div>`;
  wireSave();
}

function renderPpt(result) {
  const slides = (result.slides || []).map(slide => `
    <div class="slide-row"><b>${String(slide.index).padStart(2, "0")}</b><span><strong>${esc(slide.title)}</strong><small>${esc(slide.summary)}</small></span></div>`).join("");
  const url = absoluteUrl(result.pptUrl);
  $("#pptResult").innerHTML = `
    <span class="eyebrow">PPT 预览 · ${(result.slides || []).length}页</span>
    <h3>${esc(result.title)}</h3>
    <div class="slides">${slides}</div>
    <div class="result-actions">${url ? `<a class="primary" href="${esc(url)}">下载 PPTX</a>` : ""}<button class="ghost save-work" data-type="PPT">保存作品</button></div>`;
  wireSave();
}

function renderVideo(result) {
  const ready = result.videoStatus === "storyboard_ready";
  const pending = ["queued", "running", "processing", "pending"].includes(result.videoStatus);
  const videoUrl = absoluteUrl(result.videoUrl);
  $("#videoResult").innerHTML = `
    <span class="eyebrow">${ready ? "60秒流程已就绪" : `任务状态 · ${esc(result.videoStatus || "脚本完成")}`}</span>
    <h3>${esc(result.title)}</h3>
    ${videoUrl ? `<video class="result-image" controls src="${esc(videoUrl)}"></video>` : ""}
    ${pending ? `<div class="video-progress"><b>火山引擎正在生成 5 秒视频</b><i></i><span>请保持页面打开，完成后会自动显示 MP4。</span></div>` : ""}
    <p class="script">${esc(result.videoScript)}</p>
    <div class="result-actions">
      ${videoUrl ? `<a class="primary" href="${esc(videoUrl)}">下载 MP4</a>` : ""}
      ${pending && result.videoTaskId ? `<button class="ghost poll-video">继续查询</button>` : ""}
      <button class="ghost save-work" data-type="视频">保存作品</button>
    </div>`;
  wireSave();
  const pollButton = $(".poll-video");
  if (pollButton) {
    pollButton.onclick = async () => {
      pollButton.disabled = true;
      pollButton.textContent = "查询中…";
      try {
        const completed = await pollVideoTask(result.videoTaskId, result);
        if (completed.videoUrl) toast("视频生成完成");
      } catch (error) {
        toast(error.message);
      }
    };
  }
}

function wireSave() {
  $$(".save-work").forEach(button => button.onclick = () => saveWork(button.dataset.type));
}

async function saveWork(type, silent = false) {
  const result = artifactForType(type);
  if (!result) {
    if (!silent) toast("请先生成内容");
    return false;
  }
  const url = type === "图片" ? result.posterUrl : type === "PPT" ? result.pptUrl : type === "视频" ? result.videoUrl : "";
  try {
    await api("/api/works", {
      method: "POST",
      body: JSON.stringify({
        creation_type: type,
        title: result.title || "未命名作品",
        prompt: state.project.prompt || "",
        content: result,
        content_url: url || ""
      })
    });
    if (!silent) toast("已保存到作品库");
    refreshHomeStats();
    return true;
  } catch (error) {
    if (!silent) toast(error.message);
    return false;
  }
}

const wait = milliseconds => new Promise(resolve => setTimeout(resolve, milliseconds));

async function pollVideoTask(taskId, seedResult, onStatus = () => {}) {
  const result = { ...seedResult };
  let transientFailures = 0;
  for (let attempt = 0; attempt < 60; attempt += 1) {
    let payload;
    try {
      payload = await api(`/api/video/status?id=${encodeURIComponent(taskId)}`);
      transientFailures = 0;
    } catch (error) {
      transientFailures += 1;
      if (transientFailures >= 3) throw error;
      onStatus("网络波动，正在重试");
      await wait(4000);
      continue;
    }
    result.videoStatus = payload.status || result.videoStatus;
    result.videoUrl = payload.videoUrl || result.videoUrl || "";
    mergeResult(result, state.project?.prompt || result.title, "video");
    renderVideo(result);
    onStatus(result.videoStatus);
    if (result.videoUrl || ["succeeded", "success", "completed"].includes(result.videoStatus)) {
      return result;
    }
    if (["failed", "error", "cancelled", "canceled"].includes(result.videoStatus)) {
      throw new Error(`视频生成失败：${result.videoStatus}`);
    }
    await wait(4000);
  }
  throw new Error("视频仍在生成，可稍后在视频窗口继续查询");
}

async function generate(output, button) {
  const configs = {
    0: () => {
      const prompt = $("#copyPrompt").value.trim();
      return [prompt, `${prompt}；目标受众：${$("#copyAudience").value}；风格：${selected("copyStyle")}；篇幅：${selected("copyLength")}`];
    },
    1: () => {
      const prompt = $("#imagePrompt").value.trim();
      return [prompt, `${prompt}；风格：${selected("imageStyle")}；比例：${selected("imageRatio")}`];
    },
    2: () => {
      const prompt = $("#pptPrompt").value.trim();
      const template = $(".ppt-templates .selected")?.dataset.pptTemplate || "深空科技";
      const color = $(".palette .selected")?.getAttribute("aria-label") || "蓝紫";
      return [prompt, `${prompt}；场景：${$("#pptScene").value}；目标观众：${$("#pptAudience").value}；${selected("pptPages")}；${selected("pptStyle")}；模板：${template}；配色：${color}`];
    },
    3: () => {
      const prompt = $("#videoPrompt").value.trim();
      const duration = selected("videoDuration");
      const fourWindows = duration.startsWith("60") ? "；必须依次展示AI文案、AI图片、AI PPT、AI视频四个窗口，每段写明时间、画面、操作和旁白，最后回到作品库" : "";
      return [prompt, `${prompt}；${duration}；${selected("videoStyle")}；${selected("videoRatio")}${fourWindows}`];
    }
  };
  const [basePrompt, instruction] = configs[output]();
  if (!basePrompt) return toast("请先填写创作主题");
  const original = button.textContent;
  button.textContent = "AI 正在创作…";
  button.classList.add("loading");
  try {
    const payload = await api("/api/create", {
      method: "POST",
      body: JSON.stringify({
        prompt: linkedPrompt(instruction),
        outputs: [output],
        referenceImageUrl: output === 3 ? (state.project?.result?.posterUrl || "") : ""
      })
    });
    const artifactKey = ["copy", "image", "ppt", "video"][output];
    mergeResult(payload.result, basePrompt, artifactKey);
    [renderCopy, renderImage, renderPpt, renderVideo][output](payload.result);
    if (output === 3 && payload.result.videoTaskId) {
      button.textContent = "视频生成中…";
      await pollVideoTask(payload.result.videoTaskId, payload.result);
    }
    toast(output === 3 && payload.result.videoTaskId ? "视频生成完成" : "生成完成");
  } catch (error) {
    toast(error.message);
  } finally {
    button.textContent = original;
    button.classList.remove("loading");
  }
}

function updatePipelineStage(stage, status, message) {
  const item = $(`[data-stage="${stage}"]`, $("#pipelineSteps"));
  if (!item) return;
  item.classList.remove("running", "done", "error");
  if (status) item.classList.add(status);
  $("small", item).textContent = message;
}

function renderPipelineSummary() {
  const result = $("#pipelineResult");
  const artifacts = state.project?.artifacts || {};
  const imageUrl = absoluteUrl(artifacts.image?.posterUrl || "");
  const pptUrl = absoluteUrl(artifacts.ppt?.pptUrl || "");
  const videoUrl = absoluteUrl(artifacts.video?.videoUrl || "");
  result.hidden = false;
  result.innerHTML = `
    <b>四个流程已完成，成果已保存到作品库。</b>
    <a href="#" data-page="copy">查看文案</a>
    ${imageUrl ? `<a href="${esc(imageUrl)}">打开图片</a>` : ""}
    ${pptUrl ? `<a href="${esc(pptUrl)}">下载 PPTX</a>` : ""}
    ${videoUrl ? `<a href="${esc(videoUrl)}">播放视频</a>` : ""}
    <a href="#" data-page="works">进入作品库</a>`;
}

function restorePipelineProgress() {
  const artifacts = state.project?.artifacts || {};
  const stages = [
    ["copy", "已生成"],
    ["image", "已生成"],
    ["ppt", "已生成"],
    ["video", artifacts.video?.videoUrl ? "MP4 已完成" : "任务已创建"]
  ];
  stages.forEach(([key, message]) => {
    if (artifacts[key]) updatePipelineStage(key, "done", message);
  });
  if (artifacts.copy && artifacts.image && artifacts.ppt && artifacts.video?.videoUrl) {
    renderPipelineSummary();
  }
}

function ultramanDemoProject() {
  const slides = [
    { index: 1, title: "光之英雄守护校园", summary: "活动主题、核心口号与校园夜空主视觉", imageUrl: "/files/demo-ultraman.png" },
    { index: 2, title: "为什么需要英雄精神", summary: "用勇气、责任与互助回应校园成长需求", imageUrl: "/files/demo-ultraman.png" },
    { index: 3, title: "四大主题互动", summary: "光之打卡、勇气挑战、守护宣言与公益行动", imageUrl: "/files/demo-ultraman.png" },
    { index: 4, title: "线上线下传播", summary: "海报、短视频、校园活动与社交媒体联动", imageUrl: "/files/demo-ultraman.png" },
    { index: 5, title: "让每个人成为光", summary: "以校园公益成果和行动号召完成收尾", imageUrl: "/files/demo-ultraman.png" }
  ];
  const base = {
    title: "奥特曼光之英雄守护校园主题活动",
    slogan: "心中有光，勇敢成长",
    body: "以光之英雄为创意核心，面向校园学生发起勇气、责任与互助主题活动。通过主题海报、校园互动、五页活动提案和五秒特摄短片，让每位同学发现自己的力量，并把善意转化为真实行动。",
    posterDescription: "星空下的校园操场，光之英雄举起蓝白能量光束，学生围绕在身边，电影特摄质感。",
    videoScript: "0-2秒星空校园亮起能量光；2-4秒光之英雄举手守护学生；4-5秒镜头推进，以心中有光、勇敢成长的情绪收尾。",
    slides,
    posterUrl: "/files/demo-ultraman.png",
    pptUrl: "",
    videoTaskId: "",
    videoStatus: "",
    videoUrl: ""
  };
  return {
    prompt: "奥特曼光之英雄守护校园主题活动，非商业粉丝创意展示",
    result: {
      ...base,
      pptUrl: "/files/demo-ultraman.pptx",
      videoStatus: "succeeded",
      videoUrl: "/files/demo-ultraman.mp4"
    },
    artifacts: {
      copy: { ...base, posterUrl: "" },
      image: { ...base },
      ppt: { ...base, pptUrl: "/files/demo-ultraman.pptx" },
      video: { ...base, videoStatus: "succeeded", videoUrl: "/files/demo-ultraman.mp4" }
    }
  };
}

async function runDemo() {
  if (state.pipelineRunning) return;
  state.pipelineRunning = true;
  state.demoMode = true;
  state.visibleArtifacts.clear();
  const button = $("#runDemo");
  const badge = $("#demoBadge");
  button.classList.add("loading");
  state.project = ultramanDemoProject();
  updateContext();
  navigate("home");
  ["copy", "image", "ppt", "video"].forEach(stage => updatePipelineStage(stage, "", "等待展示"));
  const demoStages = [
    ["copy", "文案", renderCopy, 5000],
    ["image", "图片", renderImage, 6000],
    ["ppt", "PPT", renderPpt, 7000],
    ["video", "视频", renderVideo, 7000]
  ];
  try {
    for (let index = 0; index < demoStages.length; index += 1) {
      const [key, label, renderer, duration] = demoStages[index];
      updatePipelineStage(key, "running", "正在展示");
      state.visibleArtifacts.add(key);
      badge.hidden = false;
      badge.textContent = `现场演示 ${index + 1}/4 · AI ${label}`;
      navigate(key);
      renderer(state.project.artifacts[key]);
      if (key === "video") {
        const video = $("#videoResult video");
        if (video) {
          video.muted = true;
          video.play().catch(() => {});
        }
      }
      await wait(duration);
      updatePipelineStage(key, "done", "展示完成");
    }
    badge.textContent = "四个窗口已跑通 · 正在进入作品库";
    navigate("works");
    await wait(2500);
    toast("现场演示完成：文案、图片、PPT、视频四个窗口已跑通");
  } finally {
    badge.hidden = true;
    state.pipelineRunning = false;
    button.classList.remove("loading");
  }
}

async function runPipeline() {
  if (state.pipelineRunning) return;
  const theme = $("#pipelinePrompt").value.trim();
  if (!theme) return toast("请先填写项目主题");
  state.demoMode = false;
  state.visibleArtifacts.clear();
  syncThemeToInputs(theme);
  const button = $("#runPipeline");
  state.pipelineRunning = true;
  button.classList.add("loading");
  button.textContent = "正在执行…";
  $("#pipelineResult").hidden = true;
  ["copy", "image", "ppt", "video"].forEach(stage => updatePipelineStage(stage, "", "等待开始"));
  state.project = { prompt: theme, result: null, artifacts: {} };
  updateContext();

  const stages = [
    {
      key: "copy", type: "文案", output: 0,
      instruction: `围绕“${theme}”生成一套可直接使用的品牌营销文案，明确目标受众、核心卖点、标题、口号和正文。`
    },
    {
      key: "image", type: "图片", output: 1,
      instruction: `围绕“${theme}”生成一张16:9高级商业主视觉，不要在图片里生成文字，视觉必须延续上一阶段文案。`
    },
    {
      key: "ppt", type: "PPT", output: 2,
      instruction: `围绕“${theme}”生成5页图文结合的科技风PPT，依次包含封面、需求洞察、创意方案、传播执行和总结，沿用已有文案与主视觉。`
    },
    {
      key: "video", type: "视频", output: 3,
      instruction: `围绕“${theme}”生成5秒16:9科技感宣传视频，延续已有文案、主视觉和PPT叙事。`
    }
  ];

  try {
    for (const stage of stages) {
      updatePipelineStage(stage.key, "running", stage.key === "video" ? "提交并等待 MP4" : "模型正在生成");
      const protectedHeroVideo = stage.key === "video" && /奥特曼|ultraman/i.test(theme);
      const stagePrompt = protectedHeroVideo
        ? "原创光之巨人守护校园主题，生成5秒16:9电影特摄感视频；英雄造型必须原创，不使用任何官方角色外观、名称、标志或商标；延续勇气、责任与互助的校园公益主题。"
        : linkedPrompt(stage.instruction);
      const payload = await api("/api/create", {
        method: "POST",
        body: JSON.stringify({
          prompt: stagePrompt,
          outputs: [stage.output],
          referenceImageUrl: stage.key === "ppt" || (stage.key === "video" && !protectedHeroVideo)
            ? (state.project?.artifacts?.image?.posterUrl || "")
            : ""
        })
      });
      mergeResult(payload.result, theme, stage.key);
      [renderCopy, renderImage, renderPpt, renderVideo][stage.output](payload.result);
      if (stage.key === "video" && payload.result.videoTaskId) {
        await pollVideoTask(payload.result.videoTaskId, payload.result, status => {
          updatePipelineStage("video", "running", `生成状态：${status}`);
        });
      }
      await saveWork(stage.type, true);
      updatePipelineStage(stage.key, "done", stage.key === "video" ? "MP4 已完成" : "已生成并保存");
    }
    renderPipelineSummary();
    toast("文案、图片、PPT、视频四个流程全部完成");
  } catch (error) {
    const running = $(".pipeline-steps li.running");
    if (running) {
      running.classList.remove("running");
      running.classList.add("error");
      $("small", running).textContent = error.message;
    }
    toast(error.message);
  } finally {
    state.pipelineRunning = false;
    button.classList.remove("loading");
    button.textContent = "再次运行四个流程";
  }
}

async function sendChat(message) {
  const messages = $("#messages");
  messages.insertAdjacentHTML("beforeend", `<article class="message user"><small>你</small><p>${esc(message)}</p></article>`);
  const waiting = document.createElement("article");
  waiting.className = "message assistant";
  waiting.innerHTML = "<small>AI 助手</small><p>正在思考…</p>";
  messages.append(waiting);
  messages.scrollTop = messages.scrollHeight;
  try {
    const payload = await api("/api/chat", {
      method: "POST",
      body: JSON.stringify({
        message,
        conversation_id: state.conversationId,
        use_knowledge: $("#useKnowledge").checked
      })
    });
    state.conversationId = payload.conversationId;
    waiting.innerHTML = `<small>AI 助手</small><p>${esc(payload.answer)}</p>`;
    if (!state.project) {
      state.project = { prompt: message, result: null };
      updateContext();
    }
  } catch (error) {
    waiting.innerHTML = `<small>请求失败</small><p>${esc(error.message)}</p>`;
  }
  messages.scrollTop = messages.scrollHeight;
}

async function loadWorks() {
  const grid = $("#worksGrid");
  grid.innerHTML = `<div class="empty"><p>正在读取作品…</p></div>`;
  try {
    state.works = await api("/api/works");
    renderWorks();
  } catch (error) {
    grid.innerHTML = `<div class="empty"><p>${esc(error.message)}</p></div>`;
  }
}

async function refreshHomeStats() {
  try {
    const works = await api("/api/works");
    $("#homeWorkCount").textContent = String(works.length);
  } catch {
    $("#homeWorkCount").textContent = "—";
  }
}

function renderWorks() {
  const rows = state.filter === "全部" ? state.works : state.works.filter(item => item.type.includes(state.filter));
  $("#worksGrid").innerHTML = rows.length ? rows.map(item => `
    <article class="work-card">
      ${workMedia(item)}
      <span class="type">${esc(item.type)}</span>
      <h4>${esc(item.title)}</h4>
      <p>${esc(workDescription(item)).slice(0, 220)}</p>
      <div class="work-actions">
        <button class="open-work" data-work-id="${esc(String(item.id))}">打开成果</button>
        ${item.url ? `<a href="${esc(absoluteUrl(item.url))}">下载文件</a>` : ""}
        <button class="danger delete-work" data-work-id="${esc(String(item.id))}">删除</button>
      </div>
    </article>`).join("") : `<div class="empty"><p>当前分类暂无作品。</p></div>`;
  $$(".open-work").forEach(button => button.onclick = () => openWork(button.dataset.workId));
  $$(".delete-work").forEach(button => button.onclick = () => deleteWork(Number(button.dataset.workId)));
}

function workPreviewUrl(item) {
  const content = item.content || {};
  return content.posterUrl
    || (content.slides || []).find(slide => slide.imageUrl)?.imageUrl
    || (/奥特曼|光之英雄|光之巨人/i.test(item.title || "") ? "/files/demo-ultraman.png" : "");
}

function workDescription(item) {
  const content = item.content || {};
  if (item.type.includes("文案")) return content.body || content.slogan || item.prompt;
  if (item.type.includes("图片")) return content.posterDescription || content.slogan || item.prompt;
  if (item.type.includes("PPT")) {
    const count = (content.slides || []).length;
    return count ? `${count}页图文演示 · ${content.slogan || item.prompt}` : `图文演示 · ${content.slogan || item.prompt}`;
  }
  if (item.type.includes("视频")) return content.videoScript || content.slogan || item.prompt;
  if (item.type.includes("对话")) return `已整理需求：${item.prompt || content.body || item.title}`;
  if (item.type.includes("语音")) return content.videoScript || "已生成口播文稿、语气、停顿和配音建议。";
  if (item.type.includes("音乐")) return content.posterDescription || "已生成背景音乐风格、节奏、情绪和使用建议。";
  if (item.type.includes("数据")) return "已生成指标体系、分析维度、图表建议和结论框架。";
  if (item.type.includes("PDF")) return "已规划PDF摘要、重点提取、问答和知识库入库流程。";
  if (item.type.includes("Excel")) return "已规划表格清洗、公式检查、图表和经营结论。";
  if (item.type.includes("思维导图")) return "已生成主题分支、关键节点、行动项和验收节点。";
  if (item.type.includes("知识库")) return "已生成资料检索、来源引用和RAG问答方案。";
  return item.prompt || content.body || content.slogan || "AI Agent 结构化成果";
}

function workMedia(item) {
  const preview = absoluteUrl(workPreviewUrl(item));
  const url = absoluteUrl(item.url || "");
  if (item.type.includes("视频") && url) {
    return `<video class="work-thumb" muted preload="metadata" ${preview ? `poster="${esc(preview)}"` : ""} src="${esc(url)}"></video>`;
  }
  if (preview) return `<img class="work-thumb" src="${esc(preview)}" alt="${esc(item.title)}">`;
  const label = item.type.includes("PPT") ? "PPT"
    : item.type.includes("文案") ? "文"
      : item.type.includes("语音") ? "声"
        : item.type.includes("音乐") ? "乐"
          : item.type.includes("数据") ? "数"
            : item.type.includes("PDF") ? "PDF"
              : item.type.includes("Excel") ? "XLS"
                : item.type.includes("思维导图") ? "图谱"
                  : item.type.includes("知识库") ? "库"
                    : item.type.includes("对话") ? "聊" : "AI";
  return `<div class="work-placeholder"><b>${label}</b><span>${esc(item.type)}成果</span></div>`;
}

function definitionFromWork(item) {
  return OUTPUT_DEFINITIONS.find(definition =>
    item.type.includes(definition.name) || item.type.includes(definition.label)
  ) || OUTPUT_DEFINITIONS[0];
}

function openWork(id) {
  const item = state.works.find(work => String(work.id) === String(id));
  if (!item) return toast("作品不存在");
  const definition = definitionFromWork(item);
  const content = item.content || item.result || {};
  state.project = {
    prompt: item.prompt || item.title,
    result: content,
    artifacts: { [definition.key]: content }
  };
  state.visibleArtifacts.add(definition.key);
  updateContext();
  if (definition.key === "copy") {
    navigate("copy");
    renderCopy(content);
  } else if (definition.key === "image") {
    navigate("image");
    renderImage(content);
  } else if (definition.key === "ppt") {
    navigate("ppt");
    renderPpt(content);
  } else if (definition.key === "video") {
    navigate("video");
    renderVideo(content);
  } else {
    $("#agentGoal").value = item.prompt || item.title;
    selectAgentOutputIds([definition.id]);
    renderAgentPlan({
      goal: item.prompt || item.title,
      audience: "学生、教师、创业团队和小微企业",
      strategy: "这是扩展 Agent 成果，可继续进入智能体补全文案、图片、PPT或视频。",
      outputs: [definition.id],
      steps: [{
        id: 1,
        name: definition.label,
        agent: definition.name + "Agent",
        tool: "结构化成果查看",
        objective: workDescription(item),
        dependsOn: []
      }],
      knowledgeSources: []
    });
    navigate("agent");
  }
  toast("已打开作品并恢复共享上下文");
}

async function deleteWork(id) {
  if (!window.confirm("确定删除这个作品吗？删除后无法恢复。")) return;
  try {
    await api(`/api/works/${id}`, { method: "DELETE" });
    state.works = state.works.filter(item => item.id !== id);
    renderWorks();
    refreshHomeStats();
    toast("作品已删除");
  } catch (error) {
    toast(error.message);
  }
}

document.addEventListener("click", event => {
  const businessButton = event.target.closest("[data-business-goal]");
  if (businessButton) {
    event.preventDefault();
    applyBusinessScenario(businessButton);
    return;
  }
  const pageButton = event.target.closest("[data-page]");
  if (pageButton) {
    event.preventDefault();
    navigate(pageButton.dataset.page);
  }
  const chip = event.target.closest(".chips button");
  if (chip) {
    $$(".chips button", chip.parentElement).forEach(node => node.classList.remove("selected"));
    chip.classList.add("selected");
  }
});

$$(".generate").forEach(button => button.addEventListener("click", () => generate(Number(button.dataset.output), button)));
$$(".ppt-templates button").forEach(button => button.onclick = () => {
  $$(".ppt-templates button").forEach(node => node.classList.remove("selected"));
  button.classList.add("selected");
});
$$(".palette button").forEach(button => button.onclick = () => {
  $$(".palette button").forEach(node => node.classList.remove("selected"));
  button.classList.add("selected");
});
$$(".template-card").forEach(button => button.onclick = () => {
  $("#chatInput").value = button.dataset.template;
  navigate("chat");
  $("#chatInput").focus();
});
$$("[data-pipeline-template]").forEach(button => button.onclick = () => {
  syncThemeToInputs(button.dataset.pipelineTemplate);
  $("#pipelinePrompt").focus();
  toast(`已切换为“${button.textContent.trim()}”题材`);
});
$("#heroPromptForm").onsubmit = event => {
  event.preventDefault();
  const message = $("#heroPromptInput").value.trim();
  if (!message) return toast("先描述你想完成的作品");
  syncThemeToInputs(message);
  $("#chatInput").value = message;
  navigate("chat");
  $("#chatInput").focus();
};
$$(".suggestions button").forEach(button => button.onclick = () => {
  $("#chatInput").value = button.textContent.trim();
  $("#chatInput").focus();
});
$("#chatForm").onsubmit = event => {
  event.preventDefault();
  const input = $("#chatInput");
  const message = input.value.trim();
  if (!message) return;
  input.value = "";
  sendChat(message);
};
$("#clearContext").onclick = () => {
  state.project = null;
  state.visibleArtifacts.clear();
  updateContext();
  toast("共享项目上下文已清空");
};
$("#refreshWorks").onclick = loadWorks;
$("#runPipeline").onclick = runPipeline;
$("#runDemo").onclick = runDemo;
$("#planAgent").onclick = planAgent;
$("#runAgent").onclick = runAgent;
$$("[data-agent-output]").forEach(button => button.onclick = () => button.classList.toggle("selected"));
$$(".filter-row button").forEach(button => button.onclick = () => {
  $$(".filter-row button").forEach(node => node.classList.remove("selected"));
  button.classList.add("selected");
  state.filter = button.dataset.filter;
  renderWorks();
});

updateContext();
checkServer();
refreshHomeStats();
if (AUTO_DEMO) {
  setTimeout(runDemo, 1200);
}
