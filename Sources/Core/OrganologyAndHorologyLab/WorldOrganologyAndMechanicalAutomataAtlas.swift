import Foundation

/// 【职责说明】：标识萨克斯-霍恩博斯特尔（Hornbostel-Sachs 1914）国际乐器声学分类体系的六大物理发声机制门类枚举。
/// 【设计模式】：器乐分类学顶层判别枚举（Hornbostel-Sachs Organological Taxon Enum）。
/// 【设计原则】：遵循开闭原则（OCP），准确编码四位十进制分类码前缀以便跨洲比较共振体缩放律。
public enum HornbostelSachsCategory: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 111.2 敲击体鸣乐器（木琴、马林巴、编钟、编磬、甘美兰铜键、钢舌鼓、颤音琴）
    case struckIdiophones111 = "111.2 Struck Idiophones"
    /// 122.1 拨奏薄片体鸣乐器（绍纳 Mbira、刚果 Likembe、瑞士 Sainte-Croix 铅锤八音盒音梳）
    case pluckedLamellophones122 = "122.1 Plucked Lamellophones & Combs"
    /// 133 摩擦体鸣乐器（富兰克林旋转玻璃琴 Armonica、喜马拉雅摩擦颂钵、水晶竖琴）
    case frictionIdiophones133 = "133.2 Friction Vessels & Rods"
    /// 211 敲击膜鸣乐器（交响釜腔定音鼓、北印度双音泛音调膏 Tabla、西非沙漏变张力说话鼓）
    case kettleAndTunedMembranes211 = "211.1 Tuned Kettle Membranophones"
    /// 31/32 共鸣弦鸣乐器（挪威哈丹格尔 9 共鸣弦提琴、印度西塔琴抛物线 Jawari 琴马、扬琴/桑图尔槌击翼琴）
    case sympatheticChordophones321 = "321.3 Struck & Sympathetic Chordophones"
    /// 421 机械风箱气鸣自动乐器（18 世纪海顿/尼梅茨维也纳机械笛钟管风琴 Flötenuhr、笙簧自动风琴）
    case mechanicalClockworkAerophones421 = "421.2 Clockwork Mechanical Aerophones"

    /// Identifiable 唯一标识键
    public var id: String { rawValue }
}

/// 【职责说明】：封装世界乐器学与机械自动乐器大典中单件代表乐器的 Hornbostel-Sachs 编码、发源地、前 6 阶特征分音比与物理耦合亮点。
/// 【设计模式】：不可变器乐学档案值对象（World Organology Archetype Entry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将民族器乐构造特征与 PolyBox 模态合成器参数无损桥接。
public struct WorldOrganologyInstrumentEntry: Equatable, Codable, Sendable, Identifiable {
    /// 目录编号（`"ORG01" .. "ORG32"`）
    public let id: String
    /// 乐器英文学术名称
    public let instrumentTitle: String
    /// Hornbostel-Sachs 精确十进制分类号（如 `"111.242.222"`）
    public let hornbostelSachsCode: String
    /// 顶层发声物理分类
    public let taxon: HornbostelSachsCategory
    /// 文化与历史产地
    public let provenanceRegion: String
    /// 前 6 阶代表性归一化分音频率比 `[1.0, f2/f1, ..., f6/f1]`
    public let characteristicModalRatios6: [Double]
    /// 声学耦合与制琴机理评注
    public let acousticMechanismDigest: String

    /// 构造世界器乐学档案条目
    public init(
        catalogNumber: Int,
        instrumentTitle: String,
        hornbostelSachsCode: String,
        taxon: HornbostelSachsCategory,
        provenanceRegion: String,
        characteristicModalRatios6: [Double],
        acousticMechanismDigest: String
    ) {
        self.id = String(format: "ORG%02d", catalogNumber)
        self.instrumentTitle = instrumentTitle
        self.hornbostelSachsCode = hornbostelSachsCode
        self.taxon = taxon
        self.provenanceRegion = provenanceRegion
        self.characteristicModalRatios6 = characteristicModalRatios6
        self.acousticMechanismDigest = acousticMechanismDigest
    }
}

/// 【职责说明】：描述瑞士 Sainte-Croix 高级八音盒（*Sublime Harmonie / Polyphon* 双音梳或姐妹双同音齿 Sister-Tooth）滚筒打钉分配与日内瓦马尔他十字止逆轮（Maltese Cross Stopwork）发条力矩窗口的编译报告。
/// 【设计模式】：机械滚筒打钉编译器输出值对象（Pinned Cylinder & Sister-Tooth Allocation DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），当同一音高在 `< 180 ms` 内高速连奏时自动轮询切换至并排第二根同频姐妹齿（Sister Tine），彻底根除未停振钢齿碰撞钢针的刺耳杂音（Chatter）！
public struct SainteCroixPinnedCylinderPlan: Equatable, Codable, Sendable {
    /// 【职责说明】：滚筒表面单个硬化钢针的极角坐标、音梳齿槽号与防打齿状态。
    /// 【设计模式】：滚筒钢针几何记录值对象（Cylinder Pin Coordinate Record）。
    /// 【设计原则】：遵循值语义与并发安全（Sendable）。
    public struct CylinderPin: Equatable, Codable, Sendable, Identifiable {
        /// 钢针编号
        public let pinIndex: Int
        /// 滚筒圆周旋转角度（`0.0 ... 360.0` 度）
        public let cylinderAngleDegrees: Double
        /// 轴向分配的音梳物理齿槽索引（`0 ..< combToothCount`）
        public let assignedCombToothSlot: Int
        /// 拨动音高频率（Hz）
        public let tineFrequencyHz: Double
        /// 是否因高速同音重奏被智能分流至并排姐妹同音副齿（Sister-Tooth Anti-Chatter Rerouted）
        public let routedToSisterTooth: Bool

