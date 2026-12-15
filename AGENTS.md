# AGENTS.md — PolyBox 重型旗舰工程架构宪章与 Gauntlet 质量门禁规范 (v2.0)

> **Product**: **PolyBox** — *Horological Polyrhythm, Modal Luthiery & Microtonal Acoustic Studio*  
> **Target Audience**: English-speaking Western musicians, sound designers, synth enthusiasts, percussionists & STEM acoustics learners (US, UK, Canada, EU, Australia)  
> **Platform**: Universal Native **iOS 17.0+ & iPadOS 17.0+** (`PolyBoxHost` + `PolyBoxAUv3` + `PolyBoxWidgetExtension` + `AppIntents`)  
> **Language Stack**: **C++17 / ObjC++** (`PolyKinematicsCore`) + **Swift 6.0** (`SWIFT_STRICT_CONCURRENCY = complete`, `SWIFT_TREAT_WARNINGS_AS_ERRORS = YES`) + **Metal 120Hz SDF** + **SwiftUI** + **AVFAudio / AudioToolbox (AUv3)** + **CoreMotion** + **CoreHaptics** + **CoreMIDI** + **CryptoKit** — **Zero third-party dependencies, zero server/API cost**  
> **Gauntlet Visual Benchmarks**: **Patterning 3 / Fugue Machine** (`id1014191410`) × **Moog Animoog Z** (`id1586841361`)

---

## 1. 硬性工程体量、无菌防关联与反注水红线（Hard Quality Gates）

全仓库任何新增或修改文件必须 100% 通过 `.gauntlet/scripts/audit_codebase.py` 自动化门禁：

1. **重型旗舰级生产代码体量（`100,000 ~ 120,000` Non-Padded Production LOC）**
   - 生产源码（`PolyKinematicsCore/` + `Sources/` + `PolyBoxAUv3/` + `WidgetExtension/`，不含 `Tests/`）必须达到 **`>= 100,000` 行**（目标区间 `100,000 ~ 120,000` 行）实质性物理声学算法、多工作舱自定义矢量/着色器仪表、微音律与拍频协和度求解器、FSRS v4.5 节奏内化引擎及 48 套精调机芯/36 节交互课程。
   - **反注水硬指标**：
     - 8 行归一化滑动窗口重复代码块率（8-line Normalized Duplicate Block Ratio）**`< 2.0%`**；
     - 空壳小文件（有效代码行数 `< 25` 行）数量 **`== 0`**；
     - 严禁通过复制粘贴相似结构体或无意义长数组凑行数，所有共用几何、滤波与绘图算子必须提炼为参数化策略或泛型组件。
2. **100% 纯地道美英声学英文 UI（零中文字符泄漏）**
   - 所有用户可见字符串（工作舱标题、遥测仪表读数、制琴材质学名、微音律名、节奏道场诊断提示、Widget 文案、无障碍标签、App Intents 短语）必须采用地道、专业的英美音乐工程与钟表声学术语。
   - 静态扫描强制断言 `Sources/`、`PolyBoxAUv3/`、`WidgetExtension/` 字符串字面量内 **CJK 汉字出现次数 == `0`**。
3. **100% 简体中文结构化文档注释（`///` / `/** ... */`）**
   - 所有 Swift `class`、`struct`、`enum`、`protocol`、`actor` 及 C++ `class`、`struct`、`enum` 必须包含三段式中文类型注释：
     - `/// 【职责说明】：...`
     - `/// 【设计模式】：...`
     - `/// 【设计原则】：...`
   - 所有 `public` / `internal` 方法、初始化器与计算属性必须包含中文说明，核心算法方法须标明：
     - `/// 【业务意图】：...`
     - `/// 【边界条件】：...`
     - `/// 【副作用说明】：...`
4. **与兄弟项目 `demo1_music` (`AetherForge`) 的绝对二进制与符号隔离（防 4.3）**
   - 严禁出现任何 `aether`、`Aether`、`afpatch`、`AetherStudioViewport`、`RigidBodyModalExciter` 等遗留符号，严禁出现通用模板黑名单词（`ContentView`、`HomeView`、`AppManager`、`SettingView`、`CommonUtils`）。
   - 严禁使用系统默认 `TabView`、`UITabBarController`、`List` 或 `Form` 作为核心工作舱容器；全站统一采用原创 **机械凸轮档位轨道（`HorologicalCamModeRail`）** 切换六大深度硬件工作舱。
   - 纯离线架构：全仓 `0` 处 `URLSession` / `NWConnection` / `WKWebView`；冷启动 `0.3s` 内无需任何权限弹窗即自动运行 `#01 Kyoto Tourbillon (3:4:5)` 发声。
