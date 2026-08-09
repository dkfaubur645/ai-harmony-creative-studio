import router from '@ohos.router';
import { AppTheme } from '../common/AppTheme';
import { BottomNav } from '../components/BottomNav';
import { WorkCard } from '../components/WorkCard';
import { WorkItem } from '../model/WorkModel';
import { RouterPath } from '../common/RouterConfig';
import { WorkService } from '../service/WorkService';

@Entry
@Component
struct Works {
  @State works: WorkItem[] = [];
  @State selectedFilter: string = '全部';
  @State deletingId: string = '';
  @State deleteFailed: boolean = false;
  private service: WorkService = WorkService.getInstance();

  aboutToAppear(): void {
    this.works = this.service.list();
  }

  private openWork(item: WorkItem): void {
    this.service.open(item);
    router.pushUrl({ url: RouterPath.RESULT });
  }

  private filteredWorks(): WorkItem[] {
    if (this.selectedFilter === '全部') {
      return this.works;
    }
    if (this.selectedFilter === '图片') {
      return this.works.filter((item: WorkItem) =>
        item.type.indexOf('图片') >= 0 || item.type.indexOf('海报') >= 0);
    }
    return this.works.filter((item: WorkItem) =>
      item.type.indexOf(this.selectedFilter) >= 0);
  }

  private confirmDelete(item: WorkItem): void {
    AlertDialog.show({
      title: '删除作品',
      message: '确定删除“' + item.title + '”吗？删除后无法恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF6B7A',
        action: () => this.deleteWork(item.id)
      }
    });
  }

  private async deleteWork(id: string): Promise<void> {
    if (this.deletingId.length > 0) {
      return;
    }
    this.deletingId = id;
    this.deleteFailed = false;
    try {
      this.works = await this.service.remove(id);
    } catch (error) {
      this.deleteFailed = true;
    } finally {
      this.deletingId = '';
    }
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text('作品库')
            .fontSize(26)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_PRIMARY)
          Text('集中管理文案、图片、PPT 与视频作品')
            .fontSize(12)
            .fontFamily('HarmonyOS Sans')
            .fontColor(AppTheme.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.deleteFailed ? '删除失败' : this.works.length.toString() + ' 个作品')
          .fontSize(11)
          .fontFamily('HarmonyOS Sans')
          .fontWeight(FontWeight.Bold)
          .fontColor(this.deleteFailed ? '#FF9EA8' : AppTheme.SECONDARY)
          .padding({ left: 11, right: 11, top: 8, bottom: 8 })
          .backgroundColor('#18243A')
          .borderRadius(14)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 14, bottom: 14 })

      Row({ space: 8 }) {
        ForEach(['全部', '文案', '图片', 'PPT', '视频'], (label: string) => {
          Text(label)
            .fontSize(11)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(this.selectedFilter === label ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.selectedFilter === label ? '#FFFFFF' : AppTheme.TEXT_SECONDARY)
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .backgroundColor(this.selectedFilter === label ? AppTheme.PRIMARY : '#141D30')
            .borderRadius(14)
            .onClick(() => this.selectedFilter = label)
        }, (label: string) => label)
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 10 })

      if (this.filteredWorks().length > 0) {
        List({ space: 12 }) {
          ForEach(this.filteredWorks(), (item: WorkItem) => {
            ListItem() {
              Row({ space: 10 }) {
                WorkCard({ item: item })
                  .layoutWeight(1)
                  .onClick(() => this.openWork(item))
                Button(this.deletingId === item.id ? '处理中' : '删除')
                  .width(58)
                  .height(42)
                  .fontSize(12)
                  .fontFamily('HarmonyOS Sans')
                  .fontColor('#FFB4BC')
                  .backgroundColor('#342536')
                  .borderRadius(14)
                  .enabled(this.deletingId.length === 0)
                  .onClick(() => this.confirmDelete(item))
              }
              .width('100%')
            }
          }, (item: WorkItem) => item.id)
        }
        .width('100%')
        .constraintSize({ maxWidth: 840 })
        .layoutWeight(1)
        .padding({ left: 20, right: 20, top: 8, bottom: 20 })
      } else {
        Column({ space: 14 }) {
          Text('AI')
            .width(72)
            .height(72)
            .fontSize(22)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .textAlign(TextAlign.Center)
            .backgroundColor(AppTheme.PRIMARY)
            .borderRadius(24)
          Text(this.selectedFilter === '全部' ? '还没有作品' : '暂无' + this.selectedFilter + '作品')
            .fontSize(22)
            .fontFamily('HarmonyOS Sans')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_PRIMARY)
          Text(this.selectedFilter === '全部'
            ? '完成第一次创作后，作品会自动保存在这里'
            : '切换其他分类，或开始一次新的创作')
            .fontSize(13)
            .fontFamily('HarmonyOS Sans')
            .fontColor(AppTheme.TEXT_SECONDARY)
          Button('开始第一次创作')
            .height(48)
            .fontColor('#FFFFFF')
            .fontFamily('HarmonyOS Sans')
            .backgroundColor(AppTheme.PRIMARY)
            .borderRadius(16)
            .onClick(() => router.pushUrl({ url: RouterPath.CREATE }))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }

      BottomNav({ active: 2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BACKGROUND)
  }
}
