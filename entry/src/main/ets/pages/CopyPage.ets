import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { CreativeTask, HybridAIService } from '../service/AIService';
import { SpeechSynthesisListener, SpeechSynthesisService } from '../service/SpeechSynthesisService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct CopyPage {
  @State topic: string = '夏日冰饮新品推广';
  @State audience: string = '18-30岁年轻人';
  @State styleIndex: number = 0;
  @State lengthIndex: number = 0;
  @State copyTypeIndex: number = 0;
  @State generating: boolean = false;
  @State resultText: string = '';
  @State saved: boolean = false;
  @State speaking: boolean = false;
  @State contextConnected: boolean = false;
  private styles: string[] = ['活泼', '专业', '温暖', '幽默'];
  private lengths: string[] = ['短文案', '中等', '长文章'];
  private copyTypes: string[] = ['营销文案', '公众号', '小红书', '广告语'];
  private copyTypeLabels: string[] = ['营销', '公众号', '小红书', '广告语'];
  private service: HybridAIService = new HybridAIService();
  private workService: WorkService = WorkService.getInstance();
  private speechService: SpeechSynthesisService = new SpeechSynthesisService();

  aboutToAppear(): void {
    this.contextConnected = this.workService.hasCurrentContext();
    if (this.workService.hasCurrentContext()) {
      this.topic = this.workService.getContextTitle();
      if (this.workService.hasCurrentResult()) {
        this.resultText = this.workService.getCurrentResult().body;
      }
    }
  }

  aboutToDisappear(): void {
    this.speechService.release();
  }

  private async toggleSpeech(): Promise<void> {
    if (this.speaking) {
      this.speechService.stop();
      return;
    }
    const listener: SpeechSynthesisListener = {
      onStart: () => this.speaking = true,
      onComplete: () => this.speaking = false,
      onStop: () => this.speaking = false,
      onError: (message: string) => {
        this.speaking = false;
        promptAction.showToast({ message: message });
      }
    };
    await this.speechService.speak(this.resultText, listener);
  }

  private async generate(): Promise<void> {
    if (!this.topic.trim() || this.generating) {
      return;
    }
    this.generating = true;
    if (!this.workService.hasCurrentContext()) {
      this.workService.startContext(this.topic);
      this.contextConnected = true;
    }
    const instruction: string = '请为“' + this.topic + '”创作' + this.copyTypes[this.copyTypeIndex] +
      '。目标受众：' + this.audience +
      '；风格：' + this.styles[this.styleIndex] + '；篇幅：' + this.lengths[this.lengthIndex] + '。';
    const prompt: string = this.workService.buildLinkedPrompt(instruction);
    try {
      const task: CreativeTask = await this.service.createTask(prompt, [0]);
      this.resultText = task.result.body;
      this.workService.includeOutput(0);
      this.workService.updateCurrentResult(task.result);
      this.saved = false;
    } catch (error) {
      promptAction.showToast({ message: '文案生成失败，请稍后重试' });
    } finally {
      this.generating = false;
    }
  }

  private async save(): Promise<void> {
    if (!this.resultText || this.saved) {
      return;
    }
    await this.workService.saveCurrent();
    this.saved = true;
    promptAction.showToast({ message: '文案已保存到作品库' });
  }

  private startNewProject(): void {
    this.workService.startContext('');
    this.topic = '';
    this.audience = '';
    this.resultText = '';
    this.saved = false;
    this.contextConnected = false;
  }

  build() {
    Column() {
      this.header()
      Scroll() {
        Column({ space: 16 }) {
          Row({ space: 8 }) {
            ForEach(this.copyTypes, (label: string, index: number) => {
              Button(this.copyTypeLabels[index])
                .layoutWeight(1)
                .height(38)
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(index === this.copyTypeIndex ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(index === this.copyTypeIndex ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
                .backgroundColor(index === this.copyTypeIndex ? '#168A6B' : '#102829')
                .borderRadius(12)
                .stateEffect(true)
                .onClick(() => this.copyTypeIndex = index)
            }, (label: string) => label + '_' + this.copyTypeIndex.toString())
          }
          .width('100%')

          Column({ space: 12 }) {
            Text('创作需求')
              .width('100%')
              .fontSize(15)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            this.inputRow('文案主题', this.topic, (value: string) => this.topic = value)
            this.inputRow('目标受众', this.audience, (value: string) => this.audience = value)
            this.styleChoiceRow()
            this.lengthChoiceRow()
            Button(this.generating ? '正在生成文案…' : '生成文案')
              .width('100%')
              .height(48)
              .fontSize(15)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .backgroundColor(this.generating ? '#345148' : '#15B98A')
              .borderRadius(14)
              .enabled(!this.generating)
              .onClick(() => this.generate())
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#0C2425')
          .border({ width: 1, color: '#16413E' })
          .borderRadius(18)

          Column({ space: 12 }) {
            Row() {
              Text('生成结果')
                .fontSize(15)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Blank()
              Text(this.resultText ? '已生成' : '等待生成')
                .fontSize(10)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.resultText ? AppTheme.SUCCESS : AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
            Text(this.resultText ? this.resultText : '填写创作需求后，AI生成的文章将在这里展示。')
              .width('100%')
              .fontSize(13)
              .fontFamily('HarmonyOS Sans')
              .lineHeight(22)
              .fontColor(this.resultText ? '#EDF5F3' : AppTheme.TEXT_SECONDARY)
            if (this.resultText) {
              Button(this.speaking ? '停止朗读' : '朗读文案')
                .width('100%').height(42).fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF')
                .backgroundColor(this.speaking ? '#3D4A61' : '#245DA0')
                .borderRadius(12).onClick(() => this.toggleSpeech())
              Button(this.saved ? '已保存到作品库' : '保存作品')
                .width('100%').height(42).fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF')
                .backgroundColor(this.saved ? '#315348' : '#187D62')
                .borderRadius(12).enabled(!this.saved).stateEffect(true).onClick(() => this.save())
            }
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(18)
          .backgroundColor('#101E20')
          .borderRadius(18)
        }
        .width('100%')
        .constraintSize({ minHeight: '100%', maxWidth: 840 })
        .padding({ left: 16, right: 16, top: 8, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#061313')
  }

  @Builder
  private header() {
    Row() {
      Button('‹').width(40).height(40).fontSize(26).fontColor('#FFFFFF')
        .fontFamily('HarmonyOS Sans')
        .backgroundColor(Color.Transparent).onClick(() => router.back())
      Text('AI 文案').layoutWeight(1).fontSize(18).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF').textAlign(TextAlign.Center)
      Button('新建')
        .width(64).height(34).fontSize(11).fontFamily('HarmonyOS Sans')
        .fontColor(AppTheme.SECONDARY).backgroundColor('#102829').borderRadius(12)
        .stateEffect(true).onClick(() => this.startNewProject())
    }
    .width('100%')
    .height(58)
    .padding({ left: 8, right: 8 })
  }

  @Builder
  private inputRow(label: string, value: string, changed: (value: string) => void) {
    Column({ space: 7 }) {
      Text(label).width('100%').fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#E7F1EF')
      TextInput({ text: value })
        .width('100%').height(42).fontSize(13).fontColor('#FFFFFF')
        .backgroundColor('#102A2B').borderRadius(10)
        .border({ width: 1, color: '#1B3A3B' }).onChange(changed)
    }
    .width('100%')
  }

  @Builder
  private styleChoiceRow() {
    Column({ space: 8 }) {
      Text('文案风格').width('100%').fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#E7F1EF')
      Row({ space: 8 }) {
        ForEach(this.styles, (item: string, index: number) => {
          Button(item)
            .layoutWeight(1)
            .height(38)
            .fontSize(11)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(this.styleIndex === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.styleIndex === index ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
            .backgroundColor(this.styleIndex === index ? '#16A87F' : '#13292B')
            .borderRadius(14)
            .stateEffect(true)
            .onClick(() => this.styleIndex = index)
        }, (item: string) => item)
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  private lengthChoiceRow() {
    Column({ space: 8 }) {
      Text('字数要求').width('100%').fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#E7F1EF')
      Row({ space: 8 }) {
        ForEach(this.lengths, (item: string, index: number) => {
          Button(item)
            .layoutWeight(1)
            .height(38)
            .fontSize(11)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(this.lengthIndex === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.lengthIndex === index ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
            .backgroundColor(this.lengthIndex === index ? '#16A87F' : '#13292B')
            .borderRadius(14)
            .stateEffect(true)
            .onClick(() => this.lengthIndex = index)
        }, (item: string) => item)
      }
      .width('100%')
    }
    .width('100%')
  }
}
