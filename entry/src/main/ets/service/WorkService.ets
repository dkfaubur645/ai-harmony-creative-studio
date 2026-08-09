import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { CreativeResult, WorkItem } from '../model/WorkModel';
import { DEMO_DATA_VERSION, DEMO_WORKS } from './DemoData';

export class WorkService {
  private static instance: WorkService = new WorkService();
  private static readonly STORE_NAME: string = 'ai_creative_studio';
  private static readonly WORKS_KEY: string = 'saved_works';
  private static readonly DEMO_VERSION_KEY: string = 'demo_data_version';
  private works: WorkItem[] = [...DEMO_WORKS];
  private currentPrompt: string = '';
  private currentResult?: CreativeResult;
  private selectedOutputs: number[] = [];
  private store?: preferences.Preferences;
  private initialized: boolean = false;

  static getInstance(): WorkService {
    return WorkService.instance;
  }

  async initialize(context: common.Context): Promise<void> {
    if (this.initialized) {
      return;
    }
    this.store = await preferences.getPreferences(context, {
      name: WorkService.STORE_NAME
    });
    const stored: preferences.ValueType = await this.store.get(WorkService.WORKS_KEY, '');
    if (typeof stored === 'string' && stored.length > 0) {
      try {
        const parsed: WorkItem[] = JSON.parse(stored) as WorkItem[];
        this.works = parsed;
      } catch (error) {
        this.works = [...DEMO_WORKS];
      }
    }
    const storedVersion: preferences.ValueType =
      await this.store.get(WorkService.DEMO_VERSION_KEY, 0);
    const dataVersion: number = typeof storedVersion === 'number' ? storedVersion : 0;
    if (dataVersion < DEMO_DATA_VERSION) {
      this.works = this.works.map((item: WorkItem) => {
        const updatedDemo: WorkItem | undefined = DEMO_WORKS.find((demo: WorkItem) =>
          demo.id === item.id);
        return updatedDemo ?? item;
      });
      const existingIds: string[] = this.works.map((item: WorkItem) => item.id);
      const additions: WorkItem[] = DEMO_WORKS.filter((item: WorkItem) =>
        existingIds.indexOf(item.id) < 0);
      this.works = [...this.works, ...additions];
      await this.store.put(WorkService.WORKS_KEY, JSON.stringify(this.works));
      await this.store.put(WorkService.DEMO_VERSION_KEY, DEMO_DATA_VERSION);
      await this.store.flush();
    }
    this.initialized = true;
  }

  private async persist(): Promise<void> {
    if (!this.store) {
      return;
    }
    await this.store.put(WorkService.WORKS_KEY, JSON.stringify(this.works));
    await this.store.flush();
  }

  setCurrent(prompt: string, result: CreativeResult): void {
    this.currentPrompt = this.normalizePrompt(prompt);
    this.currentResult = result;
  }

  setCurrentPrompt(prompt: string): void {
    this.currentPrompt = this.normalizePrompt(prompt);
  }

  startContext(prompt: string): void {
    this.currentPrompt = this.normalizePrompt(prompt);
    this.currentResult = undefined;
    this.selectedOutputs = [];
  }

  hasCurrentContext(): boolean {
    return this.currentPrompt.trim().length > 0;
  }

  hasCurrentResult(): boolean {
    return this.currentResult !== undefined;
  }

  getContextTitle(): string {
    return this.currentPrompt.length > 28
      ? this.currentPrompt.substring(0, 28) + '…'
      : this.currentPrompt;
  }

  buildLinkedPrompt(instruction: string): string {
    if (!this.hasCurrentContext()) {
      return instruction;
    }
    let context: string = '共享项目需求：' + this.currentPrompt;
    if (this.currentResult) {
      context += '\n已有成果：标题“' + this.limitText(this.currentResult.title, 80) +
        '”；口号“' + this.limitText(this.currentResult.slogan, 80) +
        '”；核心文案“' + this.limitText(this.currentResult.body, 420) +
        '”；视觉方向“' + this.limitText(this.currentResult.posterDescription, 220) + '”。';
    }
    return context + '\n当前窗口任务：' + instruction +
      '\n请沿用共享项目的目标用户、主题、语气和视觉风格，保持各窗口产出一致。';
  }

