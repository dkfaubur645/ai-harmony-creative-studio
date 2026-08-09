import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { RouterPath } from '../common/RouterConfig';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct PPTStudio {
  @State topic: string = '人工智能产品发布会';
  @State pagesIndex: number = 0;
  @State styleIndex: number = 0;
  @State colorIndex: number = 0;
  @State contextConnected: boolean = false;
  private pageOptions: string[] = ['5页', '10页', '12页', '15页'];
  private styles: string[] = ['科技风', '商务风', '简约风', '教育风'];
  private colors: string[] = ['#2267E8', '#B765D9', '#7B62F5', '#65CEAD', '#E6B55D', '#F28D43'];
  private workService: WorkService = WorkService.getInstance();

  aboutToAppear(): void {
    this.contextConnected = this.workService.hasCurrentContext();
    if (this.workService.hasCurrentContext()) {
      this.topic = this.workService.getContextTitle();
    }
  }

  private generate(): void {
    if (!this.topic.trim()) {
      return;
    }
    if (!this.workService.hasCurrentContext()) {
      this.workService.startContext(this.topic);
      this.contextConnected = true;
    }
    const instruction: string = '生成一份“' + this.topic + '”主题的' +
      this.pageOptions[this.pagesIndex] + this.styles[this.styleIndex] + 'PPT';
    const prompt: string = this.workService.buildLinkedPrompt(instruction);
    this.workService.includeOutput(2);
    router.pushUrl({ url: RouterPath.AGENT, params: { prompt: prompt, output: '2' } });
  }

  private startNewProject(): void {
    this.workService.startContext('');
    this.topic = '';
    this.pagesIndex = 0;
    this.styleIndex = 0;
    this.colorIndex = 0;
    this.contextConnected = false;
  }

  build() {
    Column() {
      this.header()
      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 15 }) {
            this.sectionTitle('PPT主题')
            TextInput({ text: this.topic })
              .width('100%').height(44).fontSize(13).fontColor('#FFFFFF')
              .backgroundColor('#2B1A12').borderRadius(10)
              .onChange((value: string) => this.topic = value)
            this.sectionTitle('页数')
            this.pageChoiceRow()
            this.sectionTitle('风格选择')
            this.styleChoiceRow()
            this.sectionTitle('配色方案')
            Row({ space: 9 }) {
              ForEach(this.colors, (color: string, index: number) => {
                Row()
                  .width(26).height(26).borderRadius(13).backgroundColor(color)
                  .border({ width: this.colorIndex === index ? 3 : 0, color: '#FFFFFF' })
                  .onClick(() => this.colorIndex = index)
              }, (color: string) => color + '_' + this.colorIndex.toString())
            }
            Button('生成 PPT')
              .width('100%').height(48).fontSize(15).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF').backgroundColor('#FF962E').borderRadius(14)
              .onClick(() => this.generate())
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#1C120D')
          .border({ width: 1, color: '#4A2B18' })
          .borderRadius(18)

          Column({ space: 10 }) {
            Text('模板风格预览')
              .width('100%').fontSize(14).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
            Scroll() {
              Row({ space: 10 }) {
                ForEach([$r('app.media.ppt_cover'), $r('app.media.ppt_architecture'),
                  $r('app.media.ppt_capabilities')], (image: Resource, index: number) => {
                  Stack({ alignContent: Alignment.BottomEnd }) {
                    Image(image).width(158).height(92).objectFit(ImageFit.Cover)
                    Text('0' + (index * 2 + 1).toString())
                      .fontSize(14).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
                      .fontColor('#FFFFFF').padding(7)
                  }
                  .width(158).height(92).borderRadius(12).clip(true)
                }, (image: Resource, index: number) => index.toString())
              }
            }
            .width('100%')
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            Text('5页模式将为每一页生成独立配图，并与文字共同导出 PPTX')
              .width('100%').fontSize(11).fontFamily('HarmonyOS Sans').fontColor('#B8A79C')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#1A120E')
          .borderRadius(18)
        }
        .width('100%')
        .constraintSize({ maxWidth: 900 })
        .padding({ left: 16, right: 16, top: 8, bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#100A07')
  }

  @Builder
  private header() {
    Row() {
      Button('‹').width(40).height(40).fontSize(26).fontColor('#FFFFFF')
        .fontFamily('HarmonyOS Sans')
        .backgroundColor(Color.Transparent).onClick(() => router.back())
      Text('AI PPT').layoutWeight(1).fontSize(18).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF').textAlign(TextAlign.Center)
      Button('新建')
        .width(64).height(34).fontSize(11).fontFamily('HarmonyOS Sans')
        .fontColor('#FFB166').backgroundColor('#2B1A12').borderRadius(12)
        .stateEffect(true).onClick(() => this.startNewProject())
    }
    .width('100%').height(58).padding({ left: 8, right: 8 })
  }

  @Builder
  private sectionTitle(title: string) {
    Text(title).width('100%').fontSize(12).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#F5E8DF')
  }

  @Builder
  private pageChoiceRow() {
    Row({ space: 7 }) {
      ForEach(this.pageOptions, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.pagesIndex === index ? '#FFFFFF' : '#B8A79C')
          .backgroundColor(this.pagesIndex === index ? '#C76618' : '#2B1A12')
          .borderRadius(10).stateEffect(true).onClick(() => this.pagesIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }

  @Builder
  private styleChoiceRow() {
    Row({ space: 7 }) {
      ForEach(this.styles, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.styleIndex === index ? '#FFFFFF' : '#B8A79C')
          .backgroundColor(this.styleIndex === index ? '#C76618' : '#2B1A12')
          .borderRadius(10).stateEffect(true).onClick(() => this.styleIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }
}
