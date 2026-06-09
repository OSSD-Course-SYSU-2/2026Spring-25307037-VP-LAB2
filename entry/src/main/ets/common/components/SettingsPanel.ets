import { RoutePoint } from '../model/GeolocationModels';
import { promptAction } from '@kit.ArkUI';

@Component
export struct SettingsPanel {
  @Link mockLatitude: number;
  @Link mockLongitude: number;
  @Link routePoints: RoutePoint[];
  @Link speed: number;
  @Link isMoving: boolean;
  @Link newPointLat: string;
  @Link newPointLng: string;

  // 回调属性，给予默认空函数以避免未初始化错误
  onStaticApply: () => void = () => {};
  onStartMove: () => void = () => {};
  onStopMove: () => void = () => {};
  onAddPoint: (lat: number, lng: number) => void = (_lat, _lng) => {};
  onDeletePoint: (index: number) => void = (_index) => {};
  onSpeedChange: (speed: number) => void = (_speed) => {};

  build() {
    Column() {
      // 静态虚拟位置
      Text('静态虚拟位置')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 5, bottom: 5 })
      Row() {
        Text('纬度:')
        TextInput({ text: this.mockLatitude.toString() })
          .layoutWeight(1)
          .onChange((val: string) => { this.mockLatitude = parseFloat(val); })
      }
      Row() {
        Text('经度:')
        TextInput({ text: this.mockLongitude.toString() })
          .layoutWeight(1)
          .onChange((val: string) => { this.mockLongitude = parseFloat(val); })
      }
      Button('应用静态位置并刷新')
        .onClick(() => this.onStaticApply())
        .margin({ top: 5, bottom: 10 })

      Divider().margin({ top: 5, bottom: 5 })

      // 路径移动设置
      Text('路径移动（自动循环）')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 5 })
      Text('速度 (米/秒):')
        .fontSize(14)
      TextInput({ text: this.speed.toString() })
        .width('100%')
        .onChange((val: string) => {
          const newSpeed = parseFloat(val);
          this.speed = newSpeed;
          this.onSpeedChange(newSpeed);
        })

      Text('路径点列表:')
        .fontSize(14)
        .margin({ top: 5 })
      ForEach(this.routePoints, (point: RoutePoint, idx: number) => {
        Row() {
          Text(`点${idx + 1}: (${point.lat.toFixed(4)}, ${point.lng.toFixed(4)})`)
            .layoutWeight(1)
          Button('删除')
            .onClick(() => this.onDeletePoint(idx))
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
          .onChange((val: string) => { this.newPointLat = val; })
        TextInput({ placeholder: '经度', text: this.newPointLng })
          .layoutWeight(1)
          .onChange((val: string) => { this.newPointLng = val; })
        Button('添加')
          .onClick(() => {
            const lat = parseFloat(this.newPointLat);
            const lng = parseFloat(this.newPointLng);
            if (!isNaN(lat) && !isNaN(lng)) {
              this.onAddPoint(lat, lng);
            } else {
              promptAction.showToast({ message: '请输入有效的数字' });
            }
          })
      }

      Row() {
        if (!this.isMoving) {
          Button('开始路径移动')
            .onClick(() => this.onStartMove())
            .backgroundColor(Color.Green)
        } else {
          Button('停止移动')
            .onClick(() => this.onStopMove())
            .backgroundColor(Color.Red)
        }
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#F0F0F0')
  }
}