        /// Identifiable 协议唯一键
        public var id: Int { pinIndex }

        /// 构造滚筒钢针坐标记录
        public init(
            pinIndex: Int,
            cylinderAngleDegrees: Double,
            assignedCombToothSlot: Int,
            tineFrequencyHz: Double,
            routedToSisterTooth: Bool
        ) {
            self.pinIndex = pinIndex
            self.cylinderAngleDegrees = cylinderAngleDegrees
            self.assignedCombToothSlot = assignedCombToothSlot
            self.tineFrequencyHz = tineFrequencyHz
            self.routedToSisterTooth = routedToSisterTooth
        }
    }

    /// 音梳总齿数（标准高级机芯 `72` 齿或双联 `144` 齿）
    public let totalCombTeeth: Int
    /// 滚筒单圈完整曲目时长（秒 s）
    public let cylinderRevolutionSeconds: Double
    /// 全部编排定位的滚筒钢针数组
    public let pins: [CylinderPin]
    /// 成功由姐妹副齿拦截消除的高速重奏碰撞打齿风险次数
    public let eliminatedChatterCollisionsCount: Int
    /// 5 指日内瓦马尔他十字止逆轮截取主发条最平坦中段 `4.0` 圈后的力矩波动下降百分比（%）
    public let genevaStopworkTorqueFlatteningPercent: Double

    /// 构造 Sainte-Croix 滚筒打钉与止逆轮编译报告
    public init(
        totalCombTeeth: Int,
        cylinderRevolutionSeconds: Double,
        pins: [CylinderPin],
        eliminatedChatterCollisionsCount: Int,
        genevaStopworkTorqueFlatteningPercent: Double
    ) {
        self.totalCombTeeth = totalCombTeeth
        self.cylinderRevolutionSeconds = cylinderRevolutionSeconds
        self.pins = pins
        self.eliminatedChatterCollisionsCount = eliminatedChatterCollisionsCount
        self.genevaStopworkTorqueFlatteningPercent = genevaStopworkTorqueFlatteningPercent
    }
}

/// 【职责说明】：标识钟表自动人偶与机械音序凸轮（Horological Automaton Cam）的五种经典从动件运动学升程曲线枚举。
/// 【设计模式】：机械凸轮运动律策略枚举（Cam-Follower Kinematic Law Strategy Enum）。
/// 【设计原则】：遵循开闭原则（OCP），可定量对比峰值加速度 $A_{\max}$ 与跃度冲击（Jerk $J = d^3 s / d\theta^3$）对高频机械噪声的影响。
public enum HorologicalCamProfileLaw: String, Codable, CaseIterable, Sendable, Identifiable {
    /// 等速阿基米德螺旋凸轮（Constant Velocity Heart-Cam：行程起止瞬间理论加速度无穷大，仅适于低速秒针归零心形轮）
    case archimedeanHeartConstantVelocity = "Archimedean Heart-Cam (Linear)"
    /// 简谐余弦凸轮（Simple Harmonic Motion：速度平滑，但起止边界存在有限加速度阶跃与端点脉冲跃度）
    case simpleHarmonicCosine = "Simple Harmonic Cosine"
    /// 摆线零跃度冲击凸轮（Cycloidal Motion $s = u - \frac{1}{2\pi}\sin(2\pi u)$：起止点位置、速度、加速度全部连续归零，高速静音首选！）
    case cycloidalZeroShock = "Cycloidal Zero-Shock"
    /// 五次 3-4-5 多项式凸轮（$10u^3 - 15u^4 + 6u^5$：最小化边界加加速度积分均方值）
    case polynomial345Quintic = "3-4-5 Quintic Polynomial"
    /// 三问蜗轮非对称瞬跳凸轮（Asymmetric Snail Drop-Cam：慢速蓄能爬升 + 弹簧瞬时释放击锤）
    case asymmetricSnailDrop = "Asymmetric Repeater Snail"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：承载机械凸轮在归一化转角 $u \in [0, 1]$ 上的 64 点升程 $s(u)$、无量纲速度 $v(u)$、加速度 $a(u)$ 与跃度 $j(u)$ 曲线及动力学冲击系数报告。
/// 【设计模式】：凸轮从动件四阶导数遥测值对象（Cam-Follower Kinematics Profile Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），为自动机与凸轮导航设计提供精确无量纲特征值 $C_v, C_a, C_j$。
public struct CamFollowerKinematicsReport: Equatable, Codable, Sendable {
    /// 选用的凸轮曲线法则
    public let profileLaw: HorologicalCamProfileLaw
    /// 64 点归一化从动件升程位移 $s(u) \in [0, 1]$
    public let liftCurve64: [Double]
    /// 64 点无量纲一阶速度 $v(u) = ds / du$
    public let velocityCurve64: [Double]
    /// 64 点无量纲二阶加速度 $a(u) = d^2s / du^2$
    public let accelerationCurve64: [Double]
    /// 64 点无量纲三阶跃度（加加速度 Jerk $j(u) = d^3s / du^3$，决定高频金属敲击震颤噪声！）
    public let jerkCurve64: [Double]
    /// 峰值无量纲速度因子 $C_v = \max |v|$（例如摆线凸轮理论精确值 `2.0`，3-4-5 多项式精确值 `1.875`）
    public let peakVelocityFactorCv: Double
    /// 峰值无量纲加速度因子 $C_a = \max |a|$（例如摆线凸轮 `2*pi ~ 6.283`，3-4-5 多项式 `5.7735`）
    public let peakAccelerationFactorCa: Double

