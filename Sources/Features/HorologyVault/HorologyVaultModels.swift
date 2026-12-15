import CoreGraphics
import Foundation

/// 【职责说明】：定义 Piece 6（`HorologyVault` 机芯典藏馆、36 节交互故障课、5 通道 `CoreMIDI` 矩阵与 SHA-256 备份偏好舱）的四档子视图切换枚举。
/// 【设计模式】：多态分页描述符（`HorologyCompactTabDescriptor` Strategy Item）。
/// 【设计原则】：遵循开闭原则（OCP）与 DRY 原则，直接复用共享 `HorologyCompactSubTabBar` 实现全尺寸自适应分段切换。
public enum VaultSubSection: String, HorologyCompactTabDescriptor {
    /// 48 套出厂与自定义钟表机芯陈列馆
    case mechanisms = "mechanisms"
    /// 36 节渐进式声学制琴与复合律动故障诊断课程
    case lessons = "lessons"
    /// 5 通道 `CoreMIDI` 虚拟端口跳线与外接键盘矩阵
    case midiMatrix = "midi"
    /// SHA-256 `.pbx` 备份舱、物理传感器与双主题全局偏好
    case backupAndPrefs = "backup"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }

    /// 面向英文分栏胶囊的精炼标题
    public var tabTitle: String {
        switch self {
        case .mechanisms: return "Vault 48"
        case .lessons: return "Lessons"
        case .midiMatrix: return "CoreMIDI"
        case .backupAndPrefs: return "Backup"
        }
    }

    /// 对应的 SF Symbols 仪器图标
    public var symbolName: String {
        switch self {
        case .mechanisms: return "archivebox.fill"
        case .lessons: return "wrench.and.screwdriver.fill"
        case .midiMatrix: return "cable.connector"
        case .backupAndPrefs: return "lock.shield.fill"
        }
    }

    /// 无障碍与 UI 测试后缀
    public var accessibilitySlug: String { rawValue }
}

/// 【职责说明】：承载单个旋转多边形腔体（`Rotor 0..4`）在典藏馆微型徽章画布中的预计算归一化几何点集与声部色槽索引。
/// 【设计模式】：预计算矢量几何快照（Precomputed Polygon Ring Geometry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零数学运算铁律，由模型工厂预先算好正多边形或欧几里得星腔顶点。
public struct MechanismPolygonRingSpec: Sendable, Equatable, Identifiable {
    /// 所属转子索引 `0...4`
    public let id: Int
    /// 归一化至单位圆盘 `[-1.0, +1.0]^2` 内的闭合顶点坐标序列
    public let normalizedPoints: [CGPoint]
    /// 映射到 `PolyThemeFactory.accentToken(forRotorIndex:)` 的声部色彩索引
    public let colorSlotIndex: Int
    /// 原始多边形边数或欧几里得步数
    public let sideCount: Int
    /// 是否启用了欧几里得星形/异形覆盖
    public let isStarEuclidean: Bool

    /// 【业务意图】：构造预计算的微型转子轮廓点集快照。
    /// 【边界条件】：点集少于 3 个顶点时不构成闭合多边形。
    /// 【副作用说明】：纯值构造。
    public init(
        id: Int,
        normalizedPoints: [CGPoint],
        colorSlotIndex: Int,
        sideCount: Int,
        isStarEuclidean: Bool
    ) {
        self.id = id
        self.normalizedPoints = normalizedPoints
        self.colorSlotIndex = colorSlotIndex
        self.sideCount = sideCount
        self.isStarEuclidean = isStarEuclidean
    }
}

/// 【职责说明】：封装单套出厂或自定义机芯卡片左侧微型机械几何徽章的全部预计算视觉快照。
/// 【设计模式】：不可变预览徽章规格（Immutable Mechanism Badge Geometry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），使 `MechanismMicroPolygonBadgeCanvas` 仅需缩放平移点集，零运行时三角函数开销。
public struct MechanismThumbnailSpec: Sendable, Equatable {
    /// 关联的机芯唯一 ID
    public let presetID: String
    /// 由内到外或行星分布的活跃多边形转子轮廓集
    public let rings: [MechanismPolygonRingSpec]
    /// 复合拍比紧凑徽章（如 `"3 : 4 : 5"`）
    public let ratioBadge: String
    /// 最小公倍数大周期脉冲数
    public let lcmPulses: Int
    /// 拓扑模式（`0` 同心陀飞轮，`1` 行星齿轮，`2` 耦合摆场）
    public let topologyModeRaw: Int

