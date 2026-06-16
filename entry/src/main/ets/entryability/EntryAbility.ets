import { UIAbility, AbilityConstant, Want, continuationManager } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { BreakpointSystem } from '../common/utils/BreakpointSystem';

export default class EntryAbility extends UIAbility {
  private breakpointSystem?: BreakpointSystem;
  private continuationToken: number = -1;

  async onWindowStageCreate(windowStage: window.WindowStage) {
    // 初始化断点系统
    this.breakpointSystem = new BreakpointSystem(this.context);
    await this.breakpointSystem.register();

    // 注册流转管理服务
    try {
      this.continuationToken = await continuationManager.register();
      console.info('continuationManager register success, token: ' + this.continuationToken);
    } catch (err) {
      let code = (err as BusinessError).code;
      let message = (err as BusinessError).message;
      console.error(`continuationManager register failed, code: ${code}, message: ${message}`);
    }

    // 加载主页面
    windowStage.loadContent('pages/Index', (err) => {
      if (err) {
        console.error(`Failed to load the main page. Cause: ${JSON.stringify(err)}`);
        return;
      }
      console.info('Main page loaded successfully.');
    });
  }

  // 应用迁移时系统调用，保存状态到 wantParam
  onContinue(wantParam: Record<string, Object>): AbilityConstant.OnContinueResult {
    // 从 AppStorage 读取当前状态（这些值由 Index 页面通过 @StorageLink 自动维护）
    const currentUrl = AppStorage.get<string>('currentUrl') || 'https://www.baidu.com';
    const mockLat = AppStorage.get<number>('mockLatitude') || 39.9042;
    const mockLng = AppStorage.get<number>('mockLongitude') || 116.4074;
    const routePoints = AppStorage.get<string>('routePoints') || '[]';
    const speed = AppStorage.get<number>('speed') || 5;
    const isMoving = AppStorage.get<boolean>('isMoving') || false;

    wantParam['currentUrl'] = currentUrl;
    wantParam['mockLatitude'] = mockLat;
    wantParam['mockLongitude'] = mockLng;
    wantParam['routePoints'] = routePoints;
    wantParam['speed'] = speed;
    wantParam['isMoving'] = isMoving;

    console.info('onContinue: state saved');
    return AbilityConstant.OnContinueResult.AGREE;
  }

  // 目标设备启动时（或应用冷启动时），恢复状态
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    if (want.parameters) {
      const params = want.parameters;
      if (params['currentUrl']) {
        AppStorage.setOrCreate('currentUrl', params['currentUrl'] as string);
        AppStorage.setOrCreate('mockLatitude', params['mockLatitude'] as number);
        AppStorage.setOrCreate('mockLongitude', params['mockLongitude'] as number);
        AppStorage.setOrCreate('routePoints', params['routePoints'] as string);
        AppStorage.setOrCreate('speed', params['speed'] as number);
        AppStorage.setOrCreate('isMoving', params['isMoving'] as boolean);
        console.info('onCreate: state restored from continuation');
      }
    }
  }

  onDestroy() {
    // 注销断点监听
    this.breakpointSystem?.unregister();

    // 注销流转服务
    if (this.continuationToken !== -1) {
      try {
        continuationManager.unregister(this.continuationToken);
        console.info('continuationManager unregister success');
      } catch (err) {
        console.error('continuationManager unregister failed: ' + JSON.stringify(err));
      }
    }
  }
}