# 虚拟位置浏览器 —— 为网页提供可编程的模拟定位

[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![HarmonyOS](https://img.shields.io/badge/HarmonyOS-NEXT-blue)](https://developer.harmonyos.com)

## 🎯 项目简介

一款基于 HarmonyOS 的浏览器应用，可为任何网页提供**静态虚拟位置**或**动态路径移动**。适用于隐私保护、地理围栏测试、LBS 应用调试等场景。

- ✅ **静态模拟**：手动设定任意经纬度，网页获取的位置即为你设定的坐标。
- ✅ **路径移动**：自定义多个路径点，设定移动速度，位置平滑移动并循环。
- ✅ **持久化存储**：自动保存所有设置（路径点、速度、静态位置），下次打开无需重设。
- ✅ **轻量内嵌**：基于 WebView，支持所有标准网页，无痕注入位置脚本。

---

## 📱 界面预览

### 设置面板（静态位置 + 路径移动）
![设置面板](./screenshots/settings1.png)
*静态位置设置及路径点列表*

![路径移动控制](./screenshots/settings2.png)
*速度调节、开始/停止移动按钮*

> 第三张图：浏览器主界面（此处放置你无法上传的百度首页截图，可命名为 `main_view.png`）
![主浏览界面](./screenshots/main_view.png)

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