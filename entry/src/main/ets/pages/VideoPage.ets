import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { ApiConfig } from '../common/ApiConfig';
import { AppTheme } from '../common/AppTheme';
import { CreativeTask, HybridAIService, VideoTaskStatus } from '../service/AIService';
import { FileExportService } from '../service/FileExportService';
import { WorkService } from '../service/WorkService';
import { CreativeResult } from '../model/WorkModel';

@Entry
@Component
struct VideoPage {
  @State topic: string = '智能家居产品宣传视频';
  @State durationIndex: number = 0;
  @State styleIndex: number = 0;
  @State ratioIndex: number = 0;
  @State generating: boolean = false;
  @State checking: boolean = false;
  @State exporting: boolean = false;
  @State script: string = '';
  @State videoTaskId: string = '';
  @State videoStatus: string = '';
  @State videoUrl: string = '';
  @State saved: boolean = false;
  @State editingScript: boolean = false;
  @State contextConnected: boolean = false;
  private durations: string[] = ['60秒演示', '5秒片段', '6秒片段'];
  private styles: string[] = ['科技感', '温馨', '简约', '电影感'];
  private ratios: string[] = ['16:9', '9:16', '1:1'];
  private service: HybridAIService = new HybridAIService();
  private exportService: FileExportService = new FileExportService();
  private workService: WorkService = WorkService.getInstance();

  aboutToAppear(): void {
    this.contextConnected = this.workService.hasCurrentContext();
    if (this.workService.hasCurrentContext()) {
      this.topic = this.workService.getContextTitle();
      if (this.workService.hasCurrentResult()) {
        this.script = this.workService.getCurrentResult().videoScript;
        this.videoTaskId = this.workService.getCurrentResult().videoTaskId ?? '';
        this.videoStatus = this.workService.getCurrentResult().videoStatus ?? '';
        this.videoUrl = this.workService.getCurrentResult().videoUrl ?? '';
      }
    }
  }

  private async generate(): Promise<void> {
    if (!this.topic.trim() || this.generating) {
      return;
    }
    this.generating = true;
    if (!this.workService.hasCurrentContext()) {
      this.workService.startContext(this.topic);
      this.contextConnected = true;
    }
    const instruction: string = this.durationIndex === 0 ?
      '为“' + this.topic + '”生成60秒产品演示流程，必须依次展示AI文案、AI图片、AI PPT、AI视频四个窗口，' +
        '每段写明时间、画面、操作和旁白，最后回到作品库，风格为' + this.styles[this.styleIndex] +
        '，比例为' + this.ratios[this.ratioIndex] :
      '为“' + this.topic + '”生成' + this.durations[this.durationIndex] +
        '、' + this.styles[this.styleIndex] + '、' + this.ratios[this.ratioIndex] + '视频';
    const requestText: string = this.workService.buildLinkedPrompt(instruction);
    const referenceImageUrl: string = this.workService.hasCurrentResult() ?
      (this.workService.getCurrentResult().posterUrl ?? '') : '';
    try {
      const task: CreativeTask = await this.service.createTask(requestText, [3], referenceImageUrl);
      this.script = task.result.videoScript;
      this.videoTaskId = task.result.videoTaskId ?? '';
      this.videoStatus = task.result.videoStatus ?? '';
      this.videoUrl = task.result.videoUrl ?? '';
      this.workService.includeOutput(3);
      this.workService.updateCurrentResult(task.result);
      this.saved = false;
    } catch (error) {
      promptAction.showToast({ message: '视频模型未开通或服务不可用' });
    } finally {
      this.generating = false;
    }
  }

  private async save(): Promise<void> {
    if (!this.script || this.saved) {
      return;
    }
    const result: CreativeResult = this.workService.getCurrentResult();
    result.videoScript = this.script;
    this.workService.updateCurrentResult(result);
    await this.workService.saveCurrent();
    this.saved = true;
    promptAction.showToast({ message: '视频项目已保存' });
  }

