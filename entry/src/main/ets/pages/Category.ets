import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { BottomNav } from '../components/BottomNav';
import { FunctionCard } from '../components/FunctionCard';
import { WorkCard } from '../components/WorkCard';
import { WorkItem } from '../model/WorkModel';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Category {
  @State recentWorks: WorkItem[] = [];
  private workService: WorkService = WorkService.getInstance();

  aboutToAppear(): void {
    this.recentWorks = this.workService.list();
    const params = router.getParams() as Record<string, string>;
    if (params && params['category']) {
      this.openCreate(Number(params['category']));
    }
  }

  private openCreate(category: number): void {
    const routes: string[] = [
      RouterPath.COPY,
      RouterPath.IMAGE,
      RouterPath.PPT_STUDIO,
      RouterPath.VIDEO
    ];
    router.pushUrl({ url: routes[category] ?? RouterPath.COPY });
  }

  private openAssistant(starter: string): void {
    router.pushUrl({
      url: RouterPath.CHAT,
      params: { starter: starter }
    });
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 16 }) {
          Row() {
            Column({ space: 3 }) {
              Text('创作')
                .fontSize(26)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text('让 AI 服务完成创意')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
            Text('AI')
              .width(38)
              .height(38)
              .fontSize(18)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.SECONDARY)
              .textAlign(TextAlign.Center)
              .backgroundColor(AppTheme.SURFACE_LIGHT)
              .borderRadius(13)
          }
          .width('100%')

          Stack({ alignContent: Alignment.Start }) {
            Image($r('app.media.ppt_agent'))
              .width('100%')
              .height(116)
              .objectFit(ImageFit.Cover)
            Row()
              .width('100%')
              .height('100%')
              .linearGradient({
                angle: 0,
                colors: [['#F3221854', 0.0], ['#9424487C', 0.58], ['#111A31', 1.0]]
              })
            Column({ space: 7 }) {
              Text('智能创作助手')
                .fontSize(20)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('输入你的需求，AI 将为你自动规划并生成')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#CDD8F4')
              Text('需求沟通  →  内容生成  →  作品保存')
                .fontSize(10)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 20, right: 20 })
          }
          .width('100%')
          .height(116)
          .borderRadius(20)
          .clip(true)
          .onClick(() => router.pushUrl({ url: RouterPath.AGENT }))

          Column({ space: 12 }) {
            Row() {
              Text('选择创作类型')
                .fontSize(19)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text('四窗共享上下文')
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SECONDARY)
            }
            .width('100%')

            Grid() {
              GridItem() {
                FunctionCard({ icon: '文', title: 'AI 文案', subtitle: '文章 / 营销 / 脚本',
                  onTap: () => this.openCreate(0) })
              }
              GridItem() {
                FunctionCard({ icon: '图', title: 'AI 图片', subtitle: '海报 / 配图 / 视觉',
                  onTap: () => this.openCreate(1) })
              }
              GridItem() {
                FunctionCard({ icon: '演', title: 'AI PPT', subtitle: '提纲 / 排版 / 导出',
                  onTap: () => this.openCreate(2) })
              }
              GridItem() {
                FunctionCard({ icon: '影', title: 'AI 视频', subtitle: '脚本 / 分镜 / 生成',
                  onTap: () => this.openCreate(3) })
              }
            }
            .columnsTemplate('1fr 1fr')
            .rowsGap(10)
            .columnsGap(10)
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)

          Column({ space: 12 }) {
            Row() {
              Text('更多 AI 工具')
                .fontSize(19)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text('8 项扩展能力')
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SECONDARY)
            }
            .width('100%')

            this.toolRow('声', '语音合成', '文字转语音与系统播报', '已接通', true,
              () => router.pushUrl({ url: RouterPath.SPEECH }))
            this.toolRow('乐', '音乐生成', '配乐、氛围音乐与片头', '待接音乐模型', false, () => {})
            this.toolRow('数', '数据分析', '趋势、对比、排行与异常', '可用', true,
              () => this.openAssistant('请粘贴数据或描述分析需求，并说明希望得到的结论和图表。'))
            this.toolRow('表', 'Excel 处理', '表格分析、公式与清洗建议', '文本模式', true,
              () => router.pushUrl({ url: RouterPath.KNOWLEDGE }))
            this.toolRow('PDF', 'PDF 处理', '摘要、问答与内容提炼', '文本模式', true,
              () => router.pushUrl({ url: RouterPath.KNOWLEDGE }))
            this.toolRow('图', '思维导图', '主题拆解与层级结构', '可用', true,
              () => this.openAssistant('请根据下面的主题生成三级思维导图结构：'))
            this.toolRow('库', '知识库问答', '项目资料保存与 RAG 检索', '已接通', true,
              () => router.pushUrl({ url: RouterPath.KNOWLEDGE }))
            this.toolRow('记', '会议纪要', '议题、结论、任务与负责人', '可用', true,
              () => this.openAssistant('请粘贴会议记录，整理为议题、结论、待办、负责人和截止时间：'))
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Column({ space: 12 }) {
            Row() {
              Text('创作记录')
                .fontSize(19)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text('查看全部')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SECONDARY)
                .onClick(() => router.pushUrl({ url: RouterPath.WORKS }))
            }
            .width('100%')
            ForEach(this.recentWorks.slice(0, 3), (item: WorkItem) => {
              WorkCard({ item: item })
                .onClick(() => {
                  this.workService.open(item);
                  router.pushUrl({ url: RouterPath.RESULT });
                })
            }, (item: WorkItem) => item.id)
          }
          .alignItems(HorizontalAlign.Start)
          .padding({ bottom: 20 })
        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .padding({ left: 18, right: 18, top: 14 })
      }
      .layoutWeight(1)
      .width('100%')
      BottomNav({ active: 1 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }

  @Builder
  private toolRow(
    icon: string,
    title: string,
    subtitle: string,
    status: string,
    enabled: boolean,
    action: () => void
  ) {
    Row({ space: 12 }) {
      Text(icon)
        .width(42).height(42).fontSize(icon === 'PDF' ? 10 : 15)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold).fontColor('#FFFFFF').textAlign(TextAlign.Center)
        .backgroundColor(enabled ? '#273F72' : '#252B3A').borderRadius(13)
      Column({ space: 4 }) {
        Text(title)
          .fontSize(14).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
        Text(subtitle)
          .fontSize(10).fontFamily('HarmonyOS Sans').fontColor(AppTheme.TEXT_SECONDARY)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start)
      Text(status)
        .fontSize(10).fontFamily('HarmonyOS Sans').fontColor(enabled ? '#4CE5E8' : '#7D879F')
        .padding({ left: 9, right: 9, top: 6, bottom: 6 })
        .backgroundColor(enabled ? '#173247' : '#1B2130').borderRadius(10)
    }
    .width('100%').height(66).padding({ left: 12, right: 12 })
    .backgroundColor('#111A2B').borderRadius(15)
    .opacity(enabled ? 1 : 0.68)
    .onClick(() => {
      if (enabled) {
        action();
      }
    })
  }
}
