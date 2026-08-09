import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { CreativeResult } from '../model/WorkModel';
import {
  PPTConversationMessage,
  PPTConversationReply,
  PPTConversationService
} from '../service/PPTConversationService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct PPTChat {
  @State messages: PPTConversationMessage[] = [
    {
      role: 'assistant',
      content: '你好，我是PPT策划助手。先告诉我：你想做什么主题的PPT？'
    }
  ];
  @State inputText: string = '';
  @State sending: boolean = false;
  @State ready: boolean = false;
  @State generating: boolean = false;
  @State errorText: string = '';
  private service: PPTConversationService = new PPTConversationService();
  private workService: WorkService = WorkService.getInstance();

  private async sendMessage(): Promise<void> {
    const content: string = this.inputText.trim();
    if (!content || this.sending || this.generating) {
      return;
    }
    this.inputText = '';
    this.errorText = '';
    this.messages = [...this.messages, { role: 'user', content }];
    this.sending = true;
    try {
      const result: PPTConversationReply = await this.service.chat(this.messages);
      this.messages = [
        ...this.messages,
        { role: 'assistant', content: result.reply }
      ];
      this.ready = result.ready;
    } catch (error) {
      this.errorText = 'AI连接失败，请确认电脑代理和端口转发已启动。';
    } finally {
      this.sending = false;
    }
  }

  private async generatePpt(): Promise<void> {
    if (!this.ready || this.generating) {
      return;
    }
    this.generating = true;
    this.errorText = '';
    try {
      const result: CreativeResult = await this.service.generate(this.messages);
      const userContents: string[] = this.messages
        .filter((item: PPTConversationMessage) => item.role === 'user')
        .map((item: PPTConversationMessage) => item.content);
      this.workService.setSelectedOutputs([2]);
      this.workService.setCurrent(userContents.join('；'), result);
      router.pushUrl({ url: RouterPath.PPT });
    } catch (error) {
      this.errorText = 'PPT生成失败，请稍后重试。';
      promptAction.showToast({ message: this.errorText });
    } finally {
      this.generating = false;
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
          Text('AI PPT 对话助手')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_PRIMARY)
          Text('聊清需求，再生成真正的PPT')
            .fontSize(12)
            .fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(this.ready ? '可生成' : '沟通中')
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.ready ? AppTheme.SUCCESS : AppTheme.SECONDARY)
          .padding({ left: 10, right: 10, top: 7, bottom: 7 })
          .backgroundColor('#173247')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 12 })

      Scroll() {
        Column({ space: 12 }) {
          ForEach(this.messages, (message: PPTConversationMessage) => {
            Row() {
              if (message.role === 'user') {
                Blank()
              }
              Text(message.content)
                .constraintSize({ maxWidth: '82%' })
                .fontSize(15)
                .lineHeight(22)
                .fontColor(AppTheme.TEXT_PRIMARY)
                .padding(14)
                .backgroundColor(message.role === 'user' ? AppTheme.PRIMARY : '#172036')
                .borderRadius(18)
              if (message.role !== 'user') {
                Blank()
              }
            }
            .width('100%')
          }, (message: PPTConversationMessage, index: number) =>
            message.role + index.toString() + message.content)

          if (this.sending) {
            Row({ space: 10 }) {
              LoadingProgress().width(22).height(22).color(AppTheme.SECONDARY)
              Text('AI正在整理你的需求…')
                .fontSize(13)
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
            .padding(14)
          }

          if (this.errorText.length > 0) {
            Text(this.errorText)
              .width('100%')
              .fontSize(13)
              .fontColor('#FF8D9B')
              .padding(12)
              .backgroundColor('#321D2A')
              .borderRadius(14)
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: 820 })
        .padding({ left: 18, right: 18, bottom: 18 })
      }
      .layoutWeight(1)
      .width('100%')

      if (this.ready) {
        Button(this.generating ? '正在生成PPT…' : '确认需求并生成PPT')
          .width('92%')
          .constraintSize({ maxWidth: 760 })
          .height(48)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor(this.generating ? '#343B54' : AppTheme.PRIMARY)
          .enabled(!this.generating)
          .onClick(() => this.generatePpt())
      }

      Row({ space: 10 }) {
        TextInput({ text: this.inputText, placeholder: '回复AI，继续完善PPT需求' })
          .layoutWeight(1)
          .height(48)
          .fontSize(15)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .placeholderColor('#7F89A7')
          .backgroundColor('#151D30')
          .borderRadius(16)
          .onChange((value: string) => this.inputText = value)
          .onSubmit(() => this.sendMessage())
        Button('发送')
          .width(72)
          .height(48)
          .fontColor('#FFFFFF')
          .backgroundColor(this.inputText.trim().length > 0 ? AppTheme.PRIMARY : '#343B54')
          .enabled(this.inputText.trim().length > 0 && !this.sending && !this.generating)
          .onClick(() => this.sendMessage())
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 10, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
