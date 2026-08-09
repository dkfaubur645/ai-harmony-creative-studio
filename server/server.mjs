import http from 'node:http';
import { createReadStream, existsSync, mkdirSync } from 'node:fs';
import { randomUUID } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pptxgen from 'pptxgenjs';

const port = Number(process.env.PORT || 8787);
const deepSeekApiKey = process.env.DEEPSEEK_API_KEY || '';
const arkApiKey = process.env.ARK_API_KEY || '';
const provider = process.env.AI_PROVIDER === 'volcengine' ? 'volcengine' : 'deepseek';
const apiKey = provider === 'volcengine' ? arkApiKey : deepSeekApiKey;
const model = provider === 'volcengine'
  ? (process.env.ARK_TEXT_MODEL || 'doubao-seed-2-0-lite-260215')
  : (process.env.DEEPSEEK_MODEL || 'deepseek-v4-flash');
const chatUrl = provider === 'volcengine'
  ? 'https://ark.cn-beijing.volces.com/api/v3/chat/completions'
  : 'https://api.deepseek.com/chat/completions';
const arkBaseUrl = 'https://ark.cn-beijing.volces.com/api/v3';
const arkImageModel = process.env.ARK_IMAGE_MODEL || 'doubao-seedream-5-0-lite-260128';
const arkVideoModel = process.env.ARK_VIDEO_MODEL || 'doubao-seedance-2-0-fast-260128';
const currentDir = path.dirname(fileURLToPath(import.meta.url));
const outputDir = path.join(currentDir, 'generated');
mkdirSync(outputDir, { recursive: true });

function send(response, status, body) {
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*'
  });
  response.end(JSON.stringify(body));
}

function readBody(request) {
  return new Promise((resolve, reject) => {
    let raw = '';
    request.on('data', chunk => {
      raw += chunk;
      if (raw.length > 20000) {
        reject(new Error('请求内容过长'));
        request.destroy();
      }
    });
    request.on('end', () => resolve(raw));
    request.on('error', reject);
  });
}

function parseModelJson(content) {
  const normalized = String(content || '')
    .trim()
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '');
  return JSON.parse(normalized);
}

function requestedSlideCount(text, fallback = 12) {
  const match = String(text || '').match(/(\d{1,2})\s*页/);
  if (!match) {
    return fallback;
  }
  const count = Number(match[1]);
  return count >= 5 && count <= 30 ? count : fallback;
}

function systemPrompt(slideCount = 12) {
  return `你是AI鸿蒙创意工坊的创作总监。只返回JSON，不要Markdown。
JSON结构必须为：
{"title":"标题","slogan":"口号","body":"完整创意文案","posterDescription":"海报视觉描述","videoScript":"30秒视频分镜与口播脚本","slides":[{"index":1,"title":"页面标题","summary":"页面摘要"}]}
slides必须恰好${slideCount}项，index从1到${slideCount}。所有内容使用简体中文。`;
}

function pptConversationPrompt() {
  return `你是专业PPT策划顾问，正在通过对话收集演示文稿需求。
你需要确认：主题、使用场景、目标受众、页数、视觉风格。
每次只追问最关键的一个缺失信息，不要重复询问已经明确的内容。
如果用户没有指定页数，建议12页；用户可以直接接受。
只返回JSON：{"reply":"给用户的简短回复","ready":false}
当五项信息已经足够时，ready设为true，并在reply中总结需求、请用户点击生成PPT。
所有内容使用简体中文，不要返回Markdown。`;
}

async function requestModel(messages, temperature = 0.5) {
  const upstream = await fetch(chatUrl, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${apiKey}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      model,
      messages,
      response_format: { type: 'json_object' },
      stream: false,
      temperature
    }),
    signal: AbortSignal.timeout(120000)
  });
  if (!upstream.ok) {
    const detail = await upstream.text();
    console.error('AI request failed', upstream.status, detail.slice(0, 300));
    throw new Error(`AI服务调用失败（${upstream.status}）`);
  }
  const data = await upstream.json();
  const content = data?.choices?.[0]?.message?.content;
  if (!content) {
    throw new Error('AI未返回有效内容');
  }
  return parseModelJson(content);
}