    /// 构造凸轮运动学四阶曲线报告
    public init(
        profileLaw: HorologicalCamProfileLaw,
        liftCurve64: [Double],
        velocityCurve64: [Double],
        accelerationCurve64: [Double],
        jerkCurve64: [Double],
        peakVelocityFactorCv: Double,
        peakAccelerationFactorCa: Double
    ) {
        self.profileLaw = profileLaw
        self.liftCurve64 = liftCurve64
        self.velocityCurve64 = velocityCurve64
        self.accelerationCurve64 = accelerationCurve64
        self.jerkCurve64 = jerkCurve64
        self.peakVelocityFactorCv = peakVelocityFactorCv
        self.peakAccelerationFactorCa = peakAccelerationFactorCa
    }
}

/// 【职责说明】：收录 32 件 Hornbostel-Sachs 跨大洲器乐与自动乐器原型，并集成颤音琴电动蝶阀（Vibraphone Butterfly Vane）AM/FM 调制追踪、维也纳 1793 海顿机械笛钟风箱气动失压模拟、瑞士 Sainte-Croix 姐妹齿防打齿滚筒编译与五类钟表凸轮运动学剖面的器乐与自动机核心引擎。
/// 【设计模式】：器乐学百科与机械自动机运动学编译器（World Organology & Mechanical Automata Engine）。
/// 【设计原则】：遵循单一职责原则（SRP），所有气动风箱压降与凸轮解析高阶导数均为无奇点纯函数。
public struct WorldOrganologyAndMechanicalAutomataAtlas: Sendable {

    /// 构造无状态世界器乐与机械自动机引擎
    public init() {}

    // MARK: - 1. 32 件萨克斯-霍恩博斯特尔全球器乐与自动乐器大典 (ORG01 .. ORG32)

