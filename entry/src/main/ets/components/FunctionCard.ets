import { AppTheme } from '../common/AppTheme';

@Component
export struct FunctionCard {
  @Prop icon: string;
  @Prop title: string;
  @Prop subtitle: string;
  @Prop accent: string = '#5A68FF';
  onTap?: () => void;

  build() {
    Row({ space: 10 }) {
      Text(this.icon)
        .width(40)
        .height(40)
        .fontSize(16)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
        .linearGradient({
          angle: 135,
          colors: [[this.accent, 0.0], ['#8A4DFF', 1.0]]
        })
        .borderRadius(12)
      Column({ space: 3 }) {
        Text(this.title)
          .fontSize(14)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.subtitle)
          .fontSize(10)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_SECONDARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .constraintSize({ minWidth: 0 })
      .alignItems(HorizontalAlign.Start)
    }
    .alignItems(VerticalAlign.Center)
    .width('100%')
    .height(78)
    .padding({ left: 12, right: 10 })
    .borderRadius(16)
    .backgroundColor('#121A2B')
    .border({ width: 1, color: AppTheme.BORDER })
    .onClick(() => {
      if (this.onTap) {
        this.onTap();
      }
    })
  }
}