async function generateImage(prompt) {
  if (!arkApiKey) {
    return '';
  }
  const response = await fetch(`${arkBaseUrl}/images/generations`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${arkApiKey}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      model: arkImageModel,
      prompt,
      size: '2560x1440',
      response_format: 'url',
      watermark: false
    }),
    signal: AbortSignal.timeout(90000)
  });
  const data = await response.json();
  if (!response.ok) {
    console.error('Seedream request failed', response.status);
    throw new Error('图片生成失败');
  }
  return String(data?.data?.[0]?.url || '');
}

async function createVideoTask(prompt, imageUrl) {
  if (!arkApiKey) {
    return '';
  }
  const content = [{ type: 'text', text: prompt }];
  if (imageUrl) {
    content.push({
      type: 'image_url',
      image_url: { url: imageUrl },
      role: 'first_frame'
    });
  }
  const response = await fetch(`${arkBaseUrl}/contents/generations/tasks`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${arkApiKey}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      model: arkVideoModel,
      content,
      ratio: '16:9',
      duration: 5,
      watermark: false
    }),
    signal: AbortSignal.timeout(60000)
  });
  const data = await response.json();
  if (!response.ok) {
    console.error('Seedance request failed', response.status);
    throw new Error('视频任务创建失败');
  }
  return String(data?.id || '');
}

async function queryVideoTask(taskId) {
  const response = await fetch(
    `${arkBaseUrl}/contents/generations/tasks/${encodeURIComponent(taskId)}`,
    {
      headers: { 'Authorization': `Bearer ${arkApiKey}` },
      signal: AbortSignal.timeout(30000)
    }
  );
  const data = await response.json();
  if (!response.ok) {
    throw new Error('视频任务查询失败');
  }
  return {
    status: String(data?.status || 'unknown'),
    videoUrl: String(data?.content?.video_url || '')
  };
}

async function createPptx(result) {
  const pptx = new pptxgen();
  pptx.layout = 'LAYOUT_WIDE';
  pptx.author = 'AI鸿蒙创意工坊';
  pptx.subject = result.title;
  pptx.title = result.title;
  pptx.company = 'AI鸿蒙创意工坊';
  pptx.lang = 'zh-CN';
  pptx.theme = {
    headFontFace: 'Microsoft YaHei',
    bodyFontFace: 'Microsoft YaHei',
    lang: 'zh-CN'
  };

  for (const item of result.slides) {
    const slide = pptx.addSlide();
    slide.background = { color: '07101F' };
    slide.addShape(pptx.ShapeType.rect, {
      x: 0, y: 0, w: 13.333, h: 0.12,
      line: { color: '38D9FF', transparency: 100 },
      fill: { color: item.index % 2 === 0 ? '6B55FF' : '38D9FF' }
    });
    slide.addText(String(item.index).padStart(2, '0'), {
      x: 0.7, y: 0.55, w: 1.0, h: 0.35,
      fontFace: 'Aptos Display', fontSize: 16, bold: true,
      color: '38D9FF', margin: 0
    });
    slide.addText(item.title, {
      x: 0.7, y: 1.15, w: 11.8, h: 1.0,
      fontFace: 'Microsoft YaHei', fontSize: 30, bold: true,
      color: 'FFFFFF', margin: 0, breakLine: false
    });
    slide.addText(item.summary, {
      x: 0.75, y: 2.45, w: 10.9, h: 1.25,
      fontFace: 'Microsoft YaHei', fontSize: 18,
      color: 'C8D4F2', margin: 0.04, valign: 'mid',
      breakLine: false
    });
    slide.addShape(pptx.ShapeType.roundRect, {
      x: 0.72, y: 4.25, w: 11.85, h: 1.65,
      rectRadius: 0.08,
      line: { color: '283A65', width: 1 },
      fill: { color: '111A31', transparency: 4 }
    });
    slide.addText(result.slogan, {
      x: 1.05, y: 4.72, w: 11.1, h: 0.55,
      fontFace: 'Microsoft YaHei', fontSize: 16, bold: true,
      color: '80EFFF', align: 'center', margin: 0
    });
    slide.addText('AI鸿蒙创意工坊 · AI GENERATED PRESENTATION', {
      x: 0.72, y: 6.85, w: 11.8, h: 0.22,
      fontFace: 'Aptos', fontSize: 9, color: '7280A3',
      charSpacing: 1.2, margin: 0
    });
  }

  const fileName = `ai-ppt-${Date.now()}-${randomUUID().slice(0, 8)}.pptx`;
  const filePath = path.join(outputDir, fileName);
  await pptx.writeFile({ fileName: filePath });
  return `/files/${fileName}`;
}