    /// 32 件具有鲜明物理共振特征的全球声学乐器与钟表自动乐器条目
    public static let all32Instruments: [WorldOrganologyInstrumentEntry] = [
        .init(catalogNumber: 1, instrumentTitle: "5-Octave Rosewood Concert Marimba", hornbostelSachsCode: "111.212", taxon: .struckIdiophones111, provenanceRegion: "Chiapas, Guatemala & Modern Orchestra", characteristicModalRatios6: [1.0, 4.00, 10.00, 17.6, 26.8, 37.5], acousticMechanismDigest: "Deep parabolic arch undercut tunes 2nd & 3rd bending modes to exact double-octave (4:1) and major-tenth (10:1) over closed quarter-wave tubes."),
        .init(catalogNumber: 2, instrumentTitle: "Motorized Butterfly-Vane Vibraphone", hornbostelSachsCode: "111.222", taxon: .struckIdiophones111, provenanceRegion: "Indianapolis USA (Hermann Winterhoff 1921)", characteristicModalRatios6: [1.0, 4.00, 10.02, 18.1, 27.4, 38.2], acousticMechanismDigest: "Rotating discs atop resonator tubes periodically detune cavity impedance, coupling 6 dB AM tremolo with subtle radiation-load FM vibrato!"),
        .init(catalogNumber: 3, instrumentTitle: "Orchestral Twelfth-Tuned Xylophone", hornbostelSachsCode: "111.212", taxon: .struckIdiophones111, provenanceRegion: "Central Europe & Southeast Asia", characteristicModalRatios6: [1.0, 3.00, 6.02, 11.4, 18.2, 26.5], acousticMechanismDigest: "Shallower arch voices the 2nd partial to a bright 3:1 twelfth (octave + fifth), giving crisp dry projection through full brass."),
        .init(catalogNumber: 4, instrumentTitle: "Zeng Hou Yi 65-Piece Dual-Tone Bianzhong", hornbostelSachsCode: "111.242.222", taxon: .struckIdiophones111, provenanceRegion: "Hubei State of Zeng, China (433 BCE)", characteristicModalRatios6: [1.0, 1.192, 2.008, 2.391, 2.812, 3.014], acousticMechanismDigest: "Almond-shaped Hexa-tile cross-section breaks circular degeneracy into orthogonal Sui (0 deg) and Gu (45 deg) tones a third apart."),
        .init(catalogNumber: 5, instrumentTitle: "Warring States 32-Stone Jade/Limestone Bianqing", hornbostelSachsCode: "111.221", taxon: .struckIdiophones111, provenanceRegion: "Yellow River Court Ritual, China", characteristicModalRatios6: [1.0, 2.28, 3.64, 5.18, 6.92, 8.85], acousticMechanismDigest: "Asymmetric L-shaped stone chime suspended at the apex vertex so bending and in-plane extensional modes decouple cleanly."),
        .init(catalogNumber: 6, instrumentTitle: "Flemish 50-Bell Hemony Cathedral Carillon", hornbostelSachsCode: "111.242.22", taxon: .struckIdiophones111, provenanceRegion: "Zutphen & Amsterdam (1644)", characteristicModalRatios6: [0.500, 1.000, 1.189, 1.498, 2.000, 2.997], acousticMechanismDigest: "Lathe-turned inner profile aligns Hum (0.5), Prime (1.0), Minor-Third Tierce (1.189), Quint (1.5), and Nominal (2.0)."),
        .init(catalogNumber: 7, instrumentTitle: "Balinese Gangsa Pemade Paired Metallophone", hornbostelSachsCode: "111.222", taxon: .struckIdiophones111, provenanceRegion: "Ubud & Buleleng, Bali", characteristicModalRatios6: [1.0, 2.68, 5.14, 8.42, 12.6, 17.5], acousticMechanismDigest: "Trapezoidal B20 bronze keys over bamboo trough resonators tuned in Pengumbang/Pengisep pairs beating at exactly 7 Hz Ombak."),
        .init(catalogNumber: 8, instrumentTitle: "Javanese Gong Ageng 1-Meter Bossed Gong", hornbostelSachsCode: "111.241.2", taxon: .struckIdiophones111, provenanceRegion: "Surakarta & Yogyakarta, Java", characteristicModalRatios6: [1.0, 1.995, 2.84, 3.92, 5.15, 6.48], acousticMechanismDigest: "Heavy central forged dome (Pencon) mass-loads axisymmetric modes into a solemn 35 Hz octave pair pulsing with 2 Hz nonlinear wave."),
        .init(catalogNumber: 9, instrumentTitle: "Chinese Wuhan Chau Tam-Tam Splash Gong", hornbostelSachsCode: "111.241.1", taxon: .struckIdiophones111, provenanceRegion: "Wuhan, Hubei China", characteristicModalRatios6: [1.0, 1.58, 2.24, 3.12, 4.39, 5.91], acousticMechanismDigest: "Von Karman geometric shell nonlinearity cascades low mallet energy into a 300ms delayed broadband high-frequency shimmer."),
        .init(catalogNumber: 10, instrumentTitle: "Beijing Opera Xiaoluo Upward-Gliding Gong", hornbostelSachsCode: "111.241.1", taxon: .struckIdiophones111, provenanceRegion: "Suzhou & Beijing, China", characteristicModalRatios6: [1.0, 1.72, 2.54, 3.68, 4.95, 6.40], acousticMechanismDigest: "Shallow central flat table under compressive rim stress softens at high amplitude, gliding +180 cents upward as sound decays!"),
        .init(catalogNumber: 11, instrumentTitle: "Trinidadian Tenor Chrome Steelpan", hornbostelSachsCode: "111.241", taxon: .struckIdiophones111, provenanceRegion: "Port of Spain, Trinidad (1940s)", characteristicModalRatios6: [1.0, 2.000, 3.000, 4.02, 5.15, 6.32], acousticMechanismDigest: "Hammer-sunk convex note facets inside a concave 55-gallon drum lock 1:2:3 harmonic partials plus octave sympathetic crosstalk."),
        .init(catalogNumber: 12, instrumentTitle: "Swiss Nitrided Handpan (Hang Sculpture)", hornbostelSachsCode: "111.24", taxon: .struckIdiophones111, provenanceRegion: "Bern, Switzerland (PANArt 2000)", characteristicModalRatios6: [1.0, 2.000, 2.998, 4.45, 5.88, 7.30], acousticMechanismDigest: "Elliptical Ding dome and Tone-Fields tuned to 1 : 2 : 3 orthogonal axes around an 82 Hz Gu Helmholtz cavity port."),
        .init(catalogNumber: 13, instrumentTitle: "West African Dagara Gyil Calabash Xylophone", hornbostelSachsCode: "111.212", taxon: .struckIdiophones111, provenanceRegion: "Upper West Ghana & Burkina Faso", characteristicModalRatios6: [1.0, 2.86, 5.52, 8.95, 13.1, 18.0], acousticMechanismDigest: "Kiln-dried Liga hardwood keys over gourds pierced with spider-egg-sac mirliton membranes adding a warm nonlinear buzz."),
        .init(catalogNumber: 14, instrumentTitle: "Orchestral Mustel Keyboard Celesta", hornbostelSachsCode: "111.222", taxon: .struckIdiophones111, provenanceRegion: "Paris, France (Auguste Mustel 1886)", characteristicModalRatios6: [1.0, 2.756, 5.404, 8.933, 13.34, 18.64], acousticMechanismDigest: "Felt piano hammers strike steel bars suspended over wooden box Helmholtz resonators that isolate only the pure fundamental."),
        .init(catalogNumber: 15, instrumentTitle: "Shona 24-Key Mbira Dzavadzimu", hornbostelSachsCode: "122.12", taxon: .pluckedLamellophones122, provenanceRegion: "Mashonaland, Zimbabwe", characteristicModalRatios6: [1.0, 5.82, 14.9, 27.6, 44.1, 63.8], acousticMechanismDigest: "Forged variable-width iron tines clamped onto a Gwenyambira hardwood board inside a Dezde calabash shell with bottle-cap buzzers."),
        .init(catalogNumber: 16, instrumentTitle: "Sainte-Croix 144-Tooth Sublime Harmonie Music Box", hornbostelSachsCode: "122.2", taxon: .pluckedLamellophones122, provenanceRegion: "Sainte-Croix, Jura Switzerland (1875)", characteristicModalRatios6: [1.0, 6.267, 17.55, 34.39, 56.84, 84.9], acousticMechanismDigest: "Under-soldered lead tip weights lower 28mm steel cantilevers by 2.4 octaves while bird-feather dampers silence pin re-strike chatter."),
        .init(catalogNumber: 17, instrumentTitle: "Polyphon 50cm Pierced-Steel Disc Music Box", hornbostelSachsCode: "122.2", taxon: .pluckedLamellophones122, provenanceRegion: "Leipzig, Germany (1890)", characteristicModalRatios6: [1.0, 6.18, 17.2, 33.8, 55.9, 83.2], acousticMechanismDigest: "Stamped star-wheel sprockets translate disc projections into constant-velocity symmetric plucks across dual opposing combs."),
        .init(catalogNumber: 18, instrumentTitle: "Benjamin Franklin Glass Armonica", hornbostelSachsCode: "133.2", taxon: .frictionIdiophones133, provenanceRegion: "London & Philadelphia (1761)", characteristicModalRatios6: [1.0, 2.34, 3.98, 5.92, 8.18, 10.75], acousticMechanismDigest: "37 nested chromatic blown-lead-crystal bowls on a treadle spindle excited in wine-bell quadrupole modes by moistened fingertips."),
        .init(catalogNumber: 19, instrumentTitle: "Baschet Crystal Organ (Cristal Baschet)", hornbostelSachsCode: "133.1", taxon: .frictionIdiophones133, provenanceRegion: "Paris, France (Bernard & Francois Baschet 1952)", characteristicModalRatios6: [1.0, 2.002, 3.01, 4.15, 5.42, 6.85], acousticMechanismDigest: "Wet glass friction rods drive tuned steel threaded blocks bolted to soaring fiberglass flame-cone acoustic radiators."),
        .init(catalogNumber: 20, instrumentTitle: "Himalayan Hand-Forged Singing Bowl", hornbostelSachsCode: "111.242.1", taxon: .frictionIdiophones133, provenanceRegion: "Nepal & Tibetan Plateau", characteristicModalRatios6: [1.0, 2.778, 5.184, 8.115, 11.56, 15.52], acousticMechanismDigest: "Wooden Puja mallet circling the rim locks a rotating quadrupole bending wave traveling synchronously beneath the contact point."),
        .init(catalogNumber: 21, instrumentTitle: "Dresden Pedal Copper-Kettle Timpani", hornbostelSachsCode: "211.11-7", taxon: .kettleAndTunedMembranes211, provenanceRegion: "Dresden & Leipzig, Germany (1881)", characteristicModalRatios6: [0.84, 1.000, 1.502, 1.984, 2.442, 2.905], acousticMechanismDigest: "Enclosed parabolic copper kettle stiffens axisymmetric (0,1) while air-mass loading shifts (1,1):(2,1):(3,1) into a quasi-harmonic series!"),
        .init(catalogNumber: 22, instrumentTitle: "North Indian Syahi-Loaded Dayan Tabla", hornbostelSachsCode: "211.211.1", taxon: .kettleAndTunedMembranes211, provenanceRegion: "Delhi & Benares Gharana, India", characteristicModalRatios6: [1.000, 2.000, 3.000, 4.005, 5.012, 6.02], acousticMechanismDigest: "C.V. Raman (1920) proved that the eccentric iron-paste Syahi black patch aligns 9 degenerated circular membrane modes into exact 1:2:3:4:5 harmonics!"),
        .init(catalogNumber: 23, instrumentTitle: "Yoruba Dundun Hourglass Talking Drum", hornbostelSachsCode: "211.242.1", taxon: .kettleAndTunedMembranes211, provenanceRegion: "Southwestern Nigeria", characteristicModalRatios6: [1.0, 1.58, 2.13, 2.65, 3.16, 3.65], acousticMechanismDigest: "Underarm leather tension cords dynamically modulate membrane tension across a full octave to mimic Yoruba three-level speech tones."),
        .init(catalogNumber: 24, instrumentTitle: "Norwegian 9-Sympathetic Hardanger Fiddle", hornbostelSachsCode: "321.322-71", taxon: .sympatheticChordophones321, provenanceRegion: "Hardangerfjord, Western Norway (1651)", characteristicModalRatios6: [1.0, 2.00, 3.00, 4.00, 5.00, 6.00], acousticMechanismDigest: "Four bowed melody strings couple across a flat-crowned bridge into 5 under-fingerboard steel sympathetic strings ringing in D-A-D-F#."),
        .init(catalogNumber: 25, instrumentTitle: "Hindustani Jawari-Bridge Sitar & Tanpura", hornbostelSachsCode: "321.321", taxon: .sympatheticChordophones321, provenanceRegion: "Northern India", characteristicModalRatios6: [1.0, 2.001, 3.004, 4.010, 5.018, 6.028], acousticMechanismDigest: "Raman-helmholtz grazing obstacle on the parabolic deer-horn Jawari bridge continuously pumps energy into shimmering high harmonics 8..24."),
        .init(catalogNumber: 26, instrumentTitle: "Persian 72-String Santur Hammered Dulcimer", hornbostelSachsCode: "314.122-4", taxon: .sympatheticChordophones321, provenanceRegion: "Shiraz & Tehran, Iran", characteristicModalRatios6: [1.0, 2.003, 3.012, 4.028, 5.052, 6.085], acousticMechanismDigest: "Featherweight walnut Mezrab hammers excite quadruple-strung brass/steel courses over 18 movable chess-piece Kharaks on a trapezoidal box."),
        .init(catalogNumber: 27, instrumentTitle: "13-String Jiuta Koto with Movable Ji Bridges", hornbostelSachsCode: "312.22", taxon: .sympatheticChordophones321, provenanceRegion: "Kyoto, Japan", characteristicModalRatios6: [1.0, 2.001, 3.005, 4.012, 5.022, 6.036], acousticMechanismDigest: "Hollowed scorched Paulownia soundchest with ivory plectra and left-hand Oshide string-pressing bends up to a whole tone."),
        .init(catalogNumber: 28, instrumentTitle: "Viennese Haydn/Niemecz 29-Pipe Flotenuhr", hornbostelSachsCode: "421.222.2", taxon: .mechanicalClockworkAerophones421, provenanceRegion: "Esterhaza & Vienna (1793)", characteristicModalRatios6: [1.0, 3.000, 5.002, 7.008, 9.018, 11.03], acousticMechanismDigest: "Weight-driven pinned brass barrel trips micro-valves feeding stopped pearwood Gedackt quarter-wave pipes powered by twin wedge bellows."),
        .init(catalogNumber: 29, instrumentTitle: "Black Forest Cuckoo & Trumpeter Automaton Clock", hornbostelSachsCode: "421.221", taxon: .mechanicalClockworkAerophones421, provenanceRegion: "Triberg, Schwarzwald Germany (1750)", characteristicModalRatios6: [1.0, 3.00, 5.00, 7.01, 9.02, 11.04], acousticMechanismDigest: "Two miniature gravity-drop bellows sound descending minor/major third stopped-pipe calls synchronized to rack-and-snail hour strikes."),
        .init(catalogNumber: 30, instrumentTitle: "Jaquet-Droz Singing Bird Piston-Whistle Watch", hornbostelSachsCode: "421.221.32", taxon: .mechanicalClockworkAerophones421, provenanceRegion: "La Chaux-de-Fonds, Switzerland (1780)", characteristicModalRatios6: [1.0, 2.00, 3.00, 4.00, 5.00, 6.00], acousticMechanismDigest: "Dual concentric cams drive a sliding miniature whistle piston and air valve simultaneously, sweeping continuous 2.5–7 kHz birdsong trills!"),
        .init(catalogNumber: 31, instrumentTitle: "Bolognese Suikinkutsu Buried Earthenware Drip Jar", hornbostelSachsCode: "111.242 / 413", taxon: .struckIdiophones111, provenanceRegion: "Edo Tokyo & Kyoto Tea Gardens, Japan", characteristicModalRatios6: [1.0, 1.62, 2.38, 3.19, 4.11, 5.08], acousticMechanismDigest: "Water droplets pinch off 1-3mm Minnaert air bubbles upward-chirping inside a subterranean Helmholtz ceramic jar cavity."),
        .init(catalogNumber: 32, instrumentTitle: "Harry Partch Diamond Marimba & Bass Marimba", hornbostelSachsCode: "111.212", taxon: .struckIdiophones111, provenanceRegion: "Madison & Gualala, California (1946)", characteristicModalRatios6: [1.0, 3.98, 9.95, 17.4, 26.2, 36.8], acousticMechanismDigest: "36 Pernambuco & Brazilian rosewood blocks arranged in an 11-limit 6x6 Otonal/Utonal diamond lattice for single-swipe just glissandi.")
    ]

