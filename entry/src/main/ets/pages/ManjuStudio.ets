import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';

interface StudioTab {
  id: number;
  icon: string;
  title: string;
  subtitle: string;
}

interface AssetCard {
  name: string;
  description: string;
  image: Resource;
}

@Entry
@Component
struct ManjuStudio {
  @State activeTab: number = 0;
  @State prompt: string = '银发少女剑士穿越竹林，在月光下寻找失落的时光沙漏';
  @State progress: number = 0;
  @State resultText: string = '';

  private tabs: StudioTab[] = [
    { id: 0, icon: '文', title: '文生文', subtitle: '剧本扩展' },
    { id: 1, icon: '图', title: '文生图', subtitle: '角色记忆' },
    { id: 2, icon: '合', title: '图生图', subtitle: '角色道具组合' },
    { id: 3, icon: '影', title: '图生视频', subtitle: '导演提示词' },
    { id: 4, icon: '库', title: '资源库', subtitle: '角色与场景' },
    { id: 5, icon: '成', title: '立即成片', subtitle: '整合全流程' }
  ];

  private characters: AssetCard[] = [
    { name: '林夕', description: '银发蓝眼少女剑士', image: $r('app.media.char_linxi') },
    { name: '阿焰', description: '红发火焰法师', image: $r('app.media.char_ayan') },
    { name: '月华', description: '神秘月光法师', image: $r('app.media.char_yuehua') }
  ];

  private scenes: AssetCard[] = [
    { name: '竹林深处', description: '薄雾与晨光交织', image: $r('app.media.scene_bamboo') },
    { name: '月光湖', description: '月影与萤火流动', image: $r('app.media.scene_lake') },
    { name: '天空之城', description: '云端城市与瀑布', image: $r('app.media.scene_sky') }
  ];

  private runCreation(): void {
    this.progress = 100;
    if (this.activeTab === 0) {
      this.resultText = '第一幕：月光落入竹林，林夕握紧霜之剑。沙漏逆转的瞬间，她听见来自未来的呼唤……';
    } else if (this.activeTab === 1) {
      this.resultText = '角色概念图方案：银蓝主色、国风幻想、电影级逆光、竖版角色海报。';
    } else if (this.activeTab === 2) {
      this.resultText = '组合方案：林夕 + 霜之剑 + 月光湖，融合强度 0.75。';
    } else if (this.activeTab === 3) {
      this.resultText = '导演提示词：远景缓推至近景，角色拔剑，冰晶粒子环绕，时长 8 秒。';
    } else if (this.activeTab === 4) {
      this.resultText = '资源已就绪：3 个角色、3 个场景、2 个核心道具。';
    } else {
      this.resultText = '完整漫剧生产任务完成：剧本 → 角色 → 场景 → 分镜 → 视频脚本。';
    }
  }

  @Builder
  AssetGrid(items: AssetCard[]) {
    Grid() {
      ForEach(items, (item: AssetCard) => {
        GridItem() {
          Column({ space: 7 }) {
            Image(item.image)
              .width('100%')
              .aspectRatio(1.25)
              .objectFit(ImageFit.Cover)
              .borderRadius(14)
            Text(item.name)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.TEXT_PRIMARY)
            Text(item.description)
              .fontSize(11)
              .fontColor(AppTheme.TEXT_SECONDARY)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(10)
          .borderRadius(18)
          .backgroundColor(AppTheme.GLASS)
        }
      }, (item: AssetCard) => item.name)
    }
    .columnsTemplate('1fr 1fr 1fr')
    .columnsGap(10)
    .rowsGap(10)
    .width('100%')
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(34)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .onClick(() => router.back())
        Column({ space: 2 }) {
          Text('漫剧创作工作台')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_PRIMARY)
          Text('Manju Creation · HarmonyOS NEXT')
            .fontSize(11)
            .fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 10 })

      Scroll() {
        Column({ space: 18 }) {
          Scroll() {
            Row({ space: 10 }) {
              ForEach(this.tabs, (tab: StudioTab) => {
                Column({ space: 4 }) {
                  Text(tab.icon)
                    .width(34)
                    .height(34)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.activeTab === tab.id ? '#FFFFFF' : AppTheme.SECONDARY)
                    .textAlign(TextAlign.Center)
                    .backgroundColor(this.activeTab === tab.id ? '#334BFF' : '#24365E')
                    .borderRadius(11)
                  Text(tab.title)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppTheme.TEXT_PRIMARY)
                  Text(tab.subtitle)
                    .fontSize(10)
                    .fontColor(AppTheme.TEXT_SECONDARY)
                }
                .width(104)
                .height(88)
                .justifyContent(FlexAlign.Center)
                .borderRadius(18)
                .backgroundColor(this.activeTab === tab.id ? AppTheme.PRIMARY : AppTheme.GLASS)
                .onClick(() => {
                  this.activeTab = tab.id;
                  this.progress = 0;
                  this.resultText = '';
                })
              }, (tab: StudioTab) => tab.id.toString())
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          Column({ space: 12 }) {
            Text(this.tabs[this.activeTab].icon + ' ' + this.tabs[this.activeTab].title)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.TEXT_PRIMARY)
            Text('输入创意描述')
              .fontSize(13)
              .fontColor(AppTheme.TEXT_SECONDARY)
            TextArea({ text: this.prompt, placeholder: '描述角色、故事、场景或镜头…' })
              .width('100%')
              .height(116)
              .fontSize(15)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .placeholderColor('#7F89A7')
              .backgroundColor('#11162B')
              .borderRadius(15)
              .onChange((value: string) => this.prompt = value)
            Row({ space: 8 }) {
              Text('国风幻想').fontSize(12).fontColor(AppTheme.SECONDARY).padding(8).backgroundColor('#292E50').borderRadius(12)
              Text('电影光影').fontSize(12).fontColor(AppTheme.SECONDARY).padding(8).backgroundColor('#292E50').borderRadius(12)
              Text('16:9').fontSize(12).fontColor(AppTheme.SECONDARY).padding(8).backgroundColor('#292E50').borderRadius(12)
            }
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(18)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.GLASS)

          Column({ space: 12 }) {
            Text('角色记忆库')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.TEXT_PRIMARY)
            this.AssetGrid(this.characters)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 12 }) {
            Text('场景与世界观')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.TEXT_PRIMARY)
            this.AssetGrid(this.scenes)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          if (this.progress > 0) {
            Column({ space: 10 }) {
              Row() {
                Text('生成结果')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppTheme.TEXT_PRIMARY)
                Blank()
                Text('完成 100%').fontSize(12).fontColor(AppTheme.SUCCESS)
              }
              Progress({ value: this.progress, total: 100, type: ProgressType.Linear })
                .width('100%')
                .color(AppTheme.SUCCESS)
              Text(this.resultText)
                .fontSize(14)
                .lineHeight(22)
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(18)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor('#203943')
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: 960 })
        .padding({ left: 20, right: 20, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .align(Alignment.Top)

      Button(this.progress > 0 ? '重新生成' : '开始生成')
        .width('90%')
        .constraintSize({ maxWidth: 780 })
        .height(52)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .backgroundColor(AppTheme.PRIMARY)
        .margin({ top: 8, bottom: 28 })
        .onClick(() => this.runCreation())
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
