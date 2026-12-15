# DESIGN.md — PolyBox Dual-Theme Visual, Horological Instrumentation & Gauntlet System

> **Aesthetic Direction**: *Horological Brass & Smoked Phosphor Glass*（瑞士陀飞轮钟表黄铜机芯 × 示波器荧光玻璃与白瓷分度盘）  
> **Gauntlet Benchmark Calibration**: **Fugue Machine / Patterning**（精密多头/环形几何节奏仪表的呼吸感与留白）× **Moog Animoog Z**（各向异性金属旋钮、微米级游标刻度与有向距离场流体轨迹）

---

## 1. 视觉识别度与零系统默认控件铁律（Zero Generic Chrome）

1. **严禁系统默认导航与表单**：六大工作舱之间绝不使用 iOS `TabView` 或分组 `List`/`Form`，统一收纳在一套带拉丝倒角的**一体式机械机壳（Adaptive Horological Chassis）**内：
   - **iPhone（Compact Width）**：底部采用 `.safeAreaInset(edge: .bottom)` 悬浮式 **6 档机械凸轮拨盘轨（`HorologicalCamModeRail`）**，确保主画布与主 CTA 按钮永远在首屏可视区内、绝不被底部导航遮挡裁切。
   - **iPad（Regular Width）**：左侧配备不截断的精密金属侧轨或顶部全宽硬件模式矩阵栏（自适应 `>= 860pt` 双栏并排工作台与 `< 860pt` 竖屏上下黄金分割布局），任何尺寸下严禁出现 `...` 省略号断词。
2. **100% 纯英文精密仪器排版（Three-Track Typography）**：
   - **Display / Instrument Titles**：衬线或几何大字号标题（SF Pro Display / New York 混排科学铭牌质感），用于机芯编号与定律标题；
   - **UI & Control Labels**：紧凑高可读无衬线体（SF Pro Text Medium/Semibold），按钮最小触控尺寸 `>= 44×44pt`，紧凑胶囊启用 `ViewThatFits` 或流式换行布局（`FlowLayout`），严禁单词中间硬折行；
   - **Telemetry & Mathematical Readouts**：等宽数字字体（SF Mono `.monospacedDigit()`），用于 `BPM`、音分偏差（`±0.1 ct`）、杨氏模量（`GPa`）、`RT60 (s)`、相位异步误差（`ms`）与 Brier 校准分。

---

## 2. 双主题语义色彩系统（WCAG 2.1 AA >= 4.5:1 全组合含半透明叠层验证）

所有前景文字、徽章胶囊、禁用态控件（严禁依赖默认 `.disabled(true)` 导致透明度发灰失真，必须使用显式语义禁用令牌保证可读性）均通过 `PolyThemeTokens.auditReadableContrast()` 静态审计：

| 语义令牌 (`PolyColorToken`) | `Smoked Obsidian` (Dark · 默认) | `Ceramic Daylight` (Light) | 物理材质隐喻与对比度保证 |
| :--- | :--- | :--- | :--- |
| `chassisVoid` | `#0A0B0E` | `#F5F2EB` | 机芯底盘与深空/白瓷主底色 |
| `panelSurface` | `#13161C` | `#EAE5D9` | 工作舱仪表盘面与侧轨底板 |
| `cardElevated` | `#1B1F28` | `#FFFFFF` | 独立仪器模块卡槽与浮层面板 |
| `bezelHairline` | `#2E3442` | `#C5BCAE` | 1pt 精密机械倒角线与坐标网格线 |
| `inkPrimary` | `#F4F0E6` | `#16181D` | 主标题与核心遥测数值（对比度 > 13.0:1） |
| `inkSecondary` | `#AEB4C0` | `#4C515C` | 坐标轴刻度、旋钮标签与辅助说明（对比度 >= 5.4:1） |
| `accentTourbillonBrass` | `#E8B968` | `#8F5D0E` | 外环低音陀飞轮、主激活态拨片与黄铜游标（配底字对比度 >= 4.7:1） |
| `accentCeladonPhosphor` | `#5AD2BA` | `#0E6E5C` | 中环青瓷腔壁、克拉尼驻波节线与纯律协和凹槽 |
| `accentCopperHarmonic` | `#F28B63` | `#AD3E14` | 内环赤铜腔壁、高八度泛音边与拍频粗糙度峰值告警 |
| `accentCobaltGear` | `#7AB4FF` | `#1956B4` | 行星从动齿轮啮合轨迹与 FSRS 稳定度曲线 |
| `mutedRubberBumper` | `#4E5565` | `#8C8578` | 静音橡皮休止边哑光双虚线缓冲垫 |

