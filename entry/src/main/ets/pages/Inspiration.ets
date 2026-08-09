import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { BottomNav } from '../components/BottomNav';

interface InspirationItem {
  title: string;
  subtitle: string;
  tag: string;
  image: Resource;
  prompt: string;
}

@Entry
@Component
struct Inspiration {
  private items: InspirationItem[] = [
    {
      title: '科技产品发布方案',
      subtitle: '从产品定位到路演内容',
      tag: 'PPT',
      image: $r('app.media.ppt_cover'),
      prompt: '为一款面向大学生的AI学习产品生成完整发布方案'
    },
    {
      title: '夏日饮品视觉海报',
      subtitle: '清爽商业视觉与营销文案',
      tag: '图片',
      image: $r('app.media.ppt_demo'),
      prompt: '为夏日新品饮品生成清爽高级的宣传海报与文案'
    },
    {
      title: '品牌故事短视频',
      subtitle: '30秒品牌故事与分镜',
      tag: '视频',
      image: $r('app.media.ppt_finale'),
      prompt: '生成一个30秒创业品牌故事短视频方案'
    }
  ];

  private usePrompt(prompt: string): void {
    router.pushUrl({ url: RouterPath.CREATE, params: { prompt: prompt } });
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 14 }) {
          Column({ space: 4 }) {
            Text('灵感中心')
              .fontSize(27)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.TEXT_PRIMARY)
            Text('选择一个案例，快速开始你的创作')
              .fontSize(12)
              .fontFamily('HarmonyOS Sans')
              .fontColor(AppTheme.TEXT_SECONDARY)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          ForEach(this.items, (item: InspirationItem) => {
            Stack({ alignContent: Alignment.BottomStart }) {
              Image(item.image)
                .width('100%')
                .height(158)
                .objectFit(ImageFit.Cover)
              Column()
                .width('100%')
                .height('100%')
                .linearGradient({
                  angle: 90,
                  colors: [['#F2050912', 0.0], ['#26050912', 0.55], ['#CC050912', 1.0]]
                })
              Column({ space: 6 }) {
                Text(item.tag)
                  .fontSize(10)
                  .fontFamily('HarmonyOS Sans')
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppTheme.SECONDARY)
                  .padding({ left: 9, right: 9, top: 5, bottom: 5 })
                  .backgroundColor('#B3213152')
                  .borderRadius(10)
                Text(item.title)
                  .fontSize(21)
                  .fontFamily('HarmonyOS Sans')
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
                Text(item.subtitle)
                  .fontSize(12)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor('#CAD5EC')
              }
              .alignItems(HorizontalAlign.Start)
              .padding(16)
            }
            .width('100%')
            .height(158)
            .borderRadius(20)
            .clip(true)
            .onClick(() => this.usePrompt(item.prompt))
          }, (item: InspirationItem) => item.title)
        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .padding({ left: 18, right: 18, top: 14, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
      BottomNav({ active: 3 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
