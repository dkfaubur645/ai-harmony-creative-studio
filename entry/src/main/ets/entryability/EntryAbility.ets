import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { WorkService } from '../service/WorkService';

const DOMAIN: number = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'AICreativeStudio', 'Application started');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    this.configureSystemBars(windowStage);
    WorkService.getInstance().initialize(this.context).then(() => {
      this.loadHome(windowStage);
    }).catch((error: Error) => {
      hilog.error(DOMAIN, 'AICreativeStudio', 'Failed to initialize local works: %{public}s', error.message);
      this.loadHome(windowStage);
    });
  }

  private configureSystemBars(windowStage: window.WindowStage): void {
    try {
      const mainWindow: window.Window = windowStage.getMainWindowSync();
      mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#050912',
        navigationBarColor: '#050912',
        statusBarContentColor: '#FFFFFF',
        navigationBarContentColor: '#FFFFFF'
      }).catch((error: Error) => {
        hilog.warn(DOMAIN, 'AICreativeStudio',
          'Failed to configure system bars: %{public}s', error.message);
      });
    } catch (error) {
      hilog.warn(DOMAIN, 'AICreativeStudio', 'System bar setup is unavailable');
    }
  }

  private loadHome(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (error) => {
      if (error.code) {
        hilog.error(DOMAIN, 'AICreativeStudio', 'Failed to load page: %{public}s', JSON.stringify(error));
      }
    });
  }
}