5. **并发安全、无障碍与错误处理铁律**
   - Swift 6 严格并发 `complete`，生产代码 **`0` 处 `@unchecked Sendable`**、**`0` 处静默 `try?`**（所有错误必须通过类型化 `PolyBoxError` 显式处理或向上传递）。
   - 双主题（`Smoked Obsidian` 与 `Ceramic Daylight`）所有前景/背景语义色对必须满足 **WCAG 2.1 AA `>= 4.5:1`**（含半透明叠层合成对比度校验）；所有可交互触控热区 **`>= 44×44pt`**。

---

## 2. CoreAudio 实时音频线程铁律（Real-Time Audio Thread Invariants）

1. **零动态堆分配**：`PolyEngineCore::renderFrames()` 调用链内严禁出现 `new`、`delete`、`malloc`、`free`、`std::vector::push_back` 或动态字符串拼接；所有多腔刚体阵列、24 复音 × 8 阶模态谐振器、水琴窟气泡腔、8x8 FDN 互质延迟线（按 `96kHz` 静态预留）及无缝循环内录环形池均在 `prepare()` 一次性静态分配。
2. **零锁与零系统调用**：音频线程内严禁使用 `std::mutex`、`os_unfair_lock`、`dispatch_sync`、文件 I/O 或日志输出。
3. **零 ARC / 零 ObjC 消息发送**：`AVAudioSourceNode` 与 AUv3 `internalRenderBlock` 仅捕获 `polybox::engine::PolyEngineCore*` 裸指针。
4. **无锁跨线程三总线**：
   - 控制写入：`SpscCommandQueue<1024>`（64 字节缓存行对齐 POD 指令环）；
   - 视觉快照：`TripleFrameSnapshotBus`（三槽位原子交换总线，向 120Hz Metal 与 SwiftUI 仪表投递零撕裂 `ArenaTelemetrySnapshot`）；
   - 打击与 MIDI 事件：`SpscStrikeEventRing<512>`（向 `CoreMIDI`、触觉引擎及节奏道场相位分析器输出亚毫秒级时间戳事件）。

---

## 3. 六大设计原则（SOLID + 迪米特法则）

1. **单一职责原则 (SRP)**：C++17 实时运动学与声学内核（`PolyKinematicsCore`）、纯领域数学/制琴/微音律/FSRS 引擎（`Sources/Core/*Engine`）、双主题设计系统与精密画布（`Sources/DesignSystem`）、原子持久化（`Sources/Core/Persistence`）、感官反馈（`Sources/Core/SensoryEngine`）与六大工作舱表现层（`Sources/Features/*`）彻底分离。**严禁在 SwiftUI `View.body` 或 `Canvas` 绘制闭包内直接执行物理积分、模态本征值求解、Plomp-Levelt 拍频积分或文件读写。**
2. **开闭原则 (OCP)**：腔体耦合拓扑（`ArenaTopologyStrategy`）、板梁膜模态求解器（`ModalEigenSolverStrategy`）、琴槌接触模型（`MalletContactStrategy`）、微音律量化器（`TemperamentTuningStrategy`）、共鸣箱反射矩阵（`SoundboxMatrixStrategy`）、FSRS 排程器（`SpacedMasteryStrategy`）与主题工厂（`PolyThemeFactory`）均通过协议多态扩展，严禁巨型硬编码 `switch`。
3. **里氏替换原则 (LSP)**：磁盘原子仓储与内存测试仓储、真机 `CoreHaptics` / `CoreMotion` 驱动与模拟器静默降级实现严格遵守相同契约与数值有界不变量（零 `NaN` / `Inf`）。
4. **接口隔离原则 (ISP)**：按工作舱垂直切分窄协议（`KineticArenaFacadeProtocol`、`ModalLuthieryFacadeProtocol`、`MicrotonalForgeFacadeProtocol`、`SoundboxLooperFacadeProtocol`、`PolyrhythmDojoFacadeProtocol`、`HorologyVaultFacadeProtocol`）。
5. **依赖倒置原则 (DIP)**：`Sources/App/PolyBoxDependencyContainer.swift` 作为唯一组合根（Composition Root），所有 `@Observable @MainActor` ViewModel 与 Facade 仅依赖抽象协议。
6. **迪米特法则 (LoD)**：视图仅访问所属 ViewModel，ViewModel 仅调用对应领域 Facade 与 `PolyEventBus`，严禁跨层链式穿透访问。

