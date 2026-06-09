import web_webview from '@ohos.web.webview';
import preferences from '@ohos.data.preferences';
import { promptAction } from '@kit.ArkUI';
import { BreakpointConstants } from '../common/utils/BreakpointSystem';

// ========== 常量定义 ==========
const PREF_NAME = 'VirtualLocationSettings';
const KEY_LATITUDE = 'latitude';
const KEY_LONGITUDE = 'longitude';
const KEY_ROUTE_POINTS = 'routePoints';
const KEY_SPEED = 'speed';

// ========== 接口定义 ==========
interface GeolocationInvoker {
  invoke(origin: string, allow: boolean, retain: boolean): void;
}
interface GeolocationShowEvent {
  origin: string;
  geolocation: GeolocationInvoker;
}
interface RoutePoint {
  lat: number;
  lng: number;
}
interface Position {
  lat: number;
  lng: number;
}

// ========== 主页面组件 ==========
@Entry
@Component
struct Index {
  // 断点系统响应式变量
  @StorageLink(BreakpointConstants.CURRENT_BREAKPOINT) currentBreakpoint: string = 'md';

  controller: web_webview.WebviewController = new web_webview.WebviewController();
  @State inputUrl: string = 'https://www.baidu.com';
  @State isSettingShow: boolean = false;           // 手机端控制设置面板显隐
  @State mockLatitude: number = 39.9042;
  @State mockLongitude: number = 116.4074;
  @State routePoints: RoutePoint[] = [
    { lat: 39.9042, lng: 116.4074 },
    { lat: 39.9163, lng: 116.3972 },
    { lat: 39.9389, lng: 116.3523 }
  ];
  @State speed: number = 5;
  @State isMoving: boolean = false;
  @State newPointLat: string = '';
  @State newPointLng: string = '';

  private intervalId: number = -1;
  private currentSegmentIndex: number = 0;
  private currentSegmentProgress: number = 0;
  private prefs: preferences.Preferences | null = null;

  // ========== 生命周期 ==========
  aboutToAppear() {
    this.loadSettings();
  }

  aboutToDisappear() {
    this.stopMove();
  }

  // ========== 持久化方法 ==========
  async loadSettings() {
    try {
      this.prefs = await preferences.getPreferences(getContext(this), PREF_NAME);
      let lat = await this.prefs.get(KEY_LATITUDE, 39.9042) as number;
      let lng = await this.prefs.get(KEY_LONGITUDE, 116.4074) as number;
      this.mockLatitude = lat;
      this.mockLongitude = lng;
      let spd = await this.prefs.get(KEY_SPEED, 5) as number;
      this.speed = spd;
      let pointsStr = await this.prefs.get(KEY_ROUTE_POINTS, '') as string;
      if (pointsStr) {
        let points = JSON.parse(pointsStr) as RoutePoint[];
        if (points.length >= 2) {
          this.routePoints = points;
        }
      }
    } catch (err) {
      console.error(`加载设置失败: ${err.message}`);
    }
  }

  async saveSetting(key: string, value: number | string) {
    if (!this.prefs) return;
    try {
      await this.prefs.put(key, value);
      await this.prefs.flush();
    } catch (err) {
      console.error(`保存设置失败: ${err.message}`);
    }
  }

