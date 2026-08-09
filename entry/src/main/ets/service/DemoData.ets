import { AgentStep, CreativeResult, WorkItem } from '../model/WorkModel';

export const DEFAULT_PROMPT: string = '帮我制作新能源汽车发布方案';
export const DEMO_DATA_VERSION: number = 3;

export const AGENT_STEPS: AgentStep[] = [
  { id: 1, title: '理解目标', description: '识别受众、场景、交付物与约束' },
  { id: 2, title: '建立共享上下文', description: '统一品牌、卖点、视觉方向与素材记忆' },
  { id: 3, title: '选择工具链', description: '按任务动态选择文案、图片、PPT、视频与扩展工具' },
  { id: 4, title: '生成品牌文案', description: '提炼主题、口号、正文、脚本和行动号召' },
  { id: 5, title: '生成一致视觉', description: '继承文案语义与品牌风格设计图片' },
  { id: 6, title: '制作完整 PPT', description: '复用同一叙事结构组织演示内容' },
  { id: 7, title: '扩展工具规划', description: '补充语音、音乐、数据、PDF、Excel和思维导图方案' },
  { id: 8, title: '审校并保存', description: '检查上下文一致性并写入作品库' }
];

export const DEMO_RESULT: CreativeResult = {
  title: '未来出行，智能开启',
  slogan: '让每一次出发，都驶向更好的未来',
  body: '以新一代智能座舱、长续航平台与全域安全能力，重新定义人与城市的移动关系。',
  posterDescription: '新能源汽车穿行于蓝紫霓虹未来城市，清洁能源轨迹连接人、车与生活。',
  videoScript: '0—5秒：未来城市光轨点亮；5—15秒：车辆驶入画面，展示智能座舱与长续航；15—25秒：多设备协同与安全能力依次出现；25—30秒：品牌口号“未来出行，智能开启”。',
  slides: [
    { index: 1, title: '未来出行', summary: '品牌主张与发布会开场' },
    { index: 2, title: '用户洞察', summary: '新世代用户的出行期待' },
    { index: 3, title: '核心产品', summary: '智能座舱、续航与安全架构' },
    { index: 4, title: '技术优势', summary: '鸿蒙生态与全场景协同体验' },
    { index: 5, title: '市场机会', summary: '新能源行业趋势与目标客群' },
    { index: 6, title: '使用场景', summary: '通勤、家庭与跨设备体验' },
    { index: 7, title: '鸿蒙协同', summary: '手机、座舱与服务连续流转' },
    { index: 8, title: '设计语言', summary: '未来科技与人本体验统一' },
    { index: 9, title: '竞争优势', summary: '智能、续航、安全与生态' },
    { index: 10, title: '发布传播', summary: '线上线下一体化传播节奏' },
    { index: 11, title: '阶段成果', summary: '产品能力与工程验证' },
    { index: 12, title: '驶向未来', summary: '品牌愿景与行动号召' }
  ]
};

const CAMPUS_RESULT: CreativeResult = {
  title: '校园低碳生活倡议',
  slogan: '从今天的一小步，走向校园的一大步',
  body: '面向大学生发起低碳校园行动，通过旧物循环、绿色出行、节能打卡和社团共创，让环保成为可参与、可记录、可传播的校园生活方式。',
  posterDescription: '清新蓝绿色校园场景，学生骑行、旧物交换与绿植图形形成循环动线，突出青春、行动与环保。',
  videoScript: '0—5秒：校园清晨与骑行学生；5—15秒：旧物交换、节能打卡、社团活动；15—25秒：数据增长与参与者笑脸；25—30秒：出现口号“低碳校园，从我开始”。',
  slides: [
    { index: 1, title: '低碳校园', summary: '项目主题与行动主张' },
    { index: 2, title: '问题观察', summary: '校园能源与闲置物品现状' },
    { index: 3, title: '目标人群', summary: '学生、社团与教师志愿者' },
    { index: 4, title: '四项行动', summary: '循环、出行、节能与共创' },
    { index: 5, title: '传播计划', summary: '线上打卡与线下活动协同' },
    { index: 6, title: '预期成果', summary: '参与人数与减碳指标' }
  ]
};

const TEACHING_RESULT: CreativeResult = {
  title: 'AI赋能课堂教学方案',
  slogan: '让备课更高效，让课堂更有温度',
  body: '为教师提供从学情分析、课程设计、课堂互动到课后评价的一体化辅助方案，减少重复工作，把更多时间留给学生沟通与个性化指导。',
  posterDescription: '现代智慧教室与蓝紫色数据光带结合，教师位于中心，周围呈现备课、互动、评价和资源四个模块。',
  videoScript: '0—6秒：教师备课任务堆积；6—15秒：AI快速整理课程重点；15—24秒：课堂互动与个性化练习；24—30秒：教师与学生共同完成学习目标。',
  slides: [
    { index: 1, title: '教学新伙伴', summary: 'AI课堂方案概览' },
    { index: 2, title: '教师痛点', summary: '备课、互动与评价压力' },
    { index: 3, title: '课前助教', summary: '学情分析与教案生成' },
    { index: 4, title: '课中协同', summary: '提问、互动与课堂记录' },
    { index: 5, title: '课后反馈', summary: '练习生成与效果评价' },
    { index: 6, title: '实施边界', summary: '教师主导与数据安全' }
  ]
};

