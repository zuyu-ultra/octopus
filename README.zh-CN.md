<p align="center">
  <img src="assets/icon.svg" width="84" height="84" alt="Octopus">
</p>

<h1 align="center">Octopus</h1>

<p align="center">
  轻量、原生的 SwiftUI macOS 菜单栏订阅日历工具。
</p>

<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong> · <a href="https://octopus.zhuyu.wang">官网</a> · <a href="https://github.com/zuyu-ultra/octopus/releases/latest">下载安装包</a>
</p>

---

## 简介

Octopus 安静常驻于 macOS 顶部菜单栏，不占 Dock 栏位、无需登录账号、零 Electron 内存负担。点击菜单栏小章鱼图标，即可一眼看清每月与每年的会员扣费和刷新日期。

## 核心功能

- **菜单栏月历浮层**：周一至周日排列，今日暖橙高亮，非本月日期斜纹弱化，右上角圆点区分按月（紫色）与按年（黄色）周期，单日多项订阅自动合并角标展示。
- **完整订阅管理**：点击任意日期查看/编辑/新增当日到期会员；内置 29+ 国内外常见会员模板（Netflix、Claude、ChatGPT、Cursor、iCloud+、B站、网易云等），支持输入域名自动抓取并本地缓存网站 Favicon，以及 Emoji 与 SF Symbols 自定义图标。
- **多币种与自定义汇率**：支持 `USD`、`CNY`、`HKD`、`EUR`、`JPY`、`GBP`、`TWD`、`SGD` 混合记账，按自定义汇率实时折算月均与全年总支出。
- **搜索、洞察与 JSON 备份**：支持按关键词、周期与币种即时筛选；提供未来 30 天即将扣费倒计时与周期占比洞察；支持导出与合并/覆盖导入标准 JSON 备份文件。
- **原生 macOS 系统集成**：基于 `UserNotifications` 的系统级到期提醒（支持提前 0/1/3/7 天、自定义提醒时刻、单条静音与测试通知）；集成 `SMAppService` 开机自启动；支持浅色、深色与跟随系统外观。
- **iCloud Drive 跨设备同步**：基于 `NSFileCoordinator` 协调读写同步文件，结合记录级 `updatedAt` 时间戳与删除墓碑无冲突合并多台 Mac 数据，离线自动降级本地存储。

## 安装方式

### 方式一：直接下载安装包

前往 [GitHub Releases](https://github.com/zuyu-ultra/octopus/releases/latest) 或 [octopus.zhuyu.wang](https://octopus.zhuyu.wang) 下载 `Octopus-1.0.1-macOS.zip`，解压后将 `Octopus.app` 拖入 `/Applications` 即可使用。

> 运行环境：**macOS 14 Sonoma** 及以上版本（Apple Silicon）。

### 方式二：从源码编译

```bash
git clone https://github.com/zuyu-ultra/octopus.git
cd octopus

# 运行全部单元测试（OctopusCore）
swift test

# 编译并签名 Release 版 .app
./scripts/build-app.sh release

# 启动菜单栏应用
open build/Octopus.app
```

## 数据存储路径

- **本地数据**：`~/Library/Application Support/Octopus/data.json`
- **iCloud Drive 同步（可选）**：`~/Library/Mobile Documents/com~apple~CloudDocs/Octopus/data.json`
- **网站图标缓存**：`~/Library/Caches/Octopus/favicons/`

## 开源协议

[MIT](LICENSE)