    /// 【业务意图】：从 `HorologyMechanismPreset` 预计算微型多边形与欧几里得星腔轮廓顶点集。
    /// 【边界条件】：若某转子启用 `MechanismEuclideanRotorSpec` 则直接调用 `EuclideanCavityForgeEngine.forgeCavityBlueprint` 提取精确星形顶点；异常时退回正多边形。
    /// 【副作用说明】：纯计算构造，不依赖 UI 框架或音频线程。
    public static func precompute(from preset: HorologyMechanismPreset) -> MechanismThumbnailSpec {
        let sideAddrs: [PolyParameterAddress] = [.rotor0Sides, .rotor1Sides, .rotor2Sides, .rotor3Sides, .rotor4Sides]
        let topologyRaw = Int((preset.parameterValues[.arenaTopologyMode] ?? 0.0).rounded())
        let activeEntries: [(rotorIdx: Int, sides: Int)] = sideAddrs.enumerated().compactMap { idx, addr in
            let s = Int((preset.parameterValues[addr] ?? 0.0).rounded())
            return s >= 3 ? (idx, s) : nil
        }

        let totalActive = max(1, activeEntries.count)
        let euclideanByRotor = Dictionary(
            preset.euclideanRotors.map { ($0.rotorIndex, $0) },
            uniquingKeysWith: { first, _ in first }
        )

        var builtRings: [MechanismPolygonRingSpec] = []
        builtRings.reserveCapacity(activeEntries.count)

        for (orderIndex, entry) in activeEntries.enumerated() {
            let radiusFraction: Double
            if topologyRaw == 1 && totalActive > 1 {
                // 行星齿轮模式：太阳轮略大居于内圈中心，行星轮廓按比例缩放
                radiusFraction = orderIndex == 0 ? 0.56 : 0.90
            } else {
                let step = 0.54 / Double(max(1, totalActive))
                radiusFraction = min(0.92, 0.36 + Double(orderIndex) * step + 0.10)
            }

            let rawUnitPoints: [CGPoint]
            let isStar: Bool
            if let euc = euclideanByRotor[entry.rotorIdx] {
                do {
                    let blueprint = try EuclideanCavityForgeEngine.forgeCavityBlueprint(
                        pulses: euc.pulses,
                        steps: euc.steps,
                        starIndentation: Double(euc.starIndentation),
                        circumradius: radiusFraction
                    )
                    rawUnitPoints = blueprint.vertices
                    isStar = true
                } catch {
                    rawUnitPoints = Self.regularPolygonVertices(sides: entry.sides, radius: radiusFraction)
                    isStar = false
                }
            } else {
                rawUnitPoints = Self.regularPolygonVertices(sides: entry.sides, radius: radiusFraction)
                isStar = false
            }

            let positionedPoints: [CGPoint]
            if topologyRaw == 1 && orderIndex > 0 && totalActive > 1 {
                // 行星从动齿轮分布于外围节圆轨道上
                let satCount = totalActive - 1
                let satAngle = (Double(orderIndex - 1) / Double(satCount)) * 2.0 * Double.pi - Double.pi * 0.5
                let offset = CGPoint(x: 0.58 * Foundation.cos(satAngle), y: 0.58 * Foundation.sin(satAngle))
                positionedPoints = rawUnitPoints.map { pt in
                    CGPoint(x: pt.x * 0.34 + offset.x, y: pt.y * 0.34 + offset.y)
                }
            } else if topologyRaw == 1 && orderIndex == 0 && totalActive > 1 {
                positionedPoints = rawUnitPoints.map { CGPoint(x: $0.x * 0.62, y: $0.y * 0.62) }
            } else {
                positionedPoints = rawUnitPoints
            }

            builtRings.append(
                MechanismPolygonRingSpec(
                    id: entry.rotorIdx,
                    normalizedPoints: positionedPoints,
                    colorSlotIndex: entry.rotorIdx,
                    sideCount: entry.sides,
                    isStarEuclidean: isStar
                )
            )
        }

        return MechanismThumbnailSpec(
            presetID: preset.id,
            rings: builtRings,
            ratioBadge: preset.polyrhythmRatioBadge,
            lcmPulses: preset.polyrhythmCycleLcmPulses,
            topologyModeRaw: topologyRaw
        )
    }