  private async refreshVideo(): Promise<void> {
    if (!this.videoTaskId || this.checking) {
      return;
    }
    this.checking = true;
    try {
      const status: VideoTaskStatus = await this.service.queryVideoStatus(this.videoTaskId);
      this.videoStatus = status.status;
      this.videoUrl = status.videoUrl;
      promptAction.showToast({
        message: status.status === 'succeeded' ? '视频已生成' : '当前状态：' + status.status
      });
    } catch (error) {
      promptAction.showToast({ message: '视频状态查询失败' });
    } finally {
      this.checking = false;
    }
  }

  private async exportVideo(): Promise<void> {
    if (!this.videoUrl || this.exporting) {
      return;
    }
    this.exporting = true;
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    try {
      await this.exportService.saveRemoteFile(
        context,
        this.videoUrl,
        'AI鸿蒙创意视频_' + Date.now().toString() + '.mp4'
      );
      promptAction.showToast({ message: '视频已保存到所选位置' });
    } catch (error) {
      promptAction.showToast({ message: '视频保存失败或已取消' });
    } finally {
      this.exporting = false;
    }
  }

  private startNewProject(): void {
    this.workService.startContext('');
    this.topic = '';
    this.script = '';
    this.videoTaskId = '';
    this.videoStatus = '';
    this.videoUrl = '';
    this.saved = false;
    this.editingScript = false;
    this.contextConnected = false;
  }

