import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { ApiConfig } from '../common/ApiConfig';
import { CreativeTask, HybridAIService } from '../service/AIService';
import { FileExportService } from '../service/FileExportService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct ImagePage {
  @State prompt: string = '未来城市，赛博朋克，夜景';
  @State styleIndex: number = 2;
  @State ratioIndex: number = 0;
  @State generating: boolean = false;
  @State exporting: boolean = false;
  @State imageUrl: string = '';
  @State saved: boolean = false;
  @State contextConnected: boolean = false;
  private styles: string[] = ['写实', '二次元', '科幻', '水彩', '油画'];
  private ratios: string[] = ['1:1', '16:9', '9:16', '4:3'];
  private service: HybridAIService = new HybridAIService();
  private exportService: FileExportService = new FileExportService();
  private workService: WorkService = WorkService.getInstance();

  aboutToAppear(): void {
    this.contextConnected = this.workService.hasCurrentContext();
    if (this.workService.hasCurrentContext()) {
      this.prompt = this.workService.getCurrentPrompt();
      if (this.workService.hasCurrentResult()) {
        this.prompt = this.workService.getCurrentResult().posterDescription;
        this.imageUrl = this.workService.getCurrentResult().posterUrl ?? '';
      }
    }
  }

  private async generate(): Promise<void> {
    if (!this.prompt.trim() || this.generating) {
      return;
    }
    this.generating = true;
    if (!this.workService.hasCurrentContext()) {
      this.workService.startContext(this.prompt);
      this.contextConnected = true;
    }
    const instruction: string = this.prompt + '，' + this.styles[this.styleIndex] +
      '风格，画面比例' + this.ratios[this.ratioIndex];
    const requestText: string = this.workService.buildLinkedPrompt(instruction);
    try {
      const task: CreativeTask = await this.service.createTask(requestText, [1]);
      this.imageUrl = task.result.posterUrl ?? '';
      if (!this.imageUrl) {
        throw new Error('图片模型未返回真实图片');
      }
      this.workService.includeOutput(1);
      this.workService.updateCurrentResult(task.result);
      this.saved = false;
    } catch (error) {
      promptAction.showToast({ message: '图片生成失败，请稍后重试' });
    } finally {
      this.generating = false;
    }
  }

  private async save(): Promise<void> {
    if (!this.imageUrl || this.saved) {
      return;
    }
    await this.workService.saveCurrent();
    this.saved = true;
    promptAction.showToast({ message: '图片作品已保存' });
  }

  private async exportImage(): Promise<void> {
    if (!this.imageUrl || this.exporting) {
      promptAction.showToast({ message: '请先生成真实图片' });
      return;
    }
    this.exporting = true;
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    try {
      await this.exportService.saveRemoteFile(
        context,
        ApiConfig.getDownloadUrl(this.imageUrl),
        'AI鸿蒙创意图片_' + Date.now().toString() + '.png'
      );
      promptAction.showToast({ message: '图片已保存到所选位置' });
    } catch (error) {
      promptAction.showToast({ message: '图片保存失败或已取消' });
    } finally {
      this.exporting = false;
    }
  }

  private resultImage(): Resource | string {
    return this.imageUrl ? ApiConfig.getDownloadUrl(this.imageUrl) : $r('app.media.ppt_demo');
  }

  private startNewProject(): void {
    this.workService.startContext('');
    this.prompt = '';
    this.imageUrl = '';
    this.saved = false;
    this.contextConnected = false;
  }

  build() {
    Column() {
      this.header()
      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 14 }) {
            this.sectionTitle('描述你的想法')
            TextArea({ text: this.prompt, placeholder: '描述你想生成的图片' })
              .width('100%').height(92).fontSize(13).fontColor('#FFFFFF')
              .backgroundColor('#24132A').borderRadius(12).padding(12)
              .onChange((value: string) => this.prompt = value)
            this.sectionTitle('选择风格')
            this.styleChoiceRow()
            this.sectionTitle('图片比例')
            this.ratioChoiceRow()
            Button(this.generating ? '正在生成图片…' : '生成图片')
              .width('100%').height(48).fontSize(15).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF').backgroundColor(this.generating ? '#5A3263' : '#A83EED')
              .borderRadius(14).enabled(!this.generating).onClick(() => this.generate())
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#1C1022')
          .border({ width: 1, color: '#43204E' })
          .borderRadius(18)

          Column({ space: 10 }) {
            Text(this.imageUrl ? '生成结果' : '图片预览')
              .width('100%').fontSize(14).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
            if (this.imageUrl) {
              Image(this.resultImage())
                .width('100%').aspectRatio(1.5).objectFit(ImageFit.Cover)
                .borderRadius(14)
              Row({ space: 8 }) {
                Button(this.exporting ? '正在保存…' : '保存图片')
                  .layoutWeight(1).height(42).fontSize(11).fontFamily('HarmonyOS Sans')
                  .fontColor('#FFFFFF').backgroundColor('#372040')
                  .enabled(!this.exporting).stateEffect(true).onClick(() => this.exportImage())
                Button('重新生成').layoutWeight(1).height(42).fontSize(11).fontFamily('HarmonyOS Sans')
                  .fontColor('#FFFFFF').backgroundColor('#372040')
                  .stateEffect(true).onClick(() => this.generate())
              }
            } else {
              Column({ space: 8 }) {
                Text('图')
                  .fontSize(24).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
                  .fontColor('#D88CFF')
                Text('填写描述并选择风格后生成图片')
                  .fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#B9A7BF')
              }
              .width('100%').height(118).justifyContent(FlexAlign.Center)
              .backgroundColor('#24132A').borderRadius(14)
            }
            Button(this.saved ? '已保存到作品库' : '保存作品')
              .width('100%').height(40).fontSize(11).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF')
              .backgroundColor(this.imageUrl && !this.saved ? '#7531A0' : '#3A2940')
              .enabled(this.imageUrl.length > 0 && !this.saved)
              .stateEffect(true).onClick(() => this.save())
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#1B1020')
          .borderRadius(18)
        }
        .width('100%')
        .constraintSize({ maxWidth: 900 })
        .padding({ left: 16, right: 16, top: 8, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#120916')
  }

  @Builder
  private header() {
    Row() {
      Button('‹').width(40).height(40).fontSize(26).fontColor('#FFFFFF')
        .fontFamily('HarmonyOS Sans')
        .backgroundColor(Color.Transparent).onClick(() => router.back())
      Text('AI 图片').layoutWeight(1).fontSize(18).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF').textAlign(TextAlign.Center)
      Button('新建')
        .width(64).height(34).fontSize(11).fontFamily('HarmonyOS Sans')
        .fontColor('#D88CFF').backgroundColor('#2A1731').borderRadius(12)
        .stateEffect(true).onClick(() => this.startNewProject())
    }
    .width('100%').height(58).padding({ left: 8, right: 8 })
  }

  @Builder
  private sectionTitle(title: string) {
    Text(title).width('100%').fontSize(12).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#F4E8F8')
  }

  @Builder
  private styleChoiceRow() {
    Row({ space: 6 }) {
      ForEach(this.styles, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.styleIndex === index ? '#FFFFFF' : '#B9A7BF')
          .backgroundColor(this.styleIndex === index ? '#7C34B1' : '#26172C')
          .borderRadius(10).stateEffect(true).onClick(() => this.styleIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }

  @Builder
  private ratioChoiceRow() {
    Row({ space: 6 }) {
      ForEach(this.ratios, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.ratioIndex === index ? '#FFFFFF' : '#B9A7BF')
          .backgroundColor(this.ratioIndex === index ? '#7C34B1' : '#26172C')
          .borderRadius(10).stateEffect(true).onClick(() => this.ratioIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }
}