const server = http.createServer(async (request, response) => {
  if (request.method === 'GET' && request.url === '/health') {
    send(response, 200, {
      ok: true,
      configured: apiKey.length > 0,
      provider,
      model,
      imageConfigured: arkApiKey.length > 0,
      videoConfigured: arkApiKey.length > 0
    });
    return;
  }
  if (request.method === 'GET' && request.url?.startsWith('/files/')) {
    const fileName = path.basename(decodeURIComponent(request.url.slice('/files/'.length)));
    const filePath = path.join(outputDir, fileName);
    if (!fileName.endsWith('.pptx') || !existsSync(filePath)) {
      send(response, 404, { error: 'PPT文件不存在' });
      return;
    }
    response.writeHead(200, {
      'Content-Type': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'Content-Disposition': `attachment; filename="${fileName}"`
    });
    createReadStream(filePath).pipe(response);
    return;
  }
  if (request.method === 'GET' && request.url?.startsWith('/api/video/status')) {
    if (!arkApiKey) {
      send(response, 503, { error: '服务端尚未配置 ARK_API_KEY' });
      return;
    }
    try {
      const url = new URL(request.url, `http://127.0.0.1:${port}`);
      const taskId = String(url.searchParams.get('id') || '').trim();
      if (!taskId) {
        send(response, 400, { error: '缺少视频任务ID' });
        return;
      }
      send(response, 200, await queryVideoTask(taskId));
    } catch (error) {
      send(response, 502, { error: '视频状态查询失败' });
    }
    return;
  }
  if (request.method === 'POST' && request.url === '/api/ppt/chat') {
    if (!apiKey) {
      send(response, 503, { error: '服务端尚未配置 DEEPSEEK_API_KEY' });
      return;
    }
    try {
      const body = JSON.parse(await readBody(request));
      const history = Array.isArray(body.messages) ? body.messages.slice(-16) : [];
      const messages = [
        { role: 'system', content: pptConversationPrompt() },
        ...history.map(item => ({
          role: item.role === 'assistant' ? 'assistant' : 'user',
          content: String(item.content || '').slice(0, 1000)
        }))
      ];
      const answer = await requestModel(messages, 0.35);
      send(response, 200, {
        reply: String(answer.reply || '请继续补充PPT需求。'),
        ready: answer.ready === true
      });
    } catch (error) {
      console.error('PPT chat error', error instanceof Error ? error.message : 'unknown');
      send(response, 500, { error: '对话失败，请稍后重试' });
    }
    return;
  }
  if (request.method === 'POST' && request.url === '/api/ppt/generate') {
    if (!apiKey) {
      send(response, 503, { error: '服务端尚未配置 DEEPSEEK_API_KEY' });
      return;
    }
    try {
      const body = JSON.parse(await readBody(request));
      const history = Array.isArray(body.messages) ? body.messages.slice(-20) : [];
      const conversation = history
        .map(item => `${item.role === 'assistant' ? 'AI' : '用户'}：${String(item.content || '').slice(0, 1200)}`)
        .join('\n');
      const slideCount = requestedSlideCount(conversation);
      const result = await requestModel([
        { role: 'system', content: systemPrompt(slideCount) },
        {
          role: 'user',
          content: `根据以下需求对话生成一份可直接演讲的通用PPT：\n${conversation}`
        }
      ], 0.65);
      if (!Array.isArray(result.slides) || result.slides.length !== slideCount) {
        send(response, 502, { error: `模型未返回完整的${slideCount}页PPT结构` });
        return;
      }
      result.pptUrl = await createPptx(result);
      send(response, 200, { model, result });
    } catch (error) {
      console.error('PPT generation error', error instanceof Error ? error.message : 'unknown');
      send(response, 500, { error: 'PPT生成失败，请稍后重试' });
    }
    return;
  }
  if (request.method !== 'POST' || request.url !== '/api/create') {
    send(response, 404, { error: '接口不存在' });
    return;
  }
  if (!apiKey) {
    send(response, 503, { error: '服务端尚未配置 DEEPSEEK_API_KEY' });
    return;
  }
  try {
    const body = JSON.parse(await readBody(request));
    const prompt = String(body.prompt || '').trim();
    const outputs = Array.isArray(body.outputs)
      ? body.outputs.map(value => Number(value))
      : [0, 1, 2, 3];
    if (!prompt || prompt.length > 500) {
      send(response, 400, { error: '创作需求不能为空且不能超过500字' });
      return;
    }
      const upstream = await fetch(chatUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        model,
        messages: [
          { role: 'system', content: systemPrompt(requestedSlideCount(prompt)) },
          { role: 'user', content: prompt }
        ],
        response_format: { type: 'json_object' },
        stream: false,
        temperature: 0.8
      }),
      signal: AbortSignal.timeout(120000)
    });
    if (!upstream.ok) {
      const detail = await upstream.text();
      console.error('DeepSeek request failed', upstream.status, detail.slice(0, 300));
      send(response, upstream.status, { error: 'DeepSeek 服务调用失败' });
      return;
    }
    const data = await upstream.json();
    const content = data?.choices?.[0]?.message?.content;
    if (!content) {
      send(response, 502, { error: 'DeepSeek 未返回有效内容' });
      return;
    }
    const result = parseModelJson(content);
    const slideCount = requestedSlideCount(prompt);
    if (!Array.isArray(result.slides) || result.slides.length !== slideCount) {
      send(response, 502, { error: `模型未返回完整的${slideCount}页PPT结构` });
      return;
    }
    if (outputs.includes(1) && arkApiKey) {
      try {
        result.posterUrl = await generateImage(
          `${result.posterDescription}。16:9横版创意海报，无水印，画面清晰，适合演示展示。`
        );
      } catch (error) {
        result.posterUrl = '';
      }
    }
    if (outputs.includes(2)) {
      result.pptUrl = await createPptx(result);
    }
    if (outputs.includes(3) && arkApiKey) {
      try {
        result.videoTaskId = await createVideoTask(
          `${result.videoScript}。生成5秒电影感宣传短片，镜头连贯，16:9。`,
          result.posterUrl || ''
        );
        result.videoStatus = result.videoTaskId ? 'queued' : '';
      } catch (error) {
        result.videoTaskId = '';
        result.videoStatus = 'failed';
      }
    }
    send(response, 200, { model, result });
  } catch (error) {
    console.error('Creative API error', error instanceof Error ? error.message : 'unknown');
    send(response, 500, { error: '生成失败，请稍后重试' });
  }
});

server.listen(port, '0.0.0.0', () => {
  console.log(`AI Creative proxy listening on all local interfaces, port ${port}`);
});