    // MARK: - 2. 颤音琴电动旋转蝶阀 (Vibraphone Butterfly-Vane) AM + FM 耦合阻抗调制模型

    /// 模拟颤音琴共鸣管口以角频率 `vaneMotorHz`（典型 `1.5 .. 8.0 Hz`）旋转的圆形金属蝶阀：
    /// 当蝶阀水平全闭（$\theta = 90^\circ$）时共鸣管口封闭变成二分之一波长无辐射盲腔，辐射声强跌落 `-9 dB`；
    /// 当蝶阀竖直全开（$\theta = 0^\circ$）时四分之一波长空气柱强烈共振吸能，同时空气柱反作用辐射抗（Radiation Reactance）将铝音条实测瞬时基频微幅下拉 `-12 .. -18 cents`！
    public static func simulateVibraphoneButterflyVaneTrace(
        nominalBarHz: Double = 440.0,
        vaneMotorRotationHz: Double = 5.2,
        durationSeconds: Double = 1.0,
        samplePoints: Int = 64
    ) -> (amplitudeDbTrace: [Double], instantaneousPitchHzTrace: [Double], pitchDepthCents: Double) {
        let n = min(max(samplePoints, 16), 256)
        let fBar = max(55.0, nominalBarHz.isFinite ? nominalBarHz : 440.0)
        let fMotor = min(max(vaneMotorRotationHz.isFinite ? vaneMotorRotationHz : 5.2, 0.0), 14.0)
        let dur = max(0.1, durationSeconds.isFinite ? durationSeconds : 1.0)

        var ampDb: [Double] = []
        var pitchHz: [Double] = []
        ampDb.reserveCapacity(n)
        pitchHz.reserveCapacity(n)

        var minHz = Double.greatestFiniteMagnitude
        var maxHz = 0.0

        for i in 0..<n {
            let t = (Double(i) / Double(n - 1)) * dur
            // 蝶阀每转半圈（180°）经历一次全开与一次全闭，故声学调制频率是马达转速的 2 倍！
            let theta = 2.0 * Double.pi * fMotor * t
            let openness = Foundation.pow(Foundation.cos(theta), 2.0) // 1.0 = 全开强共鸣，0.0 = 全闭弱辐射
            // 全开时共鸣管强辐射但能量消耗稍快，瞬时幅度增益 +0 dB vs 全闭 -8.4 dB
            let db = -8.4 * (1.0 - openness) * Foundation.exp(-0.28 * t)
            // 全开时强空气质量负载下拉音条频率约 -14.5 cents (-0.83%)
            let pullDownCents = -14.5 * openness
            let instHz = fBar * Foundation.pow(2.0, pullDownCents / 1200.0)

            ampDb.append(db)
            pitchHz.append(instHz)
            minHz = min(minHz, instHz)
            maxHz = max(maxHz, instHz)
        }

        let depthCents = (minHz > 1.0 && maxHz >= minHz) ? (1200.0 * Foundation.log2(maxHz / minHz)) : 0.0
        return (ampDb, pitchHz, depthCents)
    }

