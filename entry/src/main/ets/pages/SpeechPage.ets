import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { SpeechSynthesisListener, SpeechSynthesisService } from '../service/SpeechSynthesisService';

@Entry
@Component
struct SpeechPage {
  @State content: string = '欢迎使用 AI 鸿蒙创意工坊。输入文案后，点击开始朗读即可试听。';
  @State speaking: boolean = false;
  @State preparing: boolean = false;
  @State statusText: string = '华为 Core Speech Kit';
  private speechService: SpeechSynthesisService = new SpeechSynthesisService();

  aboutToDisappear(): void {
    this.speechService.release();
  }

  private async toggleSpeech(): Promise<void> {
    if (this.speaking) {
      this.speechService.stop();
      return;
    }
    if (!this.content.trim()) {
      promptAction.showToast({ message: '请先输入要朗读的文字' });
      return;
    }
    this.preparing = true;
    this.statusText = '正在准备语音…';
    const listener: SpeechSynthesisListener = {
      onStart: () => {
        this.preparing = false;
        this.speaking = true;
        this.statusText = '正在朗读';
      },
      onComplete: () => {
        this.preparing = false;
        this.speaking = false;
        this.statusText = '朗读完成';
      },
      onStop: () => {
        this.preparing = false;
        this.speaking = false;
        this.statusText = '已停止';
      },
      onError: (message: string) => {
        this.preparing = false;
        this.speaking = false;
        this.statusText = '语音不可用';
        promptAction.showToast({ message: message });
      }
    };
    await this.speechService.speak(this.content, listener);
  }

  build() {
    Column() {
      Row() {
        Button('‹')
          .width(42).height(42).fontSize(28).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor(Color.Transparent)
          .onClick(() => router.back())
        Column({ space: 3 }) {
          Text('语音合成')
            .fontSize(20).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
          Text('文字转语音 · 系统能力')
            .fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        Text(this.speaking ? '播报中' : '可使用')
          .fontSize(11)
          .fontFamily('HarmonyOS Sans')
          .fontColor(this.speaking ? '#FFFFFF' : AppTheme.SUCCESS)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor(this.speaking ? AppTheme.PRIMARY : '#17372F')
          .borderRadius(12)
      }
      .width('100%')
      .height(64)
      .padding({ left: 10, right: 18 })

      Scroll() {
        Column({ space: 18 }) {
          Column({ space: 8 }) {
            Text('华为端侧语音能力')
              .fontSize(12).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
            Text('让生成的创意文案直接开口')
              .fontSize(26).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
              .maxLines(2)
            Text('支持最长 10000 字中文朗读，无需额外配置第三方语音 Key。')
              .fontSize(13).fontFamily('HarmonyOS Sans').lineHeight(21).fontColor(AppTheme.TEXT_SECONDARY)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(20)
          .backgroundColor('#171E38')
          .border({ width: 1, color: '#334A83' })
          .borderRadius(22)

          Column({ space: 12 }) {
            Row() {
              Text('朗读内容')
                .fontSize(16).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text(this.content.length.toString() + ' / 10000')
                .fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
            TextArea({ text: this.content, placeholder: '输入或粘贴需要朗读的文案…' })
              .width('100%')
              .height(250)
              .fontSize(15)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .placeholderColor('#65708C')
              .backgroundColor('#0C1222')
              .border({ width: 1, color: '#28344F' })
              .borderRadius(16)
              .padding(16)
              .maxLength(10000)
              .onChange((value: string) => this.content = value)
            Row({ space: 9 }) {
              Text('普通话')
                .fontSize(12).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF')
                .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                .backgroundColor('#2E57A0').borderRadius(12)
              Text('自然语速')
                .fontSize(12).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
                .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                .backgroundColor('#171F32').borderRadius(12)
              Blank()
              Text(this.statusText)
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor(this.speaking ? AppTheme.SECONDARY : AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(18)
          .backgroundColor(AppTheme.GLASS)
          .borderRadius(20)

          Button(this.preparing ? '正在准备…' : (this.speaking ? '停止朗读' : '开始朗读'))
            .width('100%')
            .height(54)
            .fontSize(16)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor(this.speaking ? '#3B4565' : AppTheme.PRIMARY)
            .borderRadius(17)
            .enabled(!this.preparing)
            .stateEffect(true)
            .onClick(() => this.toggleSpeech())
        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .padding({ left: 18, right: 18, bottom: 36 })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
