import { AppTheme } from '../common/AppTheme';
import { ApiConfig } from '../common/ApiConfig';
import { WorkItem } from '../model/WorkModel';

@Component
export struct WorkCard {
  @Prop item: WorkItem;

  private cover(): Resource | string {
    if (this.item.title.indexOf('夏日冰饮') >= 0) {
      return $r('app.media.work_cover_coffee');
    }
    if (this.item.result.posterUrl) {
      return ApiConfig.getDownloadUrl(this.item.result.posterUrl);
    }
    if (this.item.coverKey === 'mobility') {
      return $r('app.media.work_cover_mobility');
    }
    if (this.item.coverKey === 'campus') {
      return $r('app.media.work_cover_campus');
    }
    if (this.item.coverKey === 'teaching') {
      return $r('app.media.work_cover_teaching');
    }
    if (this.item.coverKey === 'coffee') {
      return $r('app.media.work_cover_coffee');
    }
    if (this.item.coverKey === 'startup') {
      return $r('app.media.work_cover_startup');
    }
    if (this.item.coverKey === 'culture') {
      return $r('app.media.work_cover_culture');
    }
    if (this.item.type.indexOf('视频') >= 0) {
      return $r('app.media.ppt_demo');
    }
    if (this.item.type.indexOf('海报') >= 0) {
      return $r('app.media.ppt_pain');
    }
    return $r('app.media.ppt_cover');
  }

  build() {
    Row({ space: 14 }) {
      Image(this.cover())
        .width(72)
        .height(54)
        .objectFit(ImageFit.Cover)
        .borderRadius(12)
      Column({ space: 5 }) {
        Text(this.item.title)
          .fontSize(16)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.item.type + ' · ' + this.item.date)
          .fontSize(12)
          .fontFamily('HarmonyOS Sans')
          .fontColor(AppTheme.TEXT_SECONDARY)
          .maxLines(1)
      }
      .layoutWeight(1)
      .constraintSize({ minWidth: 0 })
      .alignItems(HorizontalAlign.Start)
      Text('•••')
        .fontSize(14)
        .fontFamily('HarmonyOS Sans')
        .fontColor(AppTheme.TEXT_SECONDARY)
    }
    .width('100%')
    .padding(13)
    .borderRadius(18)
    .backgroundColor(AppTheme.GLASS)
    .border({ width: 1, color: AppTheme.BORDER })
  }
}
