import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { ConversationService, ConversationSummary } from '../service/ConversationService';

@Entry
@Component
struct ChatHistoryPage {
  @State loading: boolean = true;
  @State errorText: string = '';
  @State conversations: ConversationSummary[] = [];
  private service: ConversationService = new ConversationService();

  aboutToAppear(): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    this.loading = true;
    this.errorText = '';
    try {
      this.conversations = await this.service.list();
    } catch (error) {
      this.errorText = '历史对话读取失败，请检查服务连接';
    } finally {
      this.loading = false;
    }
  }

  private openConversation(item: ConversationSummary): void {
    router.pushUrl({
      url: RouterPath.CHAT,
      params: { conversationId: item.id }
    });
  }

  build() {
    Column() {
      Row() {
        Button('‹')
          .width(40).height(40).fontSize(26).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF')
          .backgroundColor(Color.Transparent).onClick(() => router.back())
        Text('历史对话')
          .layoutWeight(1).fontSize(18).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF').textAlign(TextAlign.Center)
        Text(this.conversations.length.toString() + ' 条')
          .width(48).fontSize(10).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
      }
      .width('100%').height(60).padding({ left: 8, right: 8 })
      .border({ width: { bottom: 1 }, color: '#192439' })

      if (this.loading) {
        Column({ space: 12 }) {
          LoadingProgress().width(32).height(32).color(AppTheme.SECONDARY)
          Text('正在读取历史对话').fontSize(12).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
      } else if (this.errorText.length > 0) {
        Column({ space: 14 }) {
          Text(this.errorText).fontSize(13).fontFamily('HarmonyOS Sans').fontColor('#FF9CA6')
          Button('重新加载')
            .height(42).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF').backgroundColor(AppTheme.PRIMARY)
            .borderRadius(14).onClick(() => this.refresh())
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
      } else if (this.conversations.length === 0) {
        Column({ space: 12 }) {
          Text('AI')
            .width(68).height(68).fontSize(20).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF').textAlign(TextAlign.Center)
            .backgroundColor('#192B48').borderRadius(22)
          Text('还没有历史对话')
            .fontSize(20).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
          Text('完成第一次提问后，会话会自动保存在这里')
            .fontSize(12).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
          Button('开始第一次对话')
            .height(44)
            .fontSize(13)
            .fontFamily('HarmonyOS Sans')
            .fontColor('#FFFFFF')
            .backgroundColor(AppTheme.PRIMARY)
            .borderRadius(14)
            .stateEffect(true)
            .onClick(() => router.pushUrl({ url: RouterPath.CHAT }))
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: 10 }) {
          ForEach(this.conversations, (item: ConversationSummary) => {
            ListItem() {
              Column({ space: 7 }) {
                Row({ space: 8 }) {
                  Text(item.title)
                    .layoutWeight(1).constraintSize({ minWidth: 0 })
                    .fontSize(15).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(item.messageCount.toString() + ' 条消息')
                    .fontSize(10).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
                }
                Text(item.preview)
                  .width('100%').fontSize(11).fontFamily('HarmonyOS Sans').lineHeight(18)
                  .fontColor(AppTheme.TEXT_SECONDARY)
                  .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%').alignItems(HorizontalAlign.Start)
              .padding(15).backgroundColor('#111A29').borderRadius(16)
              .onClick(() => this.openConversation(item))
            }
          }, (item: ConversationSummary) => item.id.toString())
        }
        .width('100%').layoutWeight(1)
        .padding({ left: 16, right: 16, top: 16, bottom: 28 })
      }
    }
    .width('100%').height('100%').backgroundColor('#040A12')
  }
}
