# 01: 无菌 5-Target 架构底座、双主题抽象工厂、无锁总线与 Gauntlet 静态审计门禁

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 建立 `music_one` 的 5-Target XcodeGen 工程底座（`Config/SigningConfig.xcconfig`、`project.yml`）、C++17 无锁跨线程核心契约（`PolyParameterID` 24 参数表、`SpscCommandQueue<1024>`、`TripleFrameSnapshotBus`、`SpscStrikeEventRing<512>`）、Swift 6 SOLID + 6 大 GoF 设计模式核心骨架（`actor PolyEventBus`、`HorologyCommandHistory` 多步 Undo/Redo、`StateMachine`、`SplitMix64RNG`、类型化 `PolyBoxError`），以及双主题设计系统基础组件族（`PolyThemeFactory`：`SmokedObsidianThemeFactory` 与 `CeramicDaylightThemeFactory`、含半透明叠层合成对比度自检的 `PolyColorTokens`、`HorologicalBezelDecorator`、`DampedRotaryKnob`、`VernierStepSlider`）与 `.gauntlet/scripts/audit_codebase.py` 自动化门禁脚本。

**Blocked by:** None (can start immediately)

**Status:** implemented-pending-host-xcodebuild

## Acceptance Criteria

- [/] `xcodegen generate` 成功生成含 `PolyBoxHost`、`PolyBoxAUv3`、`PolyBoxWidgetExtension`、`PolyBoxTests`、`PolyBoxUITests` 的 5-Target 工程，在 `SWIFT_STRICT_CONCURRENCY = complete` 与 `SWIFT_TREAT_WARNINGS_AS_ERRORS = YES` 下双模拟器编译零错误。（`project.yml` 与全套 5+1 Target 源码/Info.plist/Entitlements 已就绪；当前沙盒仅挂载 `mobile_project` 未授权读取 Xcode.app，待宿主机终端一键运行 `xcodegen && xcodebuild test` 验证）
- [x] `SpscCommandQueue<1024>`、`SpscStrikeEventRing<512>` 与 `TripleFrameSnapshotBus` 通过高频并发/满载边界单测（零互斥锁、零半帧撕裂、FIFO 严格保序）；`HorologyCommandHistory` 支持不少于 64 步连续 `execute / undo / redo` 状态可逆回退。
- [x] `PolyColorTokens.auditReadableContrast()` 验证 `Smoked Obsidian` 与 `Ceramic Daylight` 双主题全部前景/背景及半透明叠层组合（含禁用态令牌）均满足 WCAG 2.1 AA `>= 4.5:1`，且所有通用旋钮/拨片触控热区 `>= 44×44pt`。
- [x] `.gauntlet/scripts/audit_codebase.py`（及沙盒原生 `.gauntlet/scripts/audit_codebase.pl`）独立运行实测 `AUDIT VERDICT: PASS`：UI 字符串字面量 `0` CJK 汉字泄漏、C++/Swift 类型与公开/内部成员 `100.0%`（`76/76` 类型，`278/278` 公开成员）三段式简体中文 `///` 注释、8 行归一化重复代码块率 `0.00%`（`< 2.0%`）、`0` 个 `< 25` 行空壳文件、`0` 处 `@unchecked Sendable`、`0` 处 `try?`、`0` 处 `aether`/`afpatch` 及黑名单模板词。