---

## 4. 六大强制 GoF 设计模式落地映射

| 设计模式 | PolyBox 核心应用场景 | 代表核心符号 |
| :--- | :--- | :--- |
| **Abstract Factory** | 双主题（暗房黄铜黑曜石 vs. 日光白瓷青铜）色板、拉丝边框、旋钮与示波刻度族统一生产 | `PolyThemeFactory`, `SmokedObsidianThemeFactory`, `CeramicDaylightThemeFactory` |
| **Strategy** | 齿轮耦合运动学、板/梁/膜本征频率、琴槌赫兹接触、历史/世界微音律、8x8 FDN 矩阵、FSRS 与触觉波形 | `ArenaTopologyStrategy`, `ModalEigenSolverStrategy`, `TemperamentTuningStrategy`, `SoundboxMatrixStrategy` |
| **State** | 节奏道场五阶听觉内化流转（`Preview -> Synchronize -> GapAudiation -> PhaseAudit -> Calibrated`）及循环录音机状态机 | `PolyrhythmDrillStateMachine`, `TapeLooperStateMachine` |
| **Observer (Pub-Sub)** | `actor PolyEventBus` 解耦广播碰撞遥测、制琴参数变更、触觉脉冲、MIDI 路由、FSRS 进度与 Widget 快照同步 | `PolyEventBus`, `HorologyDomainEvent` |
| **Decorator** | 可组合的拉丝黄铜倒角、游标分度环、示波荧光辉光、静音橡皮虚线边框等视图修饰器 | `HorologicalBezelDecorator`, `VernierScaleDecorator`, `PhosphorGlowDecorator` |
| **Command** | 多腔几何编辑、静音边编排、制琴板材参数、微音律晶格、XY 变形关键帧的完整多步 `Undo / Redo` 栈 | `UndoableHorologyCommand`, `HorologyCommandHistory` |

---

## 5. 标准目录拓扑（5 Targets + Gauntlet 盲评体系）

