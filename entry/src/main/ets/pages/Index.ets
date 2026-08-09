import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { BottomNav } from '../components/BottomNav';
import { FunctionCard } from '../components/FunctionCard';
import { HybridAIService } from '../service/AIService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Index {
  @State apiOnline: boolean = false;
  @State contextConnected: boolean = false;
  @State contextLabel: string = '打开任意窗口，创建新的创作项目';
  private aiService: HybridAIService = new HybridAIService();
  private workService: WorkService = WorkService.getInstance();

  async aboutToAppear(): Promise<void> {
    this.contextConnected = this.workService.hasCurrentContext();
    this.contextLabel = this.contextConnected
      ? this.workService.getContextTitle()
      : '打开任意窗口，创建新的创作项目';
    const status = await this.aiService.checkStatus();
    this.apiOnline = status.online;
  }

  private open(route: string): void {
    router.pushUrl({ url: route });
  }

  private openAgent(prompt: string): void {
    router.pushUrl({
      url: RouterPath.AGENT,
      params: { prompt: prompt }
    });
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 13 }) {
          Row({ space: 11 }) {
            Text('AI')
              .width(38)
              .height(38)
              .fontSize(15)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center)
              .linearGradient({
                angle: 135,
                colors: [['#5368FF', 0.0], ['#A64DFF', 1.0]]
              })
              .borderRadius(11)
            Column({ space: 2 }) {
              Text('AI鸿蒙创意工坊')
                .fontSize(17)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('HarmonyOS NEXT · 多模态创作智能体')
                .fontSize(9)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#8491AD')
            }
            .layoutWeight(1)
            .constraintSize({ minWidth: 0 })
            .alignItems(HorizontalAlign.Start)
            Row({ space: 6 }) {
              Row()
                .width(7)
                .height(7)
                .backgroundColor(this.apiOnline ? AppTheme.SUCCESS : AppTheme.WARNING)
                .borderRadius(4)
              Text(this.apiOnline ? '模型在线' : '离线演示')
                .fontSize(10)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(this.apiOnline ? AppTheme.SUCCESS : AppTheme.WARNING)
            }
            .padding({ left: 10, right: 10, top: 7, bottom: 7 })
            .backgroundColor('#121D2E')
            .borderRadius(12)
          }
          .width('100%')

          Stack({ alignContent: Alignment.BottomStart }) {
            Image($r('app.media.ppt_cover'))
              .width('100%')
              .height(188)
              .objectFit(ImageFit.Cover)
            Column()
              .width('100%')
              .height('100%')
              .linearGradient({
                angle: 90,
                colors: [['#ED050912', 0.0], ['#51050912', 0.55], ['#C8050912', 1.0]]
              })
            Column({ space: 6 }) {
              Text('让灵感成为作品')
                .fontSize(24)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Text('文案、图片、PPT、视频，在四个窗口协同完成')
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor('#C8D5F0')
                .maxLines(2)
              Button('开始创作')
                .width(104)
                .height(34)
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
                .backgroundColor(AppTheme.PRIMARY)
                .borderRadius(12)
                .stateEffect(true)
                .onClick(() => this.open(RouterPath.AGENT))
            }
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 18, right: 18, bottom: 17 })
          }
          .width('100%')
          .height(188)
          .borderRadius(22)
          .clip(true)

          Row({ space: 12 }) {
            Text('链')
              .width(38)
              .height(38)
              .fontSize(13)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor(this.contextConnected ? '#FFFFFF' : '#9AA6BF')
              .textAlign(TextAlign.Center)
              .backgroundColor(this.contextConnected ? '#3558D8' : '#202A3D')
              .borderRadius(12)
            Column({ space: 3 }) {
              Row({ space: 7 }) {
                Text('共享项目上下文')
                  .fontSize(14)
                  .fontFamily('HarmonyOS Sans')
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
                Text(this.contextConnected ? '已连接' : '待创建')
                  .fontSize(9)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(this.contextConnected ? AppTheme.SUCCESS : AppTheme.WARNING)
              }
              Text(this.contextLabel)
                .fontSize(10)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .layoutWeight(1)
            .constraintSize({ minWidth: 0 })
            .alignItems(HorizontalAlign.Start)
            Text('四窗同步')
              .fontSize(9)
              .fontFamily('HarmonyOS Sans')
              .fontColor('#91C9FF')
          }
          .width('100%')
          .height(70)
          .padding({ left: 13, right: 13 })
          .backgroundColor('#10192A')
          .border({ width: 1, color: '#2A3A5A' })
          .borderRadius(17)

          Row() {
            Text('创作窗口')
              .fontSize(17)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Blank()
            Text('内容自动衔接')
              .fontSize(10)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.SECONDARY)
          }
          .width('100%')

          Grid() {
            GridItem() {
              FunctionCard({
                icon: '文',
                title: 'AI 文案',
                subtitle: '营销与脚本',
                accent: '#5268FF',
                onTap: () => this.open(RouterPath.COPY)
              })
            }
            GridItem() {
              FunctionCard({
                icon: '图',
                title: 'AI 图片',
                subtitle: '海报与视觉',
                accent: '#9A55F7',
                onTap: () => this.open(RouterPath.IMAGE)
              })
            }
            GridItem() {
              FunctionCard({
                icon: '演',
                title: 'AI PPT',
                subtitle: '结构与演示',
                accent: '#F08A45',
                onTap: () => this.open(RouterPath.PPT_STUDIO)
              })
            }
            GridItem() {
              FunctionCard({
                icon: '影',
                title: 'AI 视频',
                subtitle: '脚本与分镜',
                accent: '#E54D98',
                onTap: () => this.open(RouterPath.VIDEO)
              })
            }
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
          .width('100%')

          Row({ space: 10 }) {
            this.quickEntry('智', 'AI Agent', '规划并执行', RouterPath.AGENT)
            this.quickEntry('库', '我的作品', '查看成果', RouterPath.WORKS)
          }
          .width('100%')

          Row() {
            Text('业务 Agent 场景')
              .fontSize(17)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Blank()
            Text('点击即跑')
              .fontSize(10)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.SECONDARY)
          }
          .width('100%')

          Grid() {
            GridItem() {
              this.businessEntry('教', '教育课件', '课件、PDF、导图、RAG',
                '为教师制作一套AI赋能课堂教学课件，包含课堂导入、知识讲解、互动练习、课后总结、PDF资料摘要和思维导图',
                '#2FA9FF')
            }
            GridItem() {
              this.businessEntry('创', '创业路演', 'BP、PPT、数据、视频',
                '制作校园AI学习助手创业路演BP，面向创新创业比赛评委，包含产品定位、市场分析、商业模式、PPT和宣传视频',
                '#7A62FF')
            }
            GridItem() {
              this.businessEntry('商', '电商营销', '文案、海报、视频、配音',
                '为夏日冰饮新品做电商种草和小红书推广，生成卖点文案、海报主视觉、短视频脚本、配音文案和背景音乐方案',
                '#FF7A45')
            }
            GridItem() {
              this.businessEntry('办', '办公文档', '数据、PDF、Excel、导图',
                '把一批会议资料整理成周报和汇报方案，输出数据分析、PDF摘要、Excel图表建议、思维导图和知识库问答',
                '#24C6A5')
            }
            GridItem() {
              this.businessEntry('企', '企业运营', 'FAQ、反馈、知识库',
                '为企业运营团队整理用户反馈，生成客服FAQ、运营改进建议、数据分析和知识库沉淀方案',
                '#E54D98')
            }
            GridItem() {
              this.businessEntry('媒', '多媒体内容', '口播、图片、视频、音乐',
                '为品牌活动制作一分钟多媒体传播方案，生成口播文案、海报、5秒视频任务、配音脚本和背景音乐风格',
                '#A64DFF')
            }
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
          .width('100%')

          Row() {
            Text('扩展 Agent 能力')
              .fontSize(17)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Blank()
            Text('都接入同一项目上下文')
              .fontSize(10)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.SECONDARY)
          }
          .width('100%')

          Grid() {
            GridItem() {
              FunctionCard({ icon: '声', title: '语音合成', subtitle: '口播与配音脚本', accent: '#2FA9FF', onTap: () => this.open(RouterPath.AGENT) })
            }
            GridItem() {
              FunctionCard({ icon: '乐', title: '音乐生成', subtitle: 'BGM与情绪提示词', accent: '#AC62FF', onTap: () => this.open(RouterPath.AGENT) })
            }
            GridItem() {
              FunctionCard({ icon: '数', title: '数据分析', subtitle: '指标、图表与结论', accent: '#24C6A5', onTap: () => this.open(RouterPath.AGENT) })
            }
            GridItem() {
              FunctionCard({ icon: 'PDF', title: 'PDF处理', subtitle: '摘要、提取与问答', accent: '#FF7A45', onTap: () => this.open(RouterPath.AGENT) })
            }
            GridItem() {
              FunctionCard({ icon: '表', title: 'Excel处理', subtitle: '表格清洗与公式检查', accent: '#34C759', onTap: () => this.open(RouterPath.AGENT) })
            }
            GridItem() {
              FunctionCard({ icon: '图', title: '思维导图', subtitle: '结构拆解与行动项', accent: '#F452A0', onTap: () => this.open(RouterPath.AGENT) })
            }
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
          .width('100%')
          .padding({ bottom: 10 })

          Column({ space: 8 }) {
            Row() {
            Text('多端工作方式')
                .fontSize(15)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
              Blank()
              Text('HarmonyOS / Android / RN / Flutter')
                .fontSize(10)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SECONDARY)
            }
            .width('100%')
            Text('当前已支持 HarmonyOS 真机与 Web 实操；后续 Android 原生、React Native、Flutter、小程序和 PC 端统一复用后端 Agent API。')
              .fontSize(11)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.TEXT_SECONDARY)
              .lineHeight(17)
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#10192A')
          .border({ width: 1, color: '#2A3A5A' })
          .borderRadius(17)
          .margin({ bottom: 14 })
        }
        .width('100%')
        .constraintSize({ maxWidth: 720 })
        .padding({ left: 16, right: 16, top: 14 })
      }
      .layoutWeight(1)
      .width('100%')
      BottomNav({ active: 0 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }

  @Builder
  private quickEntry(icon: string, title: string, subtitle: string, route: string) {
    Row({ space: 9 }) {
      Text(icon)
        .width(32)
        .height(32)
        .fontSize(11)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
        .backgroundColor('#263654')
        .borderRadius(10)
      Column({ space: 2 }) {
        Text(title)
          .fontSize(12)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        Text(subtitle)
          .fontSize(9)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_SECONDARY)
      }
      .layoutWeight(1)
      .constraintSize({ minWidth: 0 })
      .alignItems(HorizontalAlign.Start)
    }
    .layoutWeight(1)
    .height(58)
    .padding({ left: 11, right: 9 })
    .backgroundColor('#101827')
    .border({ width: 1, color: AppTheme.BORDER })
    .borderRadius(15)
    .onClick(() => this.open(route))
  }

  @Builder
  private businessEntry(icon: string, title: string, subtitle: string, prompt: string, accent: string) {
    Row({ space: 10 }) {
      Text(icon)
        .width(34)
        .height(34)
        .fontSize(12)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
        .backgroundColor(accent)
        .borderRadius(11)
      Column({ space: 3 }) {
        Text(title)
          .fontSize(12)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(subtitle)
          .fontSize(9)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_SECONDARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .constraintSize({ minWidth: 0 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height(64)
    .padding({ left: 11, right: 10 })
    .backgroundColor('#101827')
    .border({ width: 1, color: '#2A3A5A' })
    .borderRadius(16)
    .onClick(() => this.openAgent(prompt))
  }
}
