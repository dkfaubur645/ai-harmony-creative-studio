import { AppTheme } from '../common/AppTheme';

@Component
export struct AICoreCard {
  @Prop title: string = 'AI 创作智能体';

  build() {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image($r('app.media.ppt_cover'))
        .width('100%')
        .height(196)
        .objectFit(ImageFit.Cover)
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 90,
          colors: [['#F20A1020', 0.0], ['#8A0A1020', 0.55], ['#120A1020', 1.0]]
        })
      Column({ space: 10 }) {
        Row({ space: 7 }) {
          Text('✦')
            .fontSize(12)
            .fontColor('#86F2FF')
          Text('HARMONYOS NEXT · AI AGENT')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#C9F8FF')
        }
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .backgroundColor('#66304468')
        .borderRadius(14)

        Text(this.title)
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text('输入需求，生成文案、海报、PPT与视频脚本')
            .fontSize(11)
            .fontColor('#D8E4F8')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
            .constraintSize({ minWidth: 0 })
          Blank()
          Text('开始创作  →')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#86F2FF')
        }
        .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .height(196)
    .borderRadius(AppTheme.RADIUS_CARD)
    .clip(true)
  }
}
