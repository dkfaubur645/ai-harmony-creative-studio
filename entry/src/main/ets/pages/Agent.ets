import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { AgentStep } from '../model/WorkModel';
import { HybridAIService } from '../service/AIService';
import { AGENT_STEPS, DEFAULT_PROMPT } from '../service/DemoData';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Agent {
  @State currentStep: number = 0;
  @State taskPrompt: string = DEFAULT_PROMPT;
  @State aiSource: string = '正在连接 AI 服务';
  @State isRunning: boolean = true;
  @State errorText: string = '';
  @State steps: AgentStep[] = AGENT_STEPS;
  private requestedOutputs: number[] = [];
  private useInferredOutputs: boolean = false;
  private service: HybridAIService = new HybridAIService();
  private workService: WorkService = WorkService.getInstance();

  private getToolNames(): string[] {
    return [
      'AI文案', 'AI图片', 'AI PPT', 'AI视频',
      'AI对话', '语音合成', '音乐生成', '数据分析',
      'PDF处理', 'Excel处理', '思维导图', '知识库RAG'
    ];
  }

  private getDeviceNames(): string[] {
    return [
      'HarmonyOS手机', '折叠屏/平板', 'PC/2in1', 'Web/PWA',
      'Android原生', 'React Native', 'Flutter', '小程序'
    ];
  }

  private getDeviceDescription(name: string): string {
    if (name === 'HarmonyOS手机') {
      return 'ArkTS主工程，真机演示';
    }
    if (name === '折叠屏/平板') {
      return '双栏布局，输入预览并排';
    }
    if (name === 'PC/2in1') {
      return '侧栏导航，批量处理';
    }
    if (name === 'Web/PWA') {
      return '浏览器实操，当前可演示';
    }
    if (name === 'Android原生') {
      return 'Kotlin/Compose复用API';
    }
    if (name === 'React Native') {
      return 'TypeScript跨端客户端';
    }
    if (name === 'Flutter') {
      return 'Dart统一UI多端';
    }
    return '轻量分享和课堂入口';
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params && params['prompt']) {
      this.taskPrompt = params['prompt'];
      this.useInferredOutputs = true;
    }
    if (params && params['output']) {
      const output: number = Number(params['output']);
      if (output >= 0 && output <= 3) {
        this.requestedOutputs = [output];
        this.useInferredOutputs = false;
      }
    }
    this.runDemo();
  }

  private async runDemo(): Promise<void> {
    if (this.isRunning && this.currentStep > 0) {
      return;
    }
    this.isRunning = true;
    this.currentStep = 0;
    this.errorText = '';
    this.aiSource = '正在连接 AI 服务';
    try {
      const task = await this.service.runAgent(
        this.taskPrompt,
        this.useInferredOutputs
          ? []
          : (this.requestedOutputs.length > 0
          ? this.requestedOutputs
          : this.workService.getSelectedOutputs()),
        true
      );
      this.steps = task.steps;
      this.aiSource = task.source;
      if (!this.workService.hasCurrentContext()) {
        this.workService.setCurrentPrompt(task.prompt);
      }
      this.workService.updateCurrentResult(task.result);
      for (let index: number = 1; index <= this.steps.length; index++) {
        await new Promise<void>((resolve: () => void) => setTimeout(resolve, 420));
        this.currentStep = index;
      }
    } catch (error) {
      this.aiSource = '服务连接失败';
      this.errorText = '本次生成没有完成，请检查网络或后端服务后重试。';
    } finally {
      this.isRunning = false;
    }
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Button('‹')
          .width(42)
          .height(42)
          .fontSize(28)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor('#172036')
          .borderRadius(14)
          .onClick(() => router.back())
        Column({ space: 3 }) {
          Text('AI Agent 工作台')
            .fontSize(22)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_PRIMARY)
          Text('规划 · 调工具 · 多端协同 · 质检')
            .fontSize(12)
            .fontFamily('HarmonyOS Sans')
            .fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(this.currentStep.toString() + ' / ' + this.steps.length.toString())
          .fontSize(12)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.SECONDARY)
          .padding({ left: 11, right: 11, top: 7, bottom: 7 })
          .backgroundColor('#173247')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 14 })

      Scroll() {
        Column({ space: 22 }) {
          Row({ space: 18 }) {
            Stack() {
              Row().width(112).height(112).borderRadius(56).backgroundColor(AppTheme.PRIMARY).opacity(0.26)
              Row().width(84).height(84).borderRadius(42).backgroundColor(AppTheme.PRIMARY)
              Row().width(58).height(58).borderRadius(29).backgroundColor(AppTheme.SECONDARY).opacity(0.30)
              Text(this.currentStep === this.steps.length ? '完成' : 'AI')
                .fontSize(27)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
            }
            Column({ space: 8 }) {
              Text(this.currentStep === this.steps.length ? 'Agent 任务已完成' : 'AI Agent 正在执行任务')
                .fontSize(24)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text(this.isRunning ? '正在调度文案、图片、PPT、视频与扩展工具' : '成果已写入工作台和作品库')
                .fontSize(13)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
              Text(this.aiSource)
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(this.aiSource === '离线演示' ? AppTheme.WARNING : AppTheme.SUCCESS)
                .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                .backgroundColor('#252A42')
                .borderRadius(12)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#111A31')
          .borderRadius(24)
          .border({ width: 1, color: '#26365C' })

          Column({ space: 7 }) {
            Text('Agent 目标')
              .fontSize(12)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.SECONDARY)
            Text('“' + this.taskPrompt + '”')
              .fontSize(15)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.TEXT_PRIMARY)
              .maxLines(3)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#101522')
          .borderRadius(18)

          this.agentToolbox()

          this.deviceMatrix()

          Column({ space: 10 }) {
            Row() {
              Text('Agent 执行链路')
                .fontSize(17)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text(this.isRunning ? '生成中' : '已完成')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.isRunning ? AppTheme.SECONDARY : AppTheme.SUCCESS)
            }
            .width('100%')
            ForEach(this.steps, (item: AgentStep) => {
              Row({ space: 14 }) {
                Stack() {
                  Row()
                    .width(36)
                    .height(36)
                    .borderRadius(18)
                    .backgroundColor(item.id <= this.currentStep ? AppTheme.SUCCESS : '#343A58')
                  Text(item.id <= this.currentStep ? '完' : item.id.toString())
                    .fontSize(15)
                    .fontFamily('HarmonyOS Sans')
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppTheme.TEXT_PRIMARY)
                }
                Column({ space: 4 }) {
                  Text(item.title).fontSize(16).fontFamily('HarmonyOS Sans')
                    .fontWeight(FontWeight.Medium).fontColor(AppTheme.TEXT_PRIMARY)
                  Text(item.description).fontSize(12).fontFamily('HarmonyOS Sans')
                    .fontColor(AppTheme.TEXT_SECONDARY).maxLines(1)
                }
                .layoutWeight(1)
                .constraintSize({ minWidth: 0 })
                .alignItems(HorizontalAlign.Start)
                if (item.id === this.currentStep + 1 && this.currentStep < this.steps.length) {
                  LoadingProgress().width(24).height(24).color(AppTheme.SECONDARY)
                }
              }
              .width('100%')
              .padding(16)
              .borderRadius(18)
              .backgroundColor(item.id <= this.currentStep ? '#14253A' : '#101726')
              .border({ width: 1, color: item.id <= this.currentStep ? '#28586A' : '#222E4A' })
            }, (item: AgentStep) => item.id.toString())
          }
          .width('100%')
          if (this.errorText.length > 0) {
            Text(this.errorText)
              .width('100%')
              .fontSize(12)
              .fontFamily('HarmonyOS Sans')
              .fontColor('#FF9CA6')
              .padding(14)
              .backgroundColor('#2B1823')
              .borderRadius(14)
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: 760 })
        .padding(20)
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)

      Button(this.isRunning ? 'AI 正在生成，请稍候…' :
        (this.errorText.length > 0 ? '重新生成' : '查看创作结果'))
        .width('90%')
        .constraintSize({ maxWidth: 700 })
        .height(52)
        .fontSize(16)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .backgroundColor(this.isRunning ? '#31384E' :
          (this.errorText.length > 0 ? '#A13D58' : AppTheme.PRIMARY))
        .borderRadius(18)
        .enabled(!this.isRunning)
        .margin({ top: 8, bottom: 28 })
        .onClick(() => {
          if (this.errorText.length > 0) {
            this.runDemo();
          } else if (!this.isRunning) {
            router.replaceUrl({ url: RouterPath.RESULT });
          }
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }

  @Builder
  private agentToolbox() {
    Column({ space: 12 }) {
      Row() {
        Text('Agent 工具库')
          .fontSize(17)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_PRIMARY)
        Blank()
        Text('12 类能力')
          .fontSize(11)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.SECONDARY)
      }
      .width('100%')
      Grid() {
        ForEach(this.getToolNames(), (name: string) => {
          GridItem() {
            Text(name)
              .width('100%')
              .height(34)
              .fontSize(11)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Medium)
              .fontColor('#BEEBFF')
              .textAlign(TextAlign.Center)
              .backgroundColor('#14233A')
              .borderRadius(10)
          }
        }, (name: string) => name)
      }
      .columnsTemplate('1fr 1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .width('100%')
      Text('当前版本：文案、图片、PPT、视频可进入真实生成链路；语音、音乐、数据、PDF、Excel、思维导图先进入 Agent 规划与脚本链路。')
        .fontSize(11)
        .fontFamily('HarmonyOS Sans')
        .fontColor(AppTheme.TEXT_SECONDARY)
        .lineHeight(17)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#101827')
    .border({ width: 1, color: '#243654' })
    .borderRadius(18)
  }

  @Builder
  private deviceMatrix() {
    Column({ space: 12 }) {
      Row() {
        Text('多端适配')
          .fontSize(17)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_PRIMARY)
        Blank()
        Text('App / Web / RN / Flutter')
          .fontSize(10)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.SECONDARY)
      }
      .width('100%')
      Grid() {
        ForEach(this.getDeviceNames(), (name: string) => {
          GridItem() {
            Column({ space: 5 }) {
              Text(name)
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text(this.getDeviceDescription(name))
                .fontSize(9)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
                .maxLines(2)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .height(58)
            .padding(10)
            .backgroundColor('#0E1728')
            .borderRadius(12)
          }
        }, (name: string) => name)
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#101827')
    .border({ width: 1, color: '#243654' })
    .borderRadius(18)
  }
}
