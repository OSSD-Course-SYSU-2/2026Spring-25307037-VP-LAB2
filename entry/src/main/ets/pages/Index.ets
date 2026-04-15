import web_webview from '@ohos.web.webview';

interface GeolocationInvoker {
  invoke(origin: string, allow: boolean, retain: boolean): void;
}

interface GeolocationShowEvent {
  origin: string;
  geolocation: GeolocationInvoker;
}

@Entry
@Component
struct Index {
  controller: web_webview.WebviewController = new web_webview.WebviewController();
  @State inputUrl: string = 'https://www.baidu.com';
  @State isSettingShow: boolean = false;
  @State mockLatitude: number = 39.9042;
  @State mockLongitude: number = 116.4074;

  build() {
    Column() {
      // 地址栏（必须补全）
      Row() {
        TextInput({ text: this.inputUrl, placeholder: '请输入网址' })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.inputUrl = value;
          })
          .onSubmit(() => {
            this.loadUrl(this.inputUrl);
          })
        Button('前往')
          .onClick(() => {
            this.loadUrl(this.inputUrl);
          })
        Button('设置')
          .onClick(() => {
            this.isSettingShow = !this.isSettingShow;
          })
      }
      .width('100%')
      .padding(10)

      if (this.isSettingShow) {
        Column() {
          Text('设置虚拟位置 (纬度, 经度):')
          Row() {
            TextInput({ text: this.mockLatitude.toString() })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.mockLatitude = parseFloat(value);
              })
            Text(',')
            TextInput({ text: this.mockLongitude.toString() })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.mockLongitude = parseFloat(value);
              })
          }

          Button('应用并刷新页面')
            .onClick(() => {
              try {
                this.controller.refresh();
              } catch (error) {
                console.error('刷新页面失败: ' + error.message);
              }
            })
        }
        .width('100%')
        .padding(10)
        .backgroundColor('#F0F0F0')
      }

      Web({ src: this.inputUrl, controller: this.controller })
        .geolocationAccess(true)
        .width('100%')
        .layoutWeight(1)
        .onPageEnd(() => {
          this.injectLocationMockScript();
        })
        .onGeolocationShow((event: GeolocationShowEvent) => {
          // 为了避免系统弹出权限请求，我们直接允许（因为实际位置会被注入的脚本覆盖）
          event.geolocation.invoke(event.origin, true, false);
        })
    }
    .width('100%')
    .height('100%')
  }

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
    const lat = this.mockLatitude;
    const lng = this.mockLongitude;
    try {
      this.controller.runJavaScript(`
      (function() {
        if (window.__locationMockInjected) return;
        window.__locationMockInjected = true;

        navigator.geolocation.getCurrentPosition = function(success, error, options) {
          var mockPosition = {
            coords: {
              latitude: ${lat},
              longitude: ${lng},
              accuracy: 10,
              altitude: null,
              altitudeAccuracy: null,
              heading: null,
              speed: null
            },
            timestamp: Date.now()
          };
          success(mockPosition);
        };

        navigator.geolocation.watchPosition = function(success, error, options) {
          var mockPosition = {
            coords: {
              latitude: ${lat},
              longitude: ${lng},
              accuracy: 10,
              altitude: null,
              altitudeAccuracy: null,
              heading: null,
              speed: null
            },
            timestamp: Date.now()
          };
          success(mockPosition);
          return 123;
        };

        navigator.geolocation.clearWatch = function(id) {};

        console.log('Location mock injected: (${lat}, ${lng})');
      })();
    `, (error) => {
        if (error) console.error('注入脚本失败: ' + error);
      });
    } catch (error) {
      console.error('执行 runJavaScript 时发生异常: ' + error.message);
    }
  }
}