  async saveRoutePoints() {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_ROUTE_POINTS, JSON.stringify(this.routePoints));
      await this.prefs.flush();
    } catch (err) {
      console.error(`保存路径点失败: ${err.message}`);
    }
  }

  // ========== WebView 相关 ==========
  loadUrl(url: string) {
    if (url && !url.startsWith('http')) {
      url = 'https://' + url;
    }
    this.inputUrl = url;
    try {
      this.controller.loadUrl(url);
    } catch (error) {
      console.error(`加载网页失败: ${error.message}`);
    }
  }

  injectLocationMockScript() {
    try {
      this.controller.runJavaScript(`
        (function() {
          if (window.__locationMockInjected) return;
          window.__locationMockInjected = true;
          window.__mockLocation = { lat: 0, lng: 0 };
          window.__watchCallbacks = new Map();
          window.__nextWatchId = 1;

          window.__updateMockLocation = function(lat, lng) {
            window.__mockLocation = { lat: lat, lng: lng };
            window.__watchCallbacks.forEach((callback, id) => {
              var position = {
                coords: {
                  latitude: lat,
                  longitude: lng,
                  accuracy: 10,
                  altitude: null,
                  altitudeAccuracy: null,
                  heading: null,
                  speed: null
                },
                timestamp: Date.now()
              };
              callback(position);
            });
          };

          navigator.geolocation.getCurrentPosition = function(success, error, options) {
            var pos = {
              coords: {
                latitude: window.__mockLocation.lat,
                longitude: window.__mockLocation.lng,
                accuracy: 10,
                altitude: null,
                altitudeAccuracy: null,
                heading: null,
                speed: null
              },
              timestamp: Date.now()
            };
            success(pos);
          };

          navigator.geolocation.watchPosition = function(success, error, options) {
            var id = window.__nextWatchId++;
            window.__watchCallbacks.set(id, success);
            var pos = {
              coords: {
                latitude: window.__mockLocation.lat,
                longitude: window.__mockLocation.lng,
                accuracy: 10,
                altitude: null,
                altitudeAccuracy: null,
                heading: null,
                speed: null
              },
              timestamp: Date.now()
            };
            success(pos);
            return id;
          };

          navigator.geolocation.clearWatch = function(id) {
            window.__watchCallbacks.delete(id);
          };

          console.log('Location mock injected (dynamic)');
        })();
      `, (err: Error | undefined) => {
        if (err) console.error('注入脚本失败: ' + err.message);
      });
    } catch (error) {
      console.error('注入脚本异常: ' + error.message);
    }
  }

  updateMockLocation(lat: number, lng: number) {
    try {
      this.controller.runJavaScript(`window.__updateMockLocation(${lat}, ${lng});`);
    } catch (error) {
      console.error('更新位置失败: ' + error.message);
    }
  }

  // ========== 路径移动逻辑 ==========
  startMove() {
    if (this.routePoints.length < 2) return;
    this.stopMove();
    this.isMoving = true;
    this.currentSegmentIndex = 0;
    this.currentSegmentProgress = 0;
    let startPoint = this.routePoints[0];
    this.updateMockLocation(startPoint.lat, startPoint.lng);
    this.intervalId = setInterval(() => {
      if (!this.isMoving) return;
      this.moveStep();
    }, 500);
  }

  stopMove() {
    if (this.intervalId !== -1) {
      clearInterval(this.intervalId);
      this.intervalId = -1;
    }
    this.isMoving = false;
    this.updateMockLocation(this.mockLatitude, this.mockLongitude);
  }

  moveStep() {
    if (this.routePoints.length < 2) {
      this.stopMove();
      return;
    }
    let from = this.routePoints[this.currentSegmentIndex];
    let to = this.routePoints[(this.currentSegmentIndex + 1) % this.routePoints.length];
    let distance = this.haversineDistance(from.lat, from.lng, to.lat, to.lng);
    if (distance <= 0) {
      this.advanceToNextSegment();
      return;
    }
    let stepDistance = this.speed * 0.5;
    let stepProgress = stepDistance / distance;
    let newProgress = this.currentSegmentProgress + stepProgress;
    if (newProgress >= 1.0) {
      this.updateMockLocation(to.lat, to.lng);
      this.advanceToNextSegment();
    } else {
      this.currentSegmentProgress = newProgress;
      let lat = from.lat + (to.lat - from.lat) * newProgress;
      let lng = from.lng + (to.lng - from.lng) * newProgress;
      this.updateMockLocation(lat, lng);
    }
  }

  advanceToNextSegment() {
    this.currentSegmentIndex = (this.currentSegmentIndex + 1) % this.routePoints.length;
    this.currentSegmentProgress = 0;
    let newStart = this.routePoints[this.currentSegmentIndex];
    this.updateMockLocation(newStart.lat, newStart.lng);
  }

  getCurrentPositionFromProgress(): Position {
    if (this.routePoints.length < 2) {
      return { lat: this.mockLatitude, lng: this.mockLongitude };
    }
    let from = this.routePoints[this.currentSegmentIndex];
    let to = this.routePoints[(this.currentSegmentIndex + 1) % this.routePoints.length];
    let lat = from.lat + (to.lat - from.lat) * this.currentSegmentProgress;
    let lng = from.lng + (to.lng - from.lng) * this.currentSegmentProgress;
    return { lat, lng };
  }

  haversineDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371000;
    const phi1 = lat1 * Math.PI / 180;
    const phi2 = lat2 * Math.PI / 180;
    const deltaPhi = (lat2 - lat1) * Math.PI / 180;
    const deltaLambda = (lon2 - lon1) * Math.PI / 180;
    const a = Math.sin(deltaPhi/2) * Math.sin(deltaPhi/2) +
      Math.cos(phi1) * Math.cos(phi2) *
      Math.sin(deltaLambda/2) * Math.sin(deltaLambda/2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    return R * c;
  }

  // ========== UI 构建（响应式布局） ==========
  build() {
    Column() {
      // 顶栏：地址栏 + 菜单按钮（手机端会多一个“设置”按钮，平板端也可以用同一个）
      Row() {
        TextInput({ text: this.inputUrl, placeholder: '请输入网址' })
          .layoutWeight(1)
          .onChange((value: string) => { this.inputUrl = value; })
          .onSubmit(() => { this.loadUrl(this.inputUrl); })
        Button('前往')
          .onClick(() => { this.loadUrl(this.inputUrl); })
        if (this.currentBreakpoint === 'sm') {
          // 手机端显示一个额外的设置按钮（也可复用原有的“设置”按钮，此处保持一致）
          Button('设置')
            .onClick(() => { this.isSettingShow = !this.isSettingShow; })
        }
      }
      .width('100%')
      .padding(10)

      // 主内容区域：根据断点采用不同布局
      if (this.currentBreakpoint === 'sm') {
        // 手机布局：设置面板与 WebView 上下堆叠，通过 isSettingShow 控制面板显隐
        if (this.isSettingShow) {
          this.SettingsPanel()
        }
        this.WebViewContent()
      } else {
        // 平板 / 大屏布局：左右分栏，设置面板常驻左侧，WebView 在右侧
        Row() {
          Column() {
            this.SettingsPanel()
          }
          .width('30%')
          .height('100%')

          Column() {
            this.WebViewContent()
          }
          .width('70%')
          .height('100%')
        }
      }
    }
    .width('100%')
    .height('100%')
  }

  // 设置面板（独立 Builder，避免重复代码）
  @Builder
  SettingsPanel() {
    Column() {
      Scroll() {
        Column() {
          Text('静态虚拟位置')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 5, bottom: 5 })
          Row() {
            Text('纬度:')
            TextInput({ text: this.mockLatitude.toString() })
              .layoutWeight(1)
              .onChange((value: string) => { this.mockLatitude = parseFloat(value); })
          }
          Row() {
            Text('经度:')
            TextInput({ text: this.mockLongitude.toString() })
              .layoutWeight(1)
              .onChange((value: string) => { this.mockLongitude = parseFloat(value); })
          }
          Button('应用静态位置并刷新')
            .onClick(() => {
              this.stopMove();
              this.updateMockLocation(this.mockLatitude, this.mockLongitude);
              this.saveSetting(KEY_LATITUDE, this.mockLatitude);
              this.saveSetting(KEY_LONGITUDE, this.mockLongitude);
              this.controller.refresh();
            })
            .margin({ top: 5, bottom: 10 })

          Divider().margin({ top: 5, bottom: 5 })

          Text('路径移动（自动循环）')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 5 })
          Text('速度 (米/秒):')
            .fontSize(14)
          TextInput({ text: this.speed.toString() })
            .width('100%')
            .onChange((value: string) => {
              this.speed = parseFloat(value);
              this.saveSetting(KEY_SPEED, this.speed);
            })

          Text('路径点列表:')
            .fontSize(14)
            .margin({ top: 5 })
          ForEach(this.routePoints, (point: RoutePoint, index: number) => {
            Row() {
              Text(`点${index+1}: (${point.lat.toFixed(4)}, ${point.lng.toFixed(4)})`)
                .layoutWeight(1)
              Button('删除')
                .onClick(() => {
                  this.routePoints.splice(index, 1);
                  this.saveRoutePoints();
                })
                .backgroundColor(Color.Red)
            }
            .width('100%')
            .margin({ bottom: 2 })
          })

          Text('添加新点:')
            .fontSize(14)
            .margin({ top: 5 })
          Row() {
            TextInput({ placeholder: '纬度', text: this.newPointLat })
              .layoutWeight(1)
              .onChange((value: string) => { this.newPointLat = value; })
            TextInput({ placeholder: '经度', text: this.newPointLng })
              .layoutWeight(1)
              .onChange((value: string) => { this.newPointLng = value; })
            Button('添加')
              .onClick(() => {
                let lat = parseFloat(this.newPointLat);
                let lng = parseFloat(this.newPointLng);
                if (!isNaN(lat) && !isNaN(lng)) {
                  this.routePoints = [...this.routePoints, { lat, lng }];
                  this.newPointLat = '';
                  this.newPointLng = '';
                  this.saveRoutePoints();
                } else {
                  promptAction.showToast({ message: '请输入有效的数字' });
                }
              })
          }

          Row() {
            if (!this.isMoving) {
              Button('开始路径移动')
                .onClick(() => {
                  if (this.routePoints.length < 2) {
                    promptAction.showToast({ message: '至少需要两个路径点' });
                    return;
                  }
                  this.startMove();
                })
                .backgroundColor(Color.Green)
            } else {
              Button('停止移动')
                .onClick(() => {
                  this.stopMove();
                })
                .backgroundColor(Color.Red)
            }
          }
          .width('100%')
          .margin({ top: 10 })
        }
        .width('100%')
        .padding(10)
      }
      .height('100%')
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .backgroundColor('#F0F0F0')
  }

  // WebView 内容（独立 Builder）
  @Builder
  WebViewContent() {
    Web({ src: this.inputUrl, controller: this.controller })
      .geolocationAccess(true)
      .width('100%')
      .height('100%')
      .onPageEnd(() => {
        this.injectLocationMockScript();
        if (this.isMoving && this.currentSegmentIndex >= 0) {
          let pos = this.getCurrentPositionFromProgress();
          this.updateMockLocation(pos.lat, pos.lng);
        } else {
          this.updateMockLocation(this.mockLatitude, this.mockLongitude);
        }
      })
      .onGeolocationShow((event: GeolocationShowEvent) => {
        event.geolocation.invoke(event.origin, true, false);
      })
  }
}