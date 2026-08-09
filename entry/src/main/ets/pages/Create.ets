import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { DEFAULT_PROMPT } from '../service/DemoData';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Create {
  @State prompt: string = '';
  @State errorText: string = '';
  @State copyEnabled: boolean = true;
  @State posterEnabled: boolean = true;
  @State pptEnabled: boolean = true;
  @State videoEnabled: boolean = true;
  private workService: WorkService = WorkService.getInstance();

  private hasSelectedOutput(): boolean {
    return this.copyEnabled || this.posterEnabled || this.pptEnabled || this.videoEnabled;
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params && params['prompt']) {
      this.prompt = params['prompt'];
    }
  }

  private startCreation(): void {
    const normalized: string = this.prompt.trim();
    if (normalized.length === 0) {
      this.errorText = '请先输入创作需求，或点击“填入演示案例”';
      promptAction.showToast({ message: this.errorText });
      return;
    }
    if (!this.hasSelectedOutput()) {
      this.errorText = '请至少选择一项生成内容';
      promptAction.showToast({ message: this.errorText });
      return;
    }
    this.errorText = '';
    const selectedOutputs: number[] = [];
    if (this.copyEnabled) {
      selectedOutputs.push(0);
    }
    if (this.posterEnabled) {
      selectedOutputs.push(1);
    }
    if (this.pptEnabled) {
      selectedOutputs.push(2);
    }
    if (this.videoEnabled) {
      selectedOutputs.push(3);
    }
    this.workService.startContext(normalized);
    this.workService.setSelectedOutputs(selectedOutputs);
    router.pushUrl({ url: RouterPath.AGENT, params: { prompt: normalized } });
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Button('‹')
          .width(42)
          .height(42)
          .fontSize(28)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor('#172036')
          .borderRadius(14)
          .onClick(() => router.back())
        Column({ space: 3 }) {
          Text('协同创作工作台')
            .fontSize(22)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_PRIMARY)
          Text('单次需求，贯穿文案、图片、PPT 与视频')
            .fontSize(12)
            .fontFamily('HarmonyOS Sans')
            .fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text('共享上下文')
          .fontSize(10)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.SECONDARY)
          .padding({ left: 10, right: 10, top: 7, bottom: 7 })
          .backgroundColor('#173247')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 14 })

      Scroll() {
        Column({ space: 18 }) {
          Row({ space: 14 }) {
            Text('AI')
              .width(52)
              .height(52)
              .fontSize(25)
              .fontFamily('HarmonyOS Sans')
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center)
              .backgroundColor(AppTheme.PRIMARY)
              .borderRadius(18)
            Column({ space: 6 }) {
              Text('今天想创造什么？')
                .fontSize(27)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Text('描述创作目标，四类能力共用项目上下文协同。')
                .fontSize(14)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(18)
          .backgroundColor('#111A31')
          .borderRadius(22)
          .border({ width: 1, color: '#26365C' })

          Column({ space: 12 }) {
            Row() {
              Text('01  创作需求')
                .fontSize(15)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text('最多 200 字')
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
            TextArea({ placeholder: '例如：为校园科技节设计完整品牌发布方案', text: this.prompt })
              .width('100%')
              .height(170)
              .maxLength(200)
              .fontSize(17)
              .fontColor(AppTheme.TEXT_PRIMARY)
              .placeholderColor('#7F89A7')
              .backgroundColor('#101522')
              .borderRadius(16)
              .border({ width: 1, color: this.prompt.length > 0 ? '#5268F2' : '#26304A' })
              .padding(14)
              .onChange((value: string) => {
                this.prompt = value;
                if (value.trim().length > 0) {
                  this.errorText = '';
                }
              })
            Row() {
              Text(this.prompt.length.toString() + ' / 200')
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
              Blank()
              Button('填入演示案例')
                .height(36)
                .fontSize(12)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.SECONDARY)
                .backgroundColor('#1E3150')
                .borderRadius(12)
                .onClick(() => {
                  this.prompt = DEFAULT_PROMPT;
                  this.errorText = '';
                })
            }
          }
          .width('100%')
          .padding(18)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor('#111827')

          if (this.errorText.length > 0) {
            Text(this.errorText)
              .width('100%')
              .fontSize(13)
              .fontFamily('HarmonyOS Sans')
              .fontColor('#FF8D9B')
          }

          Column({ space: 9 }) {
            Row() {
              Text('02  共享创作上下文')
                .fontSize(16)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text('全流程同步')
                .fontSize(10)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.SUCCESS)
            }
            .width('100%')
            Text('需求沟通  →  文案  →  图片  →  PPT  →  视频')
              .width('100%')
              .fontSize(12)
              .fontFamily('HarmonyOS Sans')
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.SECONDARY)
            Text('品牌名称、目标受众、核心卖点和视觉风格集中维护；后续产出自动继承前序结果。')
              .width('100%')
              .fontSize(11)
              .fontFamily('HarmonyOS Sans')
              .lineHeight(18)
              .fontColor(AppTheme.TEXT_SECONDARY)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#102237')
          .border({ width: 1, color: '#28516B' })
          .borderRadius(18)

          Column({ space: 14 }) {
            Row() {
              Text('03  选择协同产出')
                .fontSize(18)
                .fontFamily('HarmonyOS Sans')
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.TEXT_PRIMARY)
              Blank()
              Text('默认全部使用同一上下文')
                .fontSize(11)
                .fontFamily('HarmonyOS Sans')
                .fontColor(AppTheme.TEXT_SECONDARY)
            }
            .width('100%')
            Grid() {
              GridItem() {
                Button((this.copyEnabled ? '已选 · ' : '') + '文案策划')
                  .width('100%')
                  .height(46)
                  .fontSize(14)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(this.copyEnabled ? '#A6F6FF' : AppTheme.TEXT_SECONDARY)
                  .backgroundColor(this.copyEnabled ? '#253C69' : '#151B2B')
                  .borderRadius(14)
                  .onClick(() => this.copyEnabled = !this.copyEnabled)
              }
              GridItem() {
                Button((this.posterEnabled ? '已选 · ' : '') + '海报方案')
                  .width('100%')
                  .height(46)
                  .fontSize(14)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(this.posterEnabled ? '#A6F6FF' : AppTheme.TEXT_SECONDARY)
                  .backgroundColor(this.posterEnabled ? '#253C69' : '#151B2B')
                  .borderRadius(14)
                  .onClick(() => this.posterEnabled = !this.posterEnabled)
              }
              GridItem() {
                Button((this.pptEnabled ? '已选 · ' : '') + '12页 PPT')
                  .width('100%')
                  .height(46)
                  .fontSize(14)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(this.pptEnabled ? '#A6F6FF' : AppTheme.TEXT_SECONDARY)
                  .backgroundColor(this.pptEnabled ? '#253C69' : '#151B2B')
                  .borderRadius(14)
                  .onClick(() => this.pptEnabled = !this.pptEnabled)
              }
              GridItem() {
                Button((this.videoEnabled ? '已选 · ' : '') + '视频脚本')
                  .width('100%')
                  .height(46)
                  .fontSize(14)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor(this.videoEnabled ? '#A6F6FF' : AppTheme.TEXT_SECONDARY)
                  .backgroundColor(this.videoEnabled ? '#253C69' : '#151B2B')
                  .borderRadius(14)
                  .onClick(() => this.videoEnabled = !this.videoEnabled)
              }
            }
            .columnsTemplate('1fr 1fr')
            .columnsGap(8)
            .rowsGap(8)
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(18)
          .backgroundColor('#101726')
          .borderRadius(20)
          .border({ width: 1, color: '#222E4A' })
        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .padding(20)
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)

      Button(this.prompt.trim().length === 0 ? '请先输入创作需求' :
        (this.hasSelectedOutput() ? '开始创作  →' : '请至少选择一项内容'))
        .width('90%')
        .constraintSize({ maxWidth: 760 })
        .height(52)
        .fontSize(17)
        .fontFamily('HarmonyOS Sans')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .backgroundColor(this.prompt.trim().length > 0 && this.hasSelectedOutput() ? AppTheme.PRIMARY : '#343B54')
        .borderRadius(18)
        .stateEffect(true)
        .margin({ top: 8, bottom: 28 })
        .onClick(() => this.startCreation())
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
