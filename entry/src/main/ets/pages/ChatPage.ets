import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { ChatReply, HybridAIService } from '../service/AIService';
import { ConversationMessage, ConversationService } from '../service/ConversationService';
import { WorkService } from '../service/WorkService';

interface ChatMessage {
  role: string;
  content: string;
  sources?: string[];
}

@Entry
@Component
struct ChatPage {
  @State inputText: string = '';
  @State sending: boolean = false;
  @State useKnowledge: boolean = true;
  @State conversationId: number = 0;
  @State messages: ChatMessage[] = [
    { role: 'assistant', content: '你好，我是AI助手。有什么问题都可以问我，我会尽力帮助你。' }
  ];
  private service: HybridAIService = new HybridAIService();
  private conversationService: ConversationService = new ConversationService();
  private workService: WorkService = WorkService.getInstance();

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string | number>;
    if (params && params['starter']) {
      this.inputText = params['starter'] as string;
    }
    if (params && typeof params['conversationId'] === 'number') {
      this.loadHistory(params['conversationId'] as number);
    }
  }

  private fill(text: string): void {
    this.inputText = text;
  }

  private getCreativeContext(): string {
    const userMessages: string[] = [];
    for (let index: number = this.messages.length - 1; index >= 0 && userMessages.length < 3; index--) {
      if (this.messages[index].role === 'user') {
        userMessages.unshift(this.messages[index].content);
      }
    }
    const context: string = userMessages.join('；');
    return context.length > 450 ? context.substring(0, 450) : context;
  }

  private continueCollaborativeCreation(): void {
    const context: string = this.getCreativeContext();
    if (context.length === 0) {
      return;
    }
    this.workService.startContext(context);
    router.pushUrl({ url: RouterPath.CATEGORY });
  }

  private startNewConversation(): void {
    this.conversationId = 0;
    this.messages = [
      { role: 'assistant', content: '新对话已开始。告诉我你想创作什么吧。' }
    ];
  }

  private async loadHistory(conversationId: number): Promise<void> {
    this.sending = true;
    try {
      const detail = await this.conversationService.detail(conversationId);
      this.conversationId = detail.conversationId;
      this.messages = detail.messages.map((item: ConversationMessage) => {
        const restored: ChatMessage = { role: item.role, content: item.content };
        return restored;
      });
    } catch (error) {
      this.messages = [
        { role: 'assistant', content: '历史对话恢复失败，请返回后重新选择。' }
      ];
    } finally {
      this.sending = false;
    }
  }

  private async send(): Promise<void> {
    const content: string = this.inputText.trim();
    if (!content || this.sending) {
      return;
    }
    this.inputText = '';
    this.messages = [...this.messages, { role: 'user', content: content }];
    this.sending = true;
    try {
      const reply: ChatReply = await this.service.chat(content, this.conversationId, this.useKnowledge);
      this.conversationId = reply.conversationId;
      this.messages = [...this.messages, {
        role: 'assistant',
        content: reply.answer,
        sources: reply.sources
      }];
    } catch (error) {
      this.messages = [...this.messages, { role: 'assistant', content: '服务暂时不可用，请稍后重试。' }];
    } finally {
      this.sending = false;
    }
  }

  build() {
    Column() {
      this.header('AI 对话')
      Column({ space: 12 }) {
        Row({ space: 12 }) {
          Text('AI')
            .width(48)
            .height(48)
            .fontSize(18)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .textAlign(TextAlign.Center)
            .linearGradient({
              angle: 135,
              colors: [['#5268FF', 0.0], ['#8A4DFF', 1.0]]
            })
            .borderRadius(16)
          Column({ space: 3 }) {
            Text('你好，我是 AI 创作助手')
              .fontSize(17)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text('说出目标，我会整理思路并完成创作')
              .fontSize(11)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.TEXT_SECONDARY)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .constraintSize({ minWidth: 0 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#10192B')
        .border({ width: 1, color: '#253454' })
        .borderRadius(20)

        Grid() {
          ForEach(['产品推广方案', '文章观点分析', '创意灵感', '学习计划'], (item: string) => {
            GridItem() {
              Button(item)
                .width('100%')
                .height(40)
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#DCE6FA')
                .backgroundColor('#151F32')
                .border({ width: 1, color: '#24334F' })
                .borderRadius(13)
                .stateEffect(true)
                .onClick(() => this.fill(item))
            }
          }, (item: string) => item)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(8)
        .rowsGap(8)
        .width('100%')
        .height(88)

        Row({ space: 8 }) {
          Button('管理资料')
            .height(34)
            .fontSize(11)
            .fontFamily('HarmonyOS Sans')
            .fontColor(AppTheme.SECONDARY)
            .backgroundColor('#122337')
            .borderRadius(12)
            .stateEffect(true)
            .onClick(() => router.pushUrl({ url: RouterPath.KNOWLEDGE }))
          Blank()
          Text(this.useKnowledge ? '知识库已开启' : '知识库已关闭')
            .fontSize(11)
            .fontFamily('HarmonyOS Sans')
            .fontColor(this.useKnowledge ? AppTheme.SECONDARY : AppTheme.TEXT_SECONDARY)
          Toggle({ type: ToggleType.Switch, isOn: this.useKnowledge })
            .selectedColor(AppTheme.PRIMARY)
            .onChange((value: boolean) => this.useKnowledge = value)
        }
        .width('100%')

        Button(this.getCreativeContext().length > 0
          ? '使用当前需求开始协同创作  →'
          : '输入需求后即可启动四窗协作')
          .width('100%')
          .height(42)
          .fontSize(11)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getCreativeContext().length > 0 ? '#FFFFFF' : '#A8B2C8')
          .backgroundColor(this.getCreativeContext().length > 0 ? AppTheme.PRIMARY : '#31384E')
          .borderRadius(14)
          .enabled(this.getCreativeContext().length > 0)
          .stateEffect(true)
          .onClick(() => this.continueCollaborativeCreation())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 10 })

      List({ space: 10 }) {
        ForEach(this.messages, (message: ChatMessage) => {
          ListItem() {
            Row() {
              if (message.role === 'user') {
                Blank()
              }
              Column({ space: 7 }) {
                Text(message.role === 'user' ? '我' : 'AI 助手')
                  .fontSize(10)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(message.role === 'user' ? '#E8EBFF' : AppTheme.SECONDARY)
                Text(message.content)
                  .width('100%')
                  .fontSize(14)
                  .fontFamily('HarmonyOS Sans')
                  .lineHeight(22)
                  .fontColor('#F5F8FF')
                if (message.sources && message.sources.length > 0) {
                  Flex({ wrap: FlexWrap.Wrap }) {
                    ForEach(message.sources, (source: string) => {
                      Text('资料 · ' + source)
                        .fontSize(10)
                        .fontFamily('HarmonyOS Sans')
                        .fontColor(AppTheme.SECONDARY)
                        .padding({ left: 9, right: 9, top: 5, bottom: 5 })
                        .margin({ right: 6, bottom: 4 })
                        .backgroundColor('#173247')
                        .borderRadius(12)
                    }, (source: string) => source)
                  }
                  .width('100%')
                }
              }
              .constraintSize({ minWidth: 0, maxWidth: '82%' })
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 14, right: 14, top: 11, bottom: 12 })
              .backgroundColor(message.role === 'user' ? '#5366F5' : '#121C2D')
              .border({ width: 1, color: message.role === 'user' ? '#7180FF' : '#24334F' })
              .borderRadius(message.role === 'user'
                ? { topLeft: 18, topRight: 6, bottomLeft: 18, bottomRight: 18 }
                : { topLeft: 6, topRight: 18, bottomLeft: 18, bottomRight: 18 })
              if (message.role !== 'user') {
                Blank()
              }
            }
            .width('100%')
          }
        }, (message: ChatMessage, index: number) => message.role + index.toString())

        if (this.sending) {
          ListItem() {
            Row({ space: 9 }) {
              LoadingProgress().width(18).height(18).color(AppTheme.SECONDARY)
              Text('AI 正在思考…')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
            .padding(12)
          }
        }
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })
      .edgeEffect(EdgeEffect.Spring)

      Row({ space: 9 }) {
        TextInput({ text: this.inputText, placeholder: '输入你的问题…' })
          .layoutWeight(1)
          .constraintSize({ minWidth: 0 })
          .height(50)
          .fontSize(14)
          .fontFamily('HarmonyOS Sans')
          .fontColor('#FFFFFF')
          .placeholderColor('#7D879D')
          .backgroundColor('#121C2D')
          .border({ width: 1, color: this.inputText.length > 0 ? '#5366F5' : '#263451' })
          .borderRadius(17)
          .onChange((value: string) => this.inputText = value)
          .onSubmit(() => this.send())
        Button(this.sending ? '生成中' : '发送')
          .width(68)
          .height(50)
          .fontSize(13)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor(this.inputText.trim().length > 0 && !this.sending ? AppTheme.PRIMARY : '#31384E')
          .borderRadius(17)
          .enabled(this.inputText.trim().length > 0 && !this.sending)
          .stateEffect(true)
          .onClick(() => this.send())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 30 })
      .backgroundColor('#070D17')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#040A12')
  }

  @Builder
  private header(title: string) {
    Row() {
      Button('‹')
        .width(40)
        .height(40)
        .fontSize(26)
        .fontColor('#FFFFFF')
        .backgroundColor(Color.Transparent)
        .onClick(() => router.back())
      Text(title)
        .layoutWeight(1)
        .constraintSize({ minWidth: 0 })
        .fontSize(18)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
      Button('历史')
        .width(54)
        .height(36)
        .fontSize(11)
        .fontFamily('HarmonyOS Sans')
        .fontColor('#4CE5E8')
        .backgroundColor('#112033')
        .borderRadius(12)
        .padding(0)
        .stateEffect(true)
        .onClick(() => router.pushUrl({ url: RouterPath.CHAT_HISTORY }))
      Button('新对话')
        .width(64)
        .height(36)
        .fontSize(11)
        .fontFamily('HarmonyOS Sans')
        .fontColor('#AEB9D4')
        .backgroundColor('#151D2C')
        .borderRadius(12)
        .padding(0)
        .stateEffect(true)
        .onClick(() => this.startNewConversation())
    }
    .width('100%')
    .height(60)
    .padding({ left: 8, right: 8 })
    .border({ width: { bottom: 1 }, color: '#192439' })
  }
}