---

## 3. 六大硬件工作舱核心画布规范（6 Gauntlet Pieces）

1. **Piece 1 — `KineticArena`（同心陀飞轮与 5 轮行星齿轮多腔舞台）**
   - 120Hz `MTKView` (`ArenaSDFShaders.metal`)：支持 **Concentric Tourbillon（三同心嵌套旋转腔）** 与 **Planetary Gear Train（太阳轮 + 行星从动多边形啮合传动）** 两种几何拓扑一键切换；腔壁撞击时按一维驻波方程实时产生阻尼弦振动，6 类弹珠拥有独立光学材质（空心折射硼硅玻璃环、实心拉丝钨钢核、双环脉冲幽灵分频珠、三叶分裂母珠、磁力线偶极珠、柔光毛毡阻尼珠）。
2. **Piece 2 — `ModalLuthiery`（物理模态制琴工坊）**
   - 左侧/上方为 **二维克拉尼驻波节线交互画布（`ChladniNodalPlateCanvas`）**：实时求解并渲染 $\cos(n\pi x/L_x)\cos(m\pi y/L_y) \pm \cos(m\pi x/L_x)\cos(n\pi y/L_y) = 0$ 等高节线沙纹，用户直接在板面上拖拽 **琴槌敲击十字准星（Strike Point）** 与 **压电拾音器坐标（Pickup Point）**，右侧同步联动 **8 阶模态频率/阻尼瀑布谱** 与 **Hertzian 琴槌接触力滞回曲线图**。
3. **Piece 3 — `EuclideanMicrotonal`（欧几里得异形锻造与微音律协和度实验台）**
   - 上半部并列 **欧几里得星形/异形谐振腔几何锻造盘（`EuclideanPolygonForgeCanvas`）** 与 **二维纯律和声晶格网（`TonnetzLatticeCanvas`，横向纯五度 `3/2`、斜向纯大三度 `5/4` 与七度 `7/4` 节点实时点亮发声）**；下半部为 **Plomp-Levelt / Sethares 感觉拍频粗糙度曲线（`SensoryDissonanceCurveCanvas`）**，动态标出当前制琴泛音谱下的零拍频极小值音程凹槽（例如直观展示为何甘美兰拉伸音阶匹配青铜钟板模态）。
4. **Piece 4 — `SoundboxLooper`（水琴窟 / 8x8 FDN 空间腔与 XY 矢量磁带台）**
   - 包含 **水琴窟陶瓮剖面与气泡上浮啁啾可视化画布（`SuikinkutsuCavityCanvas`）**、**Schroeder 反向积分 RT60 / EDT 能量衰减谱仪**、**A/B/C/D 四象限 XY 矢量场景实时变形垫（`VectorMorphPadCanvas`）** 以及带过零点波形预览的无缝小节对齐 WAV / Type-1 MIDI 循环磁带机。
5. **Piece 5 — `PolyrhythmDojo`（复合律动听觉内化与双垫相位校准道场）**
   - 首屏完整呈现 **左右手双黄铜压感敲击靶垫** + **360° 极坐标圆形玫瑰相位误差直方图（`CircularPhaseRoseCanvas`）** + 五阶训练状态机进度条（`Preview -> Synchronize -> Gap Audiation -> Phase Audit -> Calibrated`）与 **Murphy-Brier 把握度校准可靠性对角线图**，严禁把核心敲击垫或置信度投注按钮挤出 iPhone 首屏折叠线之外。
6. **Piece 6 — `HorologyVault` & Extensions（48 机芯典藏馆、CoreMIDI 矩阵与 Widget / AUv3）**
   - 卡片式机械机芯陈列柜（每张卡片带微型几何腔体矢量缩略徽章、拍比标签与材质光谱条）、5 通道 `CoreMIDI` 跳线矩阵、SHA-256 `.pbx` 备份舱，以及高信息密度的桌面 Widget 与 `< 360pt` 自适应双栏 `PolyBoxAUv3` 宿主插件面板。