  updateCurrentResult(result: CreativeResult): void {
    const previous: CreativeResult | undefined = this.currentResult;
    if (!previous) {
      this.currentResult = result;
      return;
    }
    this.currentResult = {
      title: result.title || previous.title,
      slogan: result.slogan || previous.slogan,
      body: result.body || previous.body,
      posterDescription: result.posterDescription || previous.posterDescription,
      videoScript: result.videoScript || previous.videoScript,
      slides: result.slides.length > 0 ? result.slides : previous.slides,
      pptUrl: result.pptUrl || previous.pptUrl,
      posterUrl: result.posterUrl || previous.posterUrl,
      videoTaskId: result.videoTaskId || previous.videoTaskId,
      videoStatus: result.videoStatus || previous.videoStatus,
      videoUrl: result.videoUrl || previous.videoUrl
    };
  }

  includeOutput(output: number): void {
    if (this.selectedOutputs.indexOf(output) < 0) {
      this.selectedOutputs = [...this.selectedOutputs, output];
    }
  }

  private limitText(value: string, maxLength: number): string {
    return value.length > maxLength ? value.substring(0, maxLength) + '…' : value;
  }

  private normalizePrompt(prompt: string): string {
    let value: string = prompt.trim();
    const prefix: string = '共享项目需求：';
    if (value.indexOf(prefix) === 0) {
      value = value.substring(prefix.length);
    }
    const markers: string[] = ['\n已有成果：', '\n当前窗口任务：', '\n请沿用共享项目'];
    for (let index: number = 0; index < markers.length; index++) {
      const position: number = value.indexOf(markers[index]);
      if (position >= 0) {
        value = value.substring(0, position);
      }
    }
    return value.trim();
  }

  setSelectedOutputs(outputs: number[]): void {
    this.selectedOutputs = [...outputs];
  }

  getSelectedOutputs(): number[] {
    return [...this.selectedOutputs];
  }

  getCurrentPrompt(): string {
    return this.currentPrompt;
  }

  getCurrentResult(): CreativeResult {
    return this.currentResult ?? DEMO_WORKS[0].result;
  }

  async saveCurrent(): Promise<WorkItem> {
    const result: CreativeResult = this.getCurrentResult();
    const existing: WorkItem | undefined = this.works.find((item: WorkItem) =>
      item.prompt === this.currentPrompt && item.title === result.title);
    if (existing) {
      return existing;
    }
    const outputNames: string[] = [
      '文案', '图片', 'PPT', '视频',
      '对话', '语音', '音乐', '数据',
      'PDF', 'Excel', '思维导图', '知识库'
    ];
    const selectedNames: string[] = this.selectedOutputs.map((index: number) =>
      outputNames[index] ?? '作品');
    const item: WorkItem = {
      id: 'work-' + Date.now().toString(),
      title: result.title,
      type: selectedNames.join(' + '),
      date: '刚刚',
      status: '已完成',
      prompt: this.currentPrompt,
      result: result,
      outputTypes: this.getSelectedOutputs()
    };
    this.works.unshift(item);
    await this.persist();
    return item;
  }

  list(): WorkItem[] {
    return [...this.works];
  }

  async remove(id: string): Promise<WorkItem[]> {
    this.works = this.works.filter((item: WorkItem) => item.id !== id);
    await this.persist();
    return this.list();
  }

  open(item: WorkItem): void {
    this.currentPrompt = this.normalizePrompt(item.prompt);
    this.currentResult = item.result;
    this.selectedOutputs = item.outputTypes ? [...item.outputTypes] : [0, 1, 2, 3];
  }
}