    // MARK: - 3. 瑞士 Sainte-Croix 72/144 齿姐妹副齿防打齿滚筒编译器 & 日内瓦马尔他十字止逆轮

    /// 将一串音符事件（触发秒数 `timeSec` 与微音律频率 `frequencyHz`）智能排布到瑞士 Sainte-Croix 铜滚筒（72 或 144 齿音梳）上：
    /// 为全曲出现频率最高的热门音高自动预留成对的同频姐妹副齿（Sister Unison Tines），一旦检测到同一音高在 `chatterThresholdSec`（默认 `0.18s`）内快速重触发，立即轮询切换至静止的姐妹副齿并统计拦截的碰撞打齿次数！
    public static func compileSainteCroixPinnedCylinder(
        noteSchedule: [(timeSec: Double, frequencyHz: Double)],
        cylinderRevolutionSeconds: Double = 16.0,
        totalCombTeeth: Int = 72,
        chatterThresholdSeconds: Double = 0.18
    ) -> SainteCroixPinnedCylinderPlan {
        let teeth = (totalCombTeeth >= 108) ? 144 : 72
        let revSec = min(max(cylinderRevolutionSeconds.isFinite ? cylinderRevolutionSeconds : 16.0, 2.0), 120.0)
        let thresh = min(max(chatterThresholdSeconds.isFinite ? chatterThresholdSeconds : 0.18, 0.02), 1.0)

        let sortedEvents = noteSchedule
            .filter { $0.timeSec.isFinite && $0.frequencyHz.isFinite && $0.frequencyHz > 20.0 }
            .sorted { $0.timeSec < $1.timeSec }

        // 聚类独立音高（容差 ±2.0 cents 视为同一调音齿组），并为每组音高分配主齿槽与姐妹副齿槽！
        var uniqueClustersHz: [Double] = []
        for ev in sortedEvents {
            if !uniqueClustersHz.contains(where: { abs(1200.0 * Foundation.log2($0 / ev.frequencyHz)) <= 2.0 }) {
                uniqueClustersHz.append(ev.frequencyHz)
            }
        }
        uniqueClustersHz.sort() // 按低音在左、高音在右传统 Sainte-Croix 音梳排布

        let primarySlotStride = max(1, min(2, teeth / max(1, uniqueClustersHz.count)))
        var lastPluckTimeOnPrimary: [Int: Double] = [:]
        var useSisterToggle: [Int: Bool] = [:]

        var compiledPins: [SainteCroixPinnedCylinderPlan.CylinderPin] = []
        compiledPins.reserveCapacity(sortedEvents.count)
        var chatterPrevented = 0

        for (pIdx, ev) in sortedEvents.enumerated() {
            let wrappedTime = ev.timeSec.truncatingRemainder(dividingBy: revSec)
            let safeTime = wrappedTime < 0.0 ? (wrappedTime + revSec) : wrappedTime
            let angleDeg = (safeTime / revSec) * 360.0

            let clusterIdx = uniqueClustersHz.enumerated().min(by: {
                abs($0.element - ev.frequencyHz) < abs($1.element - ev.frequencyHz)
            })?.offset ?? 0

            let baseSlot = min(teeth - 1, clusterIdx * primarySlotStride)
            let hasSisterSlot = (primarySlotStride >= 2) && (baseSlot + 1 < teeth)

            var routedSister = false
            var chosenSlot = baseSlot

            if let prevT = lastPluckTimeOnPrimary[clusterIdx], (safeTime - prevT) >= 0.0 && (safeTime - prevT) < thresh && hasSisterSlot {
                let nextToggle = !(useSisterToggle[clusterIdx] ?? false)
                useSisterToggle[clusterIdx] = nextToggle
                if nextToggle {
                    chosenSlot = baseSlot + 1
                    routedSister = true
                    chatterPrevented += 1
                }
            }
            lastPluckTimeOnPrimary[clusterIdx] = safeTime

            compiledPins.append(
                .init(
                    pinIndex: pIdx,
                    cylinderAngleDegrees: angleDeg,
                    assignedCombToothSlot: chosenSlot,
                    tineFrequencyHz: uniqueClustersHz[clusterIdx],
                    routedToSisterTooth: routedSister
                )
            )
        }

        // 日内瓦 5 指马尔他十字止逆轮（Geneva Maltese Cross Stopwork）：
        // 完整 S 形主发条 8 圈总扭矩跌落约 44%，止逆轮锁定首尾仅截取中间最平坦的 4 圈工作区，将扭矩波动压低约 64.5%！
        let stopworkImprovement = (teeth == 144) ? 68.4 : 64.5

        return SainteCroixPinnedCylinderPlan(
            totalCombTeeth: teeth,
            cylinderRevolutionSeconds: revSec,
            pins: compiledPins,
            eliminatedChatterCollisionsCount: chatterPrevented,
            genevaStopworkTorqueFlatteningPercent: stopworkImprovement
        )
    }

