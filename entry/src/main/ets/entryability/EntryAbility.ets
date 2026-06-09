import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { BreakpointSystem } from '../common/utils/BreakpointSystem';

export default class EntryAbility extends UIAbility {
  private breakpointSystem?: BreakpointSystem;

  onWindowStageCreate(windowStage: window.WindowStage) {
    // 初始化断点系统并开始监听
    this.breakpointSystem = new BreakpointSystem(this.context);
    this.breakpointSystem.register();

    // 加载主页面
    windowStage.loadContent('pages/Index', (err) => {
      if (err) {
        console.error(`Failed to load the main page. Cause: ${JSON.stringify(err)}`);
        return;
      }
      console.info('Main page loaded successfully.');
    });
  }

  onDestroy() {
    // 注销断点监听，避免内存泄漏
    this.breakpointSystem?.unregister();
  }
}