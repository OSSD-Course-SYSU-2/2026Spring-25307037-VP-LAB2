# 虚拟位置浏览器 —— 多端适配的网页定位模拟工具

[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![HarmonyOS](https://img.shields.io/badge/HarmonyOS-NEXT-blue)](https://developer.harmonyos.com)

## 🎯 项目简介

一款基于 HarmonyOS 的浏览器应用，可为任何网页提供**静态虚拟位置**或**动态路径移动**。现已支持**手机、平板、折叠屏**等多设备自适应布局，并实现**跨设备自由流转**，一套代码自动适配不同屏幕，状态无缝迁移。

- ✅ **静态模拟**：手动设定经纬度，网页获取的位置即为你设定的坐标。
- ✅ **路径移动**：自定义多个路径点，设定移动速度，位置平滑移动并循环。
- ✅ **多端自适应**：手机端设置面板可折叠，平板/大屏端自动左右分栏。
- ✅ **自由流转**：支持应用接续，网页与虚拟位置状态可在手机、平板等设备间无缝迁移。
- ✅ **持久化存储**：自动保存所有设置（路径点、速度、静态位置），重启不丢失。

---

## 📱 界面预览

### 设置面板（静态位置 + 路径点列表）
![设置面板1](./screenshots/settings1.png)

### 速度控制与移动开关
![设置面板2](./screenshots/settings2.png)

### 主浏览界面（WebView）
![主界面](./screenshots/main_view.png)

---

## 🚀 快速开始

### 环境要求
- HarmonyOS NEXT 或 HarmonyOS 4.0 及以上设备
- DevEco Studio 5.0+（仅开发需要）

### 安装使用
1. 下载最新 Release 中的 `.hap` 文件。
2. 通过 `hdc install` 或直接传输到手机安装。
3. 打开应用，在地址栏输入任意网址。
4. 点击「设置」展开控制面板：
   - **静态位置**：修改经纬度，点击「应用静态位置并刷新」。
   - **路径移动**：添加/删除路径点，设置速度（米/秒），点击「开始路径移动」。

### 从源码构建
```bash
git clone https://github.com/yourname/virtual-location-browser.git
cd virtual-location-browser
# 使用 DevEco Studio 打开，完成签名后直接运行