<img src="assets/icon.svg" width="64" height="64" alt="Octopus">

# Octopus — macOS 订阅日历菜单栏工具

轻量、原生的 SwiftUI macOS 菜单栏订阅管理工具。点击菜单栏图标即可呼出月历浮层，一眼看清每月/每年的会员扣费与刷新日期。

## 核心功能
- **菜单栏月历浮层**：周一至周日排列，今日暖橙高亮，非本月斜纹弱化，按月（紫点）/ 按年（黄点）周期标记与单日多订阅徽标。
- **完整订阅管理**：点击任意日期查看/管理当日到期会员；内置 29+ 国内外常见会员模板、域名自动拉取 Favicon、Emoji 与 SF Symbols 图标。
- **多币种与自定义汇率**：支持 CNY / USD / HKD / EUR / JPY / GBP / TWD / SGD，实时折算主币种月均与年度支出。
- **搜索、洞察与备份**：按关键词/周期/币种筛选、未来 30 天即将到期倒计时、标准 JSON 导出与合并/覆盖导入。
- **系统级集成**：原生 `UserNotifications` 到期提醒（支持提前天数与提醒时刻）、`SMAppService` 开机自启动、跟随系统浅色/深色外观。
- **iCloud 跨设备同步**：基于 `NSFileCoordinator` 的 iCloud Drive 协调同步与时间戳/删除墓碑无冲突合并。

## 构建与运行

```bash
# 运行全部单元测试
swift test

# 构建并签名 Release 版 macOS 菜单栏应用
./scripts/build-app.sh release

# 启动应用（将在顶部菜单栏出现日历图标）
open build/Octopus.app
```

如需长期常驻，可将 `build/Octopus.app` 拖入 `/Applications` 目录，并在应用设置中开启「登录 macOS 时自动启动 Octopus」。