const COFFEE_RESULT: CreativeResult = {
  title: '社区咖啡馆夏日营销',
  slogan: '一杯清凉，遇见附近的好心情',
  body: '围绕夏日限定气泡咖啡，设计“午后第二杯半价”和社区打卡活动，用清爽视觉、邻里故事和短视频内容提升到店率与复购。',
  posterDescription: '浅蓝与柠檬黄的夏日配色，透明气泡咖啡置于阳光窗边，背景保留社区街角与轻松生活感。',
  videoScript: '0—5秒：冰块与气泡特写；5—12秒：咖啡制作过程；12—22秒：朋友在社区店内相聚；22—30秒：优惠信息与门店地址出现。',
  slides: [
    { index: 1, title: '夏日上新', summary: '新品主题与营销目标' },
    { index: 2, title: '社区客群', summary: '白领、学生与附近居民' },
    { index: 3, title: '产品卖点', summary: '清爽口感与限定体验' },
    { index: 4, title: '活动设计', summary: '优惠、打卡与会员复购' },
    { index: 5, title: '内容矩阵', summary: '海报、社媒与短视频' },
    { index: 6, title: '效果指标', summary: '到店、转化与复购目标' }
  ]
};

const STARTUP_RESULT: CreativeResult = {
  title: '校园AI学习助手路演',
  slogan: '把复杂知识，变成每个人的学习路径',
  body: '面向大学生提供课程问答、资料总结、学习规划和复习提醒，通过可信引用和阶段反馈帮助学生建立持续学习闭环。',
  posterDescription: '深蓝未来学习空间，学生、知识卡片与发光路径形成成长轨迹，突出可靠、专注和进步。',
  videoScript: '0—5秒：资料分散与学习焦虑；5—14秒：AI整理课程知识；14—24秒：生成个性化学习路径；24—30秒：展示阶段进步与项目标识。',
  slides: [
    { index: 1, title: '项目愿景', summary: '让学习路径更清晰' },
    { index: 2, title: '用户痛点', summary: '资料分散与反馈不足' },
    { index: 3, title: '产品方案', summary: '问答、总结、计划与提醒' },
    { index: 4, title: '技术架构', summary: '大模型、RAG与学习数据' },
    { index: 5, title: '市场分析', summary: '高校学习工具市场机会' },
    { index: 6, title: '商业模式', summary: '个人订阅与学校服务' },
    { index: 7, title: '竞争优势', summary: '可信引用与持续反馈' },
    { index: 8, title: '发展计划', summary: 'MVP验证与校园推广' }
  ]
};

const CULTURE_RESULT: CreativeResult = {
  title: '非遗文创品牌传播计划',
  slogan: '让传统手艺，被今天重新看见',
  body: '以年轻化叙事呈现非遗技艺，从匠人故事、产品设计、体验活动到线上内容形成完整传播链，连接传统文化与现代消费场景。',
  posterDescription: '传统纹样与现代霓虹渐变融合，手工器物居中，局部呈现匠人双手与制作细节，兼具文化质感和年轻审美。',
  videoScript: '0—6秒：材料与手作细节；6—15秒：匠人讲述技艺；15—24秒：年轻人体验与文创产品；24—30秒：品牌口号和活动日期。',
  slides: [
    { index: 1, title: '品牌缘起', summary: '非遗技艺与当代价值' },
    { index: 2, title: '受众洞察', summary: '年轻用户的文化消费需求' },
    { index: 3, title: '内容主线', summary: '匠人、技艺与生活方式' },
    { index: 4, title: '产品表达', summary: '传统元素的现代设计' },
    { index: 5, title: '传播渠道', summary: '短视频、展览与体验活动' },
    { index: 6, title: '长期运营', summary: '内容资产与社群沉淀' }
  ]
};

export const DEMO_WORKS: WorkItem[] = [
  {
    id: 'work-001',
    title: '新能源汽车发布方案',
    type: '文案 + 海报 + PPT + 视频',
    date: '演示作品',
    status: '已完成',
    prompt: DEFAULT_PROMPT,
    result: DEMO_RESULT,
    outputTypes: [0, 1, 2, 3],
    coverKey: 'mobility'
  },
  {
    id: 'work-002',
    title: '校园低碳生活倡议',
    type: '文案 + 海报 + PPT',
    date: '学生案例',
    status: '已完成',
    prompt: '为大学生设计校园低碳生活倡议方案',
    result: CAMPUS_RESULT,
    outputTypes: [0, 1, 2],
    coverKey: 'campus'
  },
  {
    id: 'work-003',
    title: 'AI赋能课堂教学方案',
    type: '文案 + PPT',
    date: '教师案例',
    status: '已完成',
    prompt: '为教师制作AI赋能课堂教学方案',
    result: TEACHING_RESULT,
    outputTypes: [0, 2],
    coverKey: 'teaching'
  },
  {
    id: 'work-004',
    title: '社区咖啡馆夏日营销',
    type: '文案 + 海报 + 视频',
    date: '小微企业案例',
    status: '已完成',
    prompt: '为社区咖啡馆策划夏日新品营销活动',
    result: COFFEE_RESULT,
    outputTypes: [0, 1, 3],
    coverKey: 'coffee'
  },
  {
    id: 'work-005',
    title: '校园AI学习助手路演',
    type: '文案 + PPT + 视频',
    date: '创业团队案例',
    status: '已完成',
    prompt: '制作校园AI学习助手创业路演方案',
    result: STARTUP_RESULT,
    outputTypes: [0, 2, 3],
    coverKey: 'startup'
  },
  {
    id: 'work-006',
    title: '非遗文创品牌传播计划',
    type: '文案 + 海报 + PPT + 视频',
    date: '品牌案例',
    status: '已完成',
    prompt: '为非遗文创品牌制作年轻化传播方案',
    result: CULTURE_RESULT,
    outputTypes: [0, 1, 2, 3],
    coverKey: 'culture'
  }
];
