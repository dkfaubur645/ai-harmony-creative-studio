import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { ApiConfig } from '../common/ApiConfig';
import { AppTheme } from '../common/AppTheme';
import { PPTSlide } from '../model/WorkModel';
import { CreativeResult } from '../model/WorkModel';
import { FileExportService } from '../service/FileExportService';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct PPT {
  @State exporting: boolean = false;
  private result: CreativeResult = WorkService.getInstance().getCurrentResult();
  private exportService: FileExportService = new FileExportService();

  private async downloadPpt(): Promise<void> {
    if (!this.result.pptUrl || this.exporting) {
      promptAction.showToast({ message: '当前是离线预览，请联网重新生成PPT' });
      return;
    }
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    this.exporting = true;
    try {
      await this.exportService.saveRemoteFile(
        context,
        this.result.pptUrl,
        'AI鸿蒙创意工坊_' + Date.now().toString() + '.pptx'
      );
      promptAction.showToast({ message: 'PPT 已保存到所选位置' });
    } catch (error) {
      promptAction.showToast({ message: 'PPT 保存失败或已取消' });
    } finally {
      this.exporting = false;
    }
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Button('‹')
          .width(42)
          .height(42)
          .fontSize(28)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor('#172036')
          .borderRadius(14)
          .onClick(() => router.back())
        Column({ space: 3 }) {
          Text('AI PPT 生成助手').fontSize(22).fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
          Text(this.result.slides.length.toString() + '页路演结构预览')
            .fontSize(12).fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(this.result.slides.length.toString() + ' PAGES')
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.SECONDARY)
          .padding({ left: 10, right: 10, top: 7, bottom: 7 })
          .backgroundColor('#173247')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 12 })

      Scroll() {
        Column({ space: 18 }) {
          Column({ space: 10 }) {
            Text(this.result.slides.length.toString() + ' 页路演方案已生成')
              .fontSize(24).fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
            Text('结构清晰、节奏完整，可直接作为现场演讲提纲。').fontSize(14).fontColor(AppTheme.TEXT_SECONDARY)
            Progress({ value: 100, total: 100, type: ProgressType.Linear })
              .width('100%')
              .height(8)
              .color(AppTheme.SUCCESS)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(20)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor('#111A31')
          .border({ width: 1, color: '#26365C' })

          List({ space: 12 }) {
            ForEach(this.result.slides, (slide: PPTSlide) => {
              ListItem() {
                Row({ space: 16 }) {
                  if (slide.imageUrl) {
                    Image(ApiConfig.getDownloadUrl(slide.imageUrl))
                      .width(112)
                      .height(68)
                      .objectFit(ImageFit.Cover)
                      .borderRadius(12)
                  } else {
                    Text(slide.index.toString().padStart(2, '0'))
                      .width(48)
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(AppTheme.SECONDARY)
                      .textAlign(TextAlign.Center)
                  }
                  Column({ space: 5 }) {
                    Text(slide.title).fontSize(17).fontWeight(FontWeight.Bold).fontColor(AppTheme.TEXT_PRIMARY)
                    Text(slide.summary).fontSize(13).fontColor(AppTheme.TEXT_SECONDARY).maxLines(2)
                  }
                  .layoutWeight(1)
                  .constraintSize({ minWidth: 0 })
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding(18)
                .borderRadius(20)
                .backgroundColor('#101726')
                .border({ width: 1, color: '#222E4A' })
              }
            }, (slide: PPTSlide) => slide.index.toString())
          }
          .width('100%')
          .scrollBar(BarState.Off)
          .margin({ bottom: 20 })

        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .padding({ left: 20, right: 20 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)

      Row({ space: 12 }) {
        Button('返回结果')
          .layoutWeight(1)
          .height(52)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .backgroundColor('#353B5C')
          .onClick(() => router.back())
        Button(this.exporting ? '正在导出…' : (this.result.pptUrl ? '保存真实PPT' : '离线预览'))
          .layoutWeight(1)
          .height(52)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .backgroundColor(this.result.pptUrl ? AppTheme.PRIMARY : '#343B54')
          .enabled(!this.exporting)
          .onClick(() => this.downloadPpt())
      }
      .width('90%')
      .constraintSize({ maxWidth: 760 })
      .margin({ top: 8, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