    private static func regularPolygonVertices(sides: Int, radius: Double) -> [CGPoint] {
        let count = max(3, sides)
        return (0..<count).map { idx in
            let angle = (Double(idx) / Double(count)) * 2.0 * Double.pi - Double.pi * 0.5
            return CGPoint(
                x: radius * Foundation.cos(angle),
                y: radius * Foundation.sin(angle)
            )
        }
    }
}

/// 【职责说明】：描述典藏馆机芯陈列卡片在视图层所需的只读聚合展示条目。
/// 【设计模式】：展示视图模型条目（Vault Mechanism Card Presentation Item）。
/// 【设计原则】：遵循单一职责原则（SRP），预解析材料学名、律制简称与缩略矢量几何，消除视图层查表开销。
public struct HorologyVaultCardItem: Sendable, Equatable, Identifiable {
    /// 机芯唯一标识符
    public let id: String
    /// 完整 24 参数机芯预设快照
    public let preset: HorologyMechanismPreset
    /// 是否已被用户收藏加星
    public let isFavorite: Bool
    /// 是否为用户自定义另存的机芯（支持重命名与删除；出厂 48 套受保护只读）
    public let isCustom: Bool
    /// 关联的声学制琴材料英文名
    public let materialName: String
    /// 当前激活微音律短徽章
    public let temperamentBadge: String
    /// 预计算微型多边形徽章几何快照
    public let thumbnailSpec: MechanismThumbnailSpec
}

/// 【职责说明】：封装一次成功的 SHA-256 `.pbx` 全量典藏馆备份导出产物元数据与文件链接。
/// 【设计模式】：导出归档产物值对象（Signed Vault Export Artifact DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），向系统 `ShareLink` 与 64 位 SHA-256 校验码面板提供不可变数据。
public struct VaultBackupExportArtifact: Sendable, Equatable {
    /// 已原子写入沙盒的 `.pbx` 文件 URL
    public let fileURL: URL
    /// 二进制封装字节总大小
    public let fileSizeBytes: Int
    /// 外层 `PBX2` 字节流的 64 字符小写 SHA-256 密码学摘要
    public let sha256Hex: String
    /// 导出时间
    public let exportedAt: Date
    /// 归档中包含的自定义机芯数量
    public let customMechanismCount: Int
    /// 归档中包含的收藏星标数量
    public let favoriteCount: Int
}

/// 【职责说明】：记录一键字节翻转防篡改自检的结果，直观向用户或 App Review 审核员验证 `CRC32 + SHA-256` 校验拦截能力。
/// 【设计模式】：安全自检诊断快照（Tamper Guard Self-Test Report DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），暴露精确篡改字节偏移量与拦截错误文案。
public struct VaultTamperTestResult: Sendable, Equatable {
    /// 是否成功拦截并拒止篡改档案（必须恒为 `true`）
    public let didInterceptTamperedArchive: Bool
    /// 执行 1-bit 翻转测试的字节偏移位置
    public let flippedByteOffset: Int
    /// 原始健康档案的 SHA-256 前缀
    public let originalSha256Prefix: String
    /// 拦截时生成的纯英文结构化错误标题
    public let errorTitle: String
    /// 拦截时生成的恢复指引文本
    public let errorGuidance: String
}

/// 【职责说明】：承载 Vault 舱内非阻塞操作成功或校验拦截提示条。
/// 【设计模式】：轻量状态反馈消息（Vault Status Banner DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），避免阻断弹窗。
public struct VaultStatusNotice: Sendable, Equatable {
    /// 是否为安全警告或校验拦截（false 表示正常成功反馈）
    public let isWarning: Bool
    /// 纯英文状态标题
    public let title: String
    /// 纯英文补充说明
    public let detail: String
}
