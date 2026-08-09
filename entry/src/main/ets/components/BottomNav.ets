import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';

@Component
export struct BottomNav {
  @Prop active: number = 0;

  private open(index: number): void {
    if (index === this.active) {
      return;
    }
    if (index === 0) {
      router.replaceUrl({ url: RouterPath.HOME });
    } else if (index === 1) {
      router.pushUrl({ url: RouterPath.CATEGORY });
    } else if (index === 2) {
      router.pushUrl({ url: RouterPath.WORKS });
    } else if (index === 3) {
      router.pushUrl({ url: RouterPath.AGENT });
    } else {
      router.pushUrl({ url: RouterPath.PROFILE });
    }
  }

  build() {
    Row() {
      ForEach(['首页', '创作', '作品', 'Agent', '我的'], (label: string, index: number) => {
        Column({ space: 4 }) {
          Text(index === 0 ? '首' : (index === 1 ? '创' : (index === 2 ? '作' : (index === 3 ? 'AI' : '我'))))
            .width(27)
            .height(27)
            .fontSize(11)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor(this.active === index ? '#FFFFFF' : '#7D879F')
            .textAlign(TextAlign.Center)
            .backgroundColor(this.active === index ? AppTheme.PRIMARY : '#151D2C')
            .borderRadius(9)
          Text(label)
            .fontSize(10)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(this.active === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.active === index ? '#FFFFFF' : '#7D879F')
        }
        .layoutWeight(1)
        .height(54)
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.open(index))
      }, (label: string) => label)
    }
    .width('100%')
    .height(70)
    .padding({ left: 8, right: 8, top: 4, bottom: 10 })
    .backgroundColor('#FA080D17')
    .border({ width: { top: 1 }, color: AppTheme.BORDER })
  }
}
