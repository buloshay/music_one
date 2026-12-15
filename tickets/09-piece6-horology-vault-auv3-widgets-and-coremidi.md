# 09: Piece 6 — 48 机芯典藏馆、SHA-256 `.pbx` 备份舱、5 通道 CoreMIDI 矩阵与 AUv3 / Widget / AppIntents

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 落地 **Piece 6：`HorologyVault` 机芯典藏馆与硬件路由工作台** 及全套系统扩展生态。实现 `Sources/Core/Persistence/`（`PolyPresetCodec` `PBX2` 二进制编解码 + `CryptoKit` SHA-256 规范化全量备份包导入导出与原子落盘仓储）、`HorologyVault` 浏览器（48 套出厂机芯与 36 节声学/律动故障课程检索筛选、实时微型多边形矢量徽章与一键载入）、5 通道 `CoreMIDI` 虚拟端口路由矩阵（支持 5 个转子独立分配 MIDI 通道、力度曲线与外部键盘移调控制）；交付完整 `PolyBoxAUv3` 插件扩展（`aumu / pbxm / PyBx`，24 参数 `AUParameterTree` 宿主自动化映射、零 ARC `internalRenderBlock`、`< 360pt` 宿主窄窗双栏自适应视口）、`PolyBoxWidgetExtension`（`Daily Horology Mechanism` 与 `FSRS Due Polyrhythm` 桌面双小组件，与主应用双主题视觉一致）及 `AppIntents` 快捷唤醒与深链路由。

**Blocked by:** `04`, `05`, `06`, `07`, `08`

**Status:** verified-release-ready

## Acceptance Criteria

- [x] `HorologyVault` 流畅检索筛选全部 48 套出厂机芯与 36 节交互课程并支持自定义机芯收藏、重命名与 `.pbx` / SHA-256 备份包往返导入导出；任意篡改备份文件 1 字节立即被 `CRC32 / SHA-256` 校验拦截并展示清晰非阻塞英文错误横幅（零静默 `try?`）。
- [x] 5 通道 `CoreMIDI` 矩阵按转子 `Rotor 0..4` 准确分发对应通道的 Note On/Off 消息，`MutedRubber` 休止边零消息泄漏，外接 MIDI 输入可实时触发制琴模态池或移调全局根音。
- [x] `PolyBoxAUv3` 嵌入 `PolyBoxHost.app/PlugIns/PolyBoxAUv3.appex`，`AUParameterTree` 完整双向绑定 24 项 `PolyParameterID`，在 `320pt` 窄窗宿主容器下零裁切渲染双栏紧凑控制台。
- [x] `PolyBoxWidgetExtension` 两个小组件在 `systemSmall` / `systemMedium` 尺寸及深浅双主题下排版精致无截断，点击深链 `polybox://open?...` 准确冷启动或热切换至目标工作舱与预设，且绝不覆盖用户正在编辑的未保存主题偏好。

## Slice 3 Verification Note (2026-12-13)

- **统一深链主题优先级与指标保留契约**：已确认统一 3 级深链主题优先级契约（`Ticket01ArchitectureAndBusTests` 与 `Ticket09HorologyVaultAndExtensionsTests` 对齐）以及 `syncWidgetSnapshotPreservingMetrics()` 保留 FSRS/Brier 指标，在双端全量测试中通过验证。
- **双模拟器测试全绿**：通过 `xcodebuild test-without-building -derivedDataPath .gauntlet/DerivedData`，在 `iPhone 17`（`C59F4103-8676-44A3-8E7C-A24E962449EC`，`.gauntlet/reports/final_iphone17_test.log`）与 `iPad (A16)`（`6471C963-F76E-4B58-BB09-5EAB150EA9C8`, `.gauntlet/reports/final_ipad_test.log`）均录得 `PolyBoxTests` **45/45**（`0 failures`）、`PolyBoxUITests` **8/8**（`0 failures`）、`** TEST EXECUTE SUCCEEDED **`。
- **盲评与 Release 归档嵌入验证**：`vault` 在 Round 4 达成 `4/4` 盲评全胜；无签名 Release 归档 `.gauntlet/DerivedData/PolyBoxHost_Release.xcarchive`（`.gauntlet/reports/final_release_archive.log`）录得 `** ARCHIVE SUCCEEDED **`，确认 `PlugIns/PolyBoxAUv3.appex` 与 `PlugIns/PolyBoxWidgetExtension.appex` 完整嵌入且全部 `6` 份 Host/AUv3/Widget `Info.plist` & `PrivacyInfo.xcprivacy` 经 `plutil -lint` 均返回 `: OK`。
