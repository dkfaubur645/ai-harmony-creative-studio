import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { BottomNav } from '../components/BottomNav';
import { HybridAIService } from '../service/AIService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Profile {
  @State workCount: number = 0;
  @State apiOnline: boolean = false;
  @State apiLabel: string = '检测服务';
  private workService: WorkService = WorkService.getInstance();
  private aiService: HybridAIService = new HybridAIService();

  async aboutToAppear(): Promise<void> {
    this.workCount = this.workService.list().length;
    const status = await this.aiService.checkStatus();
    this.apiOnline = status.online;
    this.apiLabel = status.label;
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 14 }) {
          Row() {
            Column({ space: 3 }) {
              Text('我的')
                .fontSize(26)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text('管理作品与创作服务')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
            Text(this.apiOnline ? '服务在线' : '检查服务')
              .fontSize(11)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Medium)
              .fontColor(this.apiOnline ? AppTheme.SUCCESS : AppTheme.WARNING)
              .padding({ left: 11, right: 11, top: 7, bottom: 7 })
              .backgroundColor(this.apiOnline ? '#14352F' : '#3A2D1B')
              .borderRadius(14)
          }
          .width('100%')

          Row({ space: 15 }) {
            Text('AI')
              .width(62)
              .height(62)
              .fontSize(22)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center)
              .linearGradient({
                angle: 135,
                colors: [['#4B7CFF', 0.0], ['#A44BEA', 1.0]]
              })
              .borderRadius(20)
            Column({ space: 5 }) {
              Text('创意达人')
                .fontSize(20)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text('AI 鸿蒙创意工坊')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
              Text('HarmonyOS NEXT · 多模态创作')
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(18)
          .backgroundColor(AppTheme.SURFACE)
          .border({ width: 1, color: AppTheme.BORDER })
          .borderRadius(22)

          Row() {
            Column({ space: 5 }) {
              Text(this.workCount.toString())
                .fontSize(24)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('我的作品').fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
            }
            .layoutWeight(1)
            Column({ space: 5 }) {
              Text('4')
                .fontSize(24)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('创作能力').fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
            }
            .layoutWeight(1)
            Column({ space: 5 }) {
              Text('本机')
                .fontSize(20)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.SUCCESS)
              Text('作品存储').fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
            }
            .layoutWeight(1)
          }
          .width('100%')
          .padding({ top: 18, bottom: 18 })
          .backgroundColor('#11192A')
          .borderRadius(20)

          Column({ space: 0 }) {
            this.menuRow('库', '我的作品', '查看与管理已保存作品', () =>
              router.pushUrl({ url: RouterPath.WORKS }))
            Divider().color(AppTheme.BORDER).margin({ left: 58 })
            this.menuRow('创', '创作中心', '文案、图片、PPT、视频', () =>
              router.pushUrl({ url: RouterPath.CATEGORY }))
            Divider().color(AppTheme.BORDER).margin({ left: 58 })
            this.menuRow('i', '项目说明', 'HarmonyOS NEXT · ArkTS', () =>
              router.pushUrl({
                url: RouterPath.CHAT,
                params: { starter: '请介绍 AI 鸿蒙创意工坊的定位、技术架构与四个创作窗口。' }
              }))
          }
          .width('100%')
          .backgroundColor(AppTheme.SURFACE)
          .borderRadius(20)
        }
        .width('100%')
        .height('100%')
        .constraintSize({ maxWidth: 840 })
        .padding({ left: 18, right: 18, top: 14, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
      BottomNav({ active: 4 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }

  @Builder
  private menuRow(mark: string, title: string, subtitle: string, action: () => void) {
    Row({ space: 12 }) {
      Text(mark)
        .width(36)
        .height(36)
        .fontSize(15)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.SECONDARY)
        .textAlign(TextAlign.Center)
        .backgroundColor('#1A2B49')
        .borderRadius(12)
      Column({ space: 3 }) {
        Text(title).fontSize(15).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
        Text(subtitle).fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('进入').fontSize(11).fontFamily('HarmonyOS Sans').fontColor(AppTheme.SECONDARY)
    }
    .width('100%')
    .height(68)
    .padding({ left: 14, right: 14 })
    .onClick(action)
  }
}
