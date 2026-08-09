import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { ApiConfig } from '../common/ApiConfig';
import { RouterPath } from '../common/RouterConfig';
import { CreativeResult } from '../model/WorkModel';
import { HybridAIService, VideoTaskStatus } from '../service/AIService';
import { SpeechSynthesisListener, SpeechSynthesisService } from '../service/SpeechSynthesisService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Result {
  @State saved: boolean = false;
  @State saving: boolean = false;
  @State saveFailed: boolean = false;
  @State selectedOutput: number = 0;
  @State videoStatus: string = '';
  @State videoUrl: string = '';
  @State checkingVideo: boolean = false;
  @State speaking: boolean = false;
  private service: WorkService = WorkService.getInstance();
  private aiService: HybridAIService = new HybridAIService();
  private speechService: SpeechSynthesisService = new SpeechSynthesisService();
  private result: CreativeResult = this.service.getCurrentResult();
  private selectedOutputs: number[] = this.service.getSelectedOutputs();

  aboutToAppear(): void {
    this.selectedOutputs = this.service.getSelectedOutputs();
    if (this.selectedOutputs.length > 0) {
      this.selectedOutput = this.selectedOutputs[0];
    }
    this.videoStatus = this.result.videoStatus ?? '';
    this.videoUrl = this.result.videoUrl ?? '';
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
    const speechText: string = this.result.title + '。' + this.result.slogan + '。' + this.result.body;
    await this.speechService.speak(speechText, listener);
  }

  private hasOutput(output: number): boolean {
    return this.selectedOutputs.includes(output);
  }

  private async saveWork(): Promise<void> {
    if (this.saving || this.saved) {
      return;
    }
    this.saving = true;
    this.saveFailed = false;
    try {
      await this.service.saveCurrent();
      this.saved = true;
    } catch (error) {
      this.saveFailed = true;
    } finally {
      this.saving = false;
    }
  }

  private async refreshVideo(): Promise<void> {
    if (!this.result.videoTaskId || this.checkingVideo) {
      return;
    }
    this.checkingVideo = true;
    try {
      const status: VideoTaskStatus =
        await this.aiService.queryVideoStatus(this.result.videoTaskId);
      this.videoStatus = status.status;
      this.videoUrl = status.videoUrl;
      this.result.videoStatus = status.status;
      this.result.videoUrl = status.videoUrl;
      if (status.status === 'succeeded') {
        promptAction.showToast({ message: '视频生成完成' });
      }
    } catch (error) {
      promptAction.showToast({ message: '视频状态查询失败' });
    } finally {
      this.checkingVideo = false;
    }
  }

  private async openVideo(): Promise<void> {
    if (!this.videoUrl) {
      return;
    }
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    try {
      await context.startAbility({
        action: 'ohos.want.action.viewData',
        uri: ApiConfig.getDownloadUrl(this.videoUrl)
      });
    } catch (error) {
      promptAction.showToast({ message: '无法打开视频链接' });
    }
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Button('‹')
          .width(42)
          .height(42)
          .fontSize(28)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor('#172036')
          .borderRadius(14)
          .onClick(() => router.back())
        Column({ space: 3 }) {
          Text('创作结果').fontSize(22).fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
          Text('文案 · 海报 · PPT · 视频').fontSize(12).fontFamily('HarmonyOS Sans')
            .fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(this.saved ? '已保存' : (this.saveFailed ? '保存失败' : (this.saving ? '保存中' : '待保存')))
          .fontSize(13)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(this.saved ? AppTheme.SUCCESS : AppTheme.WARNING)
          .padding({ left: 10, right: 10, top: 7, bottom: 7 })
          .backgroundColor(this.saved ? '#17372F' : '#3A3020')
          .borderRadius(12)
          .onClick(() => this.saveWork())
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 12 })

      Scroll() {
        Column({ space: 18 }) {
          Row({ space: 8 }) {
            Text('完成').fontColor(AppTheme.SUCCESS).fontSize(13).fontFamily('HarmonyOS Sans')
            Text('AI 团队已完成全部创作').fontColor(AppTheme.TEXT_PRIMARY)
              .fontSize(16).fontFamily('HarmonyOS Sans')
          }
          .width('100%')
          .padding(14)
          .borderRadius(16)
          .backgroundColor('#263C46')

          Stack({ alignContent: Alignment.BottomStart }) {
            Image($r('app.media.ppt_finale'))
              .width('100%')
              .aspectRatio(1.67)
              .objectFit(ImageFit.Cover)
              .borderRadius(AppTheme.RADIUS_CARD)
            Column({ space: 4 }) {
              Text(this.result.title)
                .fontSize(21)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .maxLines(2)
              Text(this.result.slogan)
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#DDE6FF')
                .maxLines(2)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(16)
            .linearGradient({ angle: 90, colors: [['#E6000000', 0.0], ['#00000000', 1.0]] })
          }
          .width('100%')
          .borderRadius(AppTheme.RADIUS_CARD)

          Row({ space: 8 }) {
            if (this.hasOutput(0)) {
              Button('文案')
                .layoutWeight(1)
                .height(42)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.selectedOutput === 0 ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
                .backgroundColor(this.selectedOutput === 0 ? AppTheme.PRIMARY : '#151B2B')
                .onClick(() => this.selectedOutput = 0)
            }
            if (this.hasOutput(1)) {
              Button('海报')
                .layoutWeight(1)
                .height(42)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.selectedOutput === 1 ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
                .backgroundColor(this.selectedOutput === 1 ? AppTheme.PRIMARY : '#151B2B')
                .onClick(() => this.selectedOutput = 1)
            }
            if (this.hasOutput(2)) {
              Button('PPT')
                .layoutWeight(1)
                .height(42)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.selectedOutput === 2 ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
                .backgroundColor(this.selectedOutput === 2 ? AppTheme.PRIMARY : '#151B2B')
                .onClick(() => this.selectedOutput = 2)
            }
            if (this.hasOutput(3)) {
              Button('视频')
                .layoutWeight(1)
                .height(42)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.selectedOutput === 3 ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
                .backgroundColor(this.selectedOutput === 3 ? AppTheme.PRIMARY : '#151B2B')
                .onClick(() => this.selectedOutput = 3)
            }
          }
          .width('100%')

          if (this.selectedOutput === 0) {
            Column({ space: 10 }) {
              Text('AI 文案').fontSize(13).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
              Text(this.result.title).fontSize(23).fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
              Text(this.result.slogan).fontSize(15).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
              Divider().color('#3D456A')
              Text(this.result.body).fontSize(14).fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY).lineHeight(23)
              Button(this.speaking ? '停止朗读' : '朗读文案')
                .width('100%')
                .height(44)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#FFFFFF')
                .backgroundColor(this.speaking ? '#3D456A' : '#245DA0')
                .onClick(() => this.toggleSpeech())
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(20)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.GLASS)
          } else if (this.selectedOutput === 1) {
            Column({ space: 12 }) {
              Image(this.result.posterUrl ?
                ApiConfig.getDownloadUrl(this.result.posterUrl) : $r('app.media.ppt_demo'))
                .width('100%')
                .aspectRatio(1.78)
                .objectFit(ImageFit.Cover)
                .borderRadius(16)
              Text(this.result.posterUrl ? 'AI海报已生成' : '海报视觉方案')
                .fontSize(18)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text(this.result.posterDescription).fontSize(14).fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY).lineHeight(22)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(18)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.GLASS)
          } else if (this.selectedOutput === 2) {
            Column({ space: 12 }) {
              Text(this.result.slides.length.toString() + '页路演结构')
                .fontSize(18).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
              Text('已生成完整标题与摘要，可进入PPT页面逐页查看。')
                .fontSize(14)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
              Button('查看' + this.result.slides.length.toString() + '页 PPT')
                .width('100%')
                .height(46)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#FFFFFF')
                .backgroundColor(AppTheme.PRIMARY)
                .onClick(() => router.pushUrl({ url: RouterPath.PPT }))
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(20)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.GLASS)
          } else {
            Column({ space: 12 }) {
              Row({ space: 10 }) {
                Text('视频').fontSize(12).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
                Text('视频分镜脚本').fontSize(18).fontFamily('HarmonyOS Sans')
                  .fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
              }
              Text(this.result.videoScript).fontSize(14).fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY).lineHeight(23)
              if (this.result.videoTaskId) {
                Text('视频状态：' + (this.videoStatus || 'queued'))
                  .fontSize(13)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(this.videoStatus === 'succeeded' ? AppTheme.SUCCESS : AppTheme.SECONDARY)
                if (this.videoStatus === 'succeeded' && this.videoUrl) {
                  Button('播放生成视频')
                    .width('100%')
                    .height(46)
                    .fontFamily('HarmonyOS Sans')
                    .fontColor('#FFFFFF')
                    .backgroundColor(AppTheme.PRIMARY)
                    .onClick(() => this.openVideo())
                } else {
                  Button(this.checkingVideo ? '正在查询…' : '刷新生成状态')
                    .width('100%')
                    .height(46)
                    .fontFamily('HarmonyOS Sans')
                    .fontColor('#FFFFFF')
                    .backgroundColor('#353B5C')
                    .enabled(!this.checkingVideo)
                    .onClick(() => this.refreshVideo())
                }
              } else {
                Text('未创建真实视频任务，请确认已配置火山方舟Key。')
                  .fontSize(13)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(AppTheme.WARNING)
              }
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(20)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.GLASS)
          }

          Blank().height(20)
        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .padding({ left: 20, right: 20 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)

      Row({ space: 12 }) {
        Button(this.saved ? '查看作品库' : (this.saving ? '正在保存…' : '保存作品'))
          .layoutWeight(1)
          .height(52)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor('#353B5C')
          .enabled(!this.saving)
          .onClick(() => {
            if (this.saved) {
              router.pushUrl({ url: RouterPath.WORKS });
            } else {
              this.saveWork();
            }
          })
        Button('再次创作')
          .layoutWeight(1)
          .height(52)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor(AppTheme.PRIMARY)
          .onClick(() => router.pushUrl({ url: RouterPath.CREATE }))
      }
      .width('90%')
      .constraintSize({ maxWidth: 760 })
      .margin({ top: 8, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
