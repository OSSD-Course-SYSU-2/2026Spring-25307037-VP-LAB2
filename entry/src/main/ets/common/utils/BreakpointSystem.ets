// common/utils/BreakpointSystem.ets
import { common } from '@kit.AbilityKit';
import window from '@ohos.window';

export class BreakpointConstants {
  static readonly CURRENT_BREAKPOINT: string = 'currentBreakpoint';
}

export type BreakpointType = 'sm' | 'md' | 'lg';

export class BreakpointSystem {
  private currentBreakpoint: BreakpointType = 'md';
  private context: common.UIAbilityContext;
  private mainWindow?: window.Window;
  private resizeCallback?: () => void;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  /**
   * 注册窗口大小监听，应在 UIAbility 的 onWindowStageCreate 中调用
   */
  public async register(): Promise<void> {
    try {
      this.mainWindow = await window.getLastWindow(this.context);
      this.resizeCallback = () => this.updateBreakpoint();
      this.mainWindow.on('windowSizeChange', this.resizeCallback);
      this.updateBreakpoint(); // 立即更新一次
    } catch (err) {
      console.error(`BreakpointSystem 注册失败: ${err.message}`);
    }
  }

  /**
   * 注销监听，避免内存泄漏
   */
  public unregister(): void {
    if (this.mainWindow && this.resizeCallback) {
      this.mainWindow.off('windowSizeChange', this.resizeCallback);
    }
  }

  /**
   * 根据窗口宽度（px）更新断点
   * 注意：这里使用 px 作为粗略判断，若需精确 vp 请自行乘以密度系数
   * 手机宽度通常 < 600vp，平板 600~840vp，大屏 > 840vp
   * 假设屏幕密度为 3（常见 1080p 手机），则 px 阈值约为 1800/2520...
   * 为简化，我们直接使用常用 px 阈值（适用于密度约 2~3 的设备）
   */
  private updateBreakpoint(): void {
    if (!this.mainWindow) return;
    const rect = this.mainWindow.getWindowProperties().windowRect;
    const widthPx = rect.width;
    let newBreakpoint: BreakpointType;

    // 以下阈值基于多数设备（密度 2.5~3）经验值，可根据需要调整
    if (widthPx < 600) {
      newBreakpoint = 'sm';      // 手机竖屏
    } else if (widthPx < 840) {
      newBreakpoint = 'md';      // 折叠屏展开或小平板
    } else {
      newBreakpoint = 'lg';      // 大屏平板或 PC
    }

    this.setBreakpoint(newBreakpoint);
  }

  private setBreakpoint(breakpoint: BreakpointType): void {
    if (this.currentBreakpoint === breakpoint) return;
    this.currentBreakpoint = breakpoint;
    AppStorage.setOrCreate(BreakpointConstants.CURRENT_BREAKPOINT, breakpoint);
    console.info(`断点已切换为: ${breakpoint}`);
  }

  public getCurrentBreakpoint(): BreakpointType {
    return this.currentBreakpoint;
  }
}