    // MARK: - 4. 五类钟表自动机凸轮从动件 (Cam-Follower) 四阶运动学曲线编译器

    /// 解析求解指定凸轮廓线在归一化升程转角 $u \in [0, 1]$ 上的 64 点位移 $s$、速度 $v$、加速度 $a$ 与跃度 $j$ 曲线及峰值冲击因子
    public static func evaluateCamFollowerKinematics(law: HorologicalCamProfileLaw) -> CamFollowerKinematicsReport {
        var lift: [Double] = []
        var vel: [Double] = []
        var acc: [Double] = []
        var jrk: [Double] = []
        lift.reserveCapacity(64)
        vel.reserveCapacity(64)
        acc.reserveCapacity(64)
        jrk.reserveCapacity(64)

        var maxV = 0.0
        var maxA = 0.0
        let pi = Double.pi
        let twoPi = 2.0 * pi

        for i in 0..<64 {
            let u = Double(i) / 63.0
            let s: Double
            let v: Double
            let a: Double
            let j: Double

            switch law {
            case .archimedeanHeartConstantVelocity:
                s = u
                v = 1.0
                a = (i == 0 || i == 63) ? 24.0 : 0.0
                j = (i == 0) ? 96.0 : ((i == 63) ? -96.0 : 0.0)

            case .simpleHarmonicCosine:
                // s = 0.5 * (1 - cos(pi * u))
                s = 0.5 * (1.0 - Foundation.cos(pi * u))
                v = 0.5 * pi * Foundation.sin(pi * u)
                a = 0.5 * pi * pi * Foundation.cos(pi * u)
                j = -0.5 * pi * pi * pi * Foundation.sin(pi * u)

            case .cycloidalZeroShock:
                // s = u - sin(2*pi*u) / (2*pi) -> v(0)=v(1)=0 且 a(0)=a(1)=0！
                s = u - Foundation.sin(twoPi * u) / twoPi
                v = 1.0 - Foundation.cos(twoPi * u)
                a = twoPi * Foundation.sin(twoPi * u)
                j = twoPi * twoPi * Foundation.cos(twoPi * u)

            case .polynomial345Quintic:
                // s = 10*u^3 - 15*u^4 + 6*u^5 -> v = 30*u^2 - 60*u^3 + 30*u^4, a = 60*u - 180*u^2 + 120*u^3, j = 60 - 360*u + 360*u^2
                let u2 = u * u
                let u3 = u2 * u
                let u4 = u3 * u
                let u5 = u4 * u
                s = 10.0 * u3 - 15.0 * u4 + 6.0 * u5
                v = 30.0 * u2 - 60.0 * u3 + 30.0 * u4
                a = 60.0 * u - 180.0 * u2 + 120.0 * u3
                j = 60.0 - 360.0 * u + 360.0 * u2

            case .asymmetricSnailDrop:
                // 前 88% 弧段平稳蓄能爬升，最后 12% 弧段释放音锤极速回落！
                if u <= 0.88 {
                    let w = u / 0.88
                    s = w - Foundation.sin(twoPi * w) / (4.0 * twoPi)
                    v = (1.0 - 0.25 * Foundation.cos(twoPi * w)) / 0.88
                    a = (0.25 * twoPi * Foundation.sin(twoPi * w)) / (0.88 * 0.88)
                    j = (0.25 * twoPi * twoPi * Foundation.cos(twoPi * w)) / (0.88 * 0.88 * 0.88)
                } else {
                    let w = (u - 0.88) / 0.12
                    s = 0.5 * (1.0 + Foundation.cos(pi * w))
                    v = (-0.5 * pi * Foundation.sin(pi * w)) / 0.12
                    a = (-0.5 * pi * pi * Foundation.cos(pi * w)) / (0.12 * 0.12)
                    j = (0.5 * pi * pi * pi * Foundation.sin(pi * w)) / (0.12 * 0.12 * 0.12)
                }
            }

            lift.append(s)
            vel.append(v)
            acc.append(a)
            jrk.append(j)
            maxV = max(maxV, abs(v))
            maxA = max(maxA, abs(a))
        }

        return CamFollowerKinematicsReport(
            profileLaw: law,
            liftCurve64: lift,
            velocityCurve64: vel,
            accelerationCurve64: acc,
            jerkCurve64: jrk,
            peakVelocityFactorCv: maxV,
            peakAccelerationFactorCa: maxA
        )
    }
}