```text
music_one/
├── project.yml                         # XcodeGen 规范 (PolyBoxHost, PolyBoxAUv3, PolyBoxWidgetExtension, PolyBoxTests, PolyBoxUITests)
├── AGENTS.md                           # 本工程宪章
├── DESIGN.md                           # 双主题视觉系统、6 大工作舱构图与 Gauntlet 校准规范
├── GAUNTLET_PROGRESS.md                # Gauntlet Loop 实时盲评与代码审计看板
├── Config/
│   └── SigningConfig.xcconfig          # 独立 Bundle ID (com.polybox.horology*) 与 App Group 集中配置
├── .gauntlet/
│   ├── bar/                            # 商业标杆应用实机截图基准 (Fugue Machine / Patterning / Animoog Z)
│   ├── captures/                       # iPhone 17 & iPad (A16) 双主题实机/模拟器截图 (6 Pieces × 4 = 24 张)
│   ├── blind_pairs/                    # 去标签盲评 A/B 配对图与私有 answer_key.json
│   └── scripts/                        # audit_codebase.py, capture_sim.sh, make_blind_pairs.py, update_progress.py
├── PolyKinematicsCore/                 # C++17 / ObjC++ 零分配实时物理声学静态库 (~22,000 LOC)
│   ├── Public/                         # SpscCommandQueue, TripleFrameSnapshotBus, PolyParameterID, C/ObjC 桥接头
│   ├── Kinematics/                     # 同心三腔 + 5 轮行星齿轮啮合 + 混沌双摆引力场 + 6 类弹珠马格努斯碰撞
│   ├── LuthieryDSP/                    # Hertzian 琴槌接触 + 梁/各向异性薄板/圆膜 24×8 模态池
│   ├── ChamberDSP/                     # 水琴窟 Helmholtz 气泡频移器 + 8x8 FDN 共鸣箱 + 无缝 WAV/MIDI 循环导出器
│   └── Bridge/                         # PolyAudioBridge.mm (零 ARC 裸指针实时渲染桥)
├── Sources/                            # Swift 6.0 主应用生产源码 (~78,000 LOC)
│   ├── Core/
│   │   ├── Architecture/               # PolyEventBus, HorologyCommandHistory, StateMachine, SplitMix64RNG, PolyBoxError
│   │   ├── Domain/                     # Sendable 核心领域模型与 Widget 共享快照模型
│   │   ├── LuthieryEngine/             # Chladni 二维驻波节线求解器、板材力学参数库、模态瀑布频响计算器
│   │   ├── MicrotonalEngine/           # Bjorklund 欧几里得异形多边形几何锻造、世界律制库、Plomp-Levelt/Sethares 拍频粗糙度引擎
│   │   ├── ChamberEngine/              # Schroeder 反向积分 RT60/EDT 分析器、XY 四象限物理场景矢量插值器
│   │   ├── RhythmPedagogyEngine/       # 亚毫秒双垫敲击相位分析器、Gap-Click 听觉内化评分、FSRS v4.5、Murphy-Brier 校准
│   │   ├── CuratedCatalog/             # 48 套大师级出厂机芯图鉴 + 36 节渐进式复合律动与声学故障诊断交互课程
│   │   ├── Persistence/                # .pbx 二进制编解码 + Atomic JSON + CryptoKit SHA-256 完整性备份仓
│   │   ├── SensoryEngine/              # CoreMotion 倾角/桌面涡旋融合驱动 + CoreHaptics 钟表棘轮引擎 + 5 通道 CoreMIDI 矩阵
│   │   └── WidgetBridge/               # App Group 共享快照同步器
│   ├── DesignSystem/
│   │   ├── Tokens/                     # Smoked Obsidian & Ceramic Daylight 双主题色板、排版与合成对比度自检器
│   │   ├── Factory/                    # Abstract Factory 与阻尼棘轮旋钮、游标推子、机械拨片组件族
│   │   ├── Decorators/                 # 拉丝黄铜边框、分度刻度环、荧光辉光、静音橡皮垫装饰器
│   │   └── Canvases/                   # 120Hz Metal SDF 舞台、Chladni 克拉尼节线图、Tonnetz 晶格、Sethares 粗糙度曲线、RT60 谱、玫瑰相位图
│   ├── Features/
│   │   ├── KineticArena/               # Piece 1: 同心陀飞轮与行星齿轮啮合多腔物理主舞台
│   │   ├── ModalLuthiery/              # Piece 2: 物理模态制琴工坊（克拉尼节线 + 琴槌接触力学）
│   │   ├── EuclideanMicrotonal/        # Piece 3: 欧几里得异形多边形锻造与微音律/拍频协和度实验台
│   │   ├── SoundboxLooper/             # Piece 4: 水琴窟/8x8 FDN 共鸣箱、XY 矢量场景变形垫与无缝 WAV/MIDI 磁带台
│   │   ├── PolyrhythmDojo/             # Piece 5: 复合律动听觉内化与双手敲击相位校准道场（FSRS + Brier）
│   │   └── HorologyVault/              # Piece 6: 48 机芯典藏图鉴、.pbx 备份管理、CoreMIDI 路由矩阵与全局偏好
│   ├── App/                            # PolyBoxDependencyContainer、HorologicalCamModeRail 自适应机壳、CommandPalette、AppIntents
│   └── Resources/                      # Info.plist, PrivacyInfo.xcprivacy, Assets.xcassets (1024x1024 不透明黄铜机芯图标)
├── PolyBoxAUv3/                        # GarageBand / Logic Pro 沙盒安全 AUv3 乐器与 MIDI 插件扩展 (~6,000 LOC)
├── WidgetExtension/                    # Daily Horology Mechanism + FSRS Due Polyrhythm 桌面小组件 (~4,000 LOC)
└── Tests/
    ├── PolyBoxTests/                   # C++ 物理守恒/零分配桥接测试 + Swift 制琴/微音律/FSRS/持久化确定性单测
    └── PolyBoxUITests/                 # iPhone 17 & iPad (A16) 双主题六大工作舱无截断与交互冒烟测试
```