  build() {
    Column() {
      this.header()
      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 14 }) {
            this.sectionTitle('视频主题')
            TextInput({ text: this.topic })
              .width('100%').height(44).fontSize(13).fontColor('#FFFFFF')
              .backgroundColor('#2D1422').borderRadius(10)
              .onChange((value: string) => this.topic = value)
            this.sectionTitle('视频时长')
            this.durationChoiceRow()
            this.sectionTitle('视频风格')
            this.styleChoiceRow()
            this.sectionTitle('视频比例')
            this.ratioChoiceRow()
            Button(this.generating ? '正在创建视频任务…' : '生成视频')
              .width('100%').height(48).fontSize(15).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF').backgroundColor(this.generating ? '#68304A' : '#F34E8A')
              .borderRadius(14).enabled(!this.generating).onClick(() => this.generate())
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#21101A')
          .border({ width: 1, color: '#4A2034' })
          .borderRadius(18)

          Column({ space: 10 }) {
            Text('视频预览')
              .width('100%').fontSize(14).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
            Stack({ alignContent: Alignment.Center }) {
              Image(this.workService.hasCurrentResult() && this.workService.getCurrentResult().posterUrl ?
                ApiConfig.getDownloadUrl(this.workService.getCurrentResult().posterUrl ?? '') :
                $r('app.media.ppt_demo'))
                .width('100%').aspectRatio(1.65).objectFit(ImageFit.Cover)
              Text(this.videoUrl ? '已生成' :
                (this.videoTaskId ? '生成中' :
                  (this.videoStatus === 'storyboard_ready' ? '60秒流程已就绪' : '等待生成')))
                .height(36).fontSize(11).fontColor('#FFFFFF')
                .fontFamily('HarmonyOS Sans')
                .padding({ left: 14, right: 14 })
                .textAlign(TextAlign.Center).backgroundColor('#BB635BFF').borderRadius(18)
            }
            .width('100%').borderRadius(12).clip(true)
            Text('分镜脚本')
              .width('100%').fontSize(13).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
            if (this.editingScript) {
              TextArea({
                text: this.script,
                placeholder: '生成视频后可在这里编辑分镜脚本'
              })
                .width('100%').height(132).fontSize(11).fontFamily('HarmonyOS Sans')
                .fontColor('#FFFFFF').backgroundColor('#23131D').borderRadius(12)
                .onChange((value: string) => this.script = value)
            } else {
              Text(this.script ? this.script : '生成视频后，这里将展示可编辑的分镜脚本。')
                .width('100%').fontSize(11).lineHeight(19).fontColor('#D8C5CF')
                .fontFamily('HarmonyOS Sans')
                .padding(12).backgroundColor('#23131D').borderRadius(12)
            }
            Row({ space: 8 }) {
              if (this.videoUrl) {
                Button(this.exporting ? '正在保存…' : '保存视频')
                  .layoutWeight(1).height(40).fontSize(11).fontFamily('HarmonyOS Sans')
                  .fontColor('#FFFFFF').backgroundColor('#291720')
                  .enabled(!this.exporting).onClick(() => this.exportVideo())
              } else if (this.videoTaskId) {
                Button(this.checking ? '正在查询…' : '刷新状态')
                  .layoutWeight(1).height(40).fontSize(11).fontFamily('HarmonyOS Sans')
                  .fontColor('#FFFFFF').backgroundColor('#291720')
                  .enabled(!this.checking).onClick(() => this.refreshVideo())
              } else {
                Button(this.videoStatus === 'storyboard_ready' ? '分镜已就绪' :
                  (this.videoStatus === 'unavailable' ? '视频模型未开通' : '生成后可导出'))
                  .layoutWeight(1).height(40).fontSize(11).fontFamily('HarmonyOS Sans')
                  .fontColor('#9F8993').backgroundColor('#291720').enabled(false)
              }
              Button(this.editingScript ? '完成编辑' : '编辑脚本')
                .layoutWeight(1).height(40).fontSize(11).fontFamily('HarmonyOS Sans')
                .fontColor('#FFFFFF').backgroundColor('#291720')
                .enabled(this.script.length > 0)
                .stateEffect(true).onClick(() => this.editingScript = !this.editingScript)
            }
            Button(this.saved ? '已保存到作品库' : '保存作品')
              .width('100%').height(40).fontSize(11).fontFamily('HarmonyOS Sans').fontColor('#FFFFFF')
              .backgroundColor(this.script.length > 0 && !this.saved ? '#A62F5D' : '#4A2937')
              .enabled(this.script.length > 0 && !this.saved)
              .stateEffect(true).onClick(() => this.save())
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#1E0E17')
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
    .backgroundColor('#140811')
  }

  @Builder
  private header() {
    Row() {
      Button('‹').width(40).height(40).fontSize(26).fontColor('#FFFFFF')
        .fontFamily('HarmonyOS Sans')
        .backgroundColor(Color.Transparent).onClick(() => router.back())
      Text('AI 视频').layoutWeight(1).fontSize(18).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF').textAlign(TextAlign.Center)
      Button('新建')
        .width(64).height(34).fontSize(11).fontFamily('HarmonyOS Sans')
        .fontColor('#FF87B2').backgroundColor('#2D1422').borderRadius(12)
        .stateEffect(true).onClick(() => this.startNewProject())
    }
    .width('100%').height(58).padding({ left: 8, right: 8 })
  }

  @Builder
  private sectionTitle(title: string) {
    Text(title).width('100%').fontSize(12).fontFamily('HarmonyOS Sans').fontWeight(FontWeight.Bold).fontColor('#F5E7ED')
  }

  @Builder
  private durationChoiceRow() {
    Row({ space: 6 }) {
      ForEach(this.durations, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.durationIndex === index ? '#FFFFFF' : '#BEA8B2')
          .backgroundColor(this.durationIndex === index ? '#B73568' : '#2D1422')
          .borderRadius(10).stateEffect(true).onClick(() => this.durationIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }

  @Builder
  private styleChoiceRow() {
    Row({ space: 6 }) {
      ForEach(this.styles, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.styleIndex === index ? '#FFFFFF' : '#BEA8B2')
          .backgroundColor(this.styleIndex === index ? '#B73568' : '#2D1422')
          .borderRadius(10).stateEffect(true).onClick(() => this.styleIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }

  @Builder
  private ratioChoiceRow() {
    Row({ space: 6 }) {
      ForEach(this.ratios, (item: string, index: number) => {
        Button(item)
          .layoutWeight(1).height(38).fontSize(10).fontFamily('HarmonyOS Sans')
          .fontColor(this.ratioIndex === index ? '#FFFFFF' : '#BEA8B2')
          .backgroundColor(this.ratioIndex === index ? '#B73568' : '#2D1422')
          .borderRadius(10).stateEffect(true).onClick(() => this.ratioIndex = index)
      }, (item: string) => item)
    }
    .width('100%')
  }
}
