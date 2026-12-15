import Foundation

/// 【职责说明】：统一定义 PolyBox 全栈（实时音频桥、物理制琴求解器、微音律引擎、节奏道场状态机与持久化仓）的结构化错误模型。
/// 【设计模式】：类型化领域异常值对象（Typed Domain Error Algebra）。
/// 【设计原则】：遵循单一职责原则（SRP）与里氏替换原则（LSP），彻底消除生产代码中的静默 try? 吞错行为。
public enum PolyBoxError: Error, Sendable, Equatable, CustomStringConvertible {
    /// 实时无锁指令环已达容量上限（1023 条待消费指令未排空）
    case commandQueueSaturated(capacity: Int)
    /// 参数数值为 NaN/Inf 或超出物理求解器安全定义域
    case nonFiniteOrOutOfDomain(parameterName: String, receivedValue: Double, validMin: Double, validMax: Double)
    /// 受保护的有限状态机拒绝非法阶段跃迁
    case stateTransitionDenied(machineName: String, fromStage: String, attemptedStage: String, reason: String)
    /// 撤销或重做命令历史栈为空
    case commandHistoryEmpty(direction: CommandStackDirection)
    /// .pbx 二进制预设文件魔数不匹配或版本不受支持
    case invalidPresetHeader(expectedMagic: String, foundSummary: String)
    /// .pbx 预设帧 CRC32 或备份清单 SHA-256 完整性摘要校验失败
    case integrityChecksumMismatch(artifactName: String, expectedDigest: String, actualDigest: String)
    /// 共享 App Group 容器或本地原子存储路径不可达
    case storageContainerUnavailable(identifier: String)
    /// 序列化或反序列化结构化数据失败
    case serializationFailure(context: String, underlyingDetail: String)
    /// CoreAudio 硬件音频会话或 AUv3 渲染树初始化失败
    case audioHardwareConfigurationFailed(sampleRate: Double, detail: String)
    /// 欧几里得异形多边形顶点集不足以构成闭合非退化腔体
    case degeneratePolygonGeometry(vertexCount: Int, minimumRequired: Int)
    /// 预设档案或外部微音律/OSC 协议字节流损坏、截断或遭到篡改
    case presetCorruptedOrTampered(reason: String)

    /// 【职责说明】：标识命令历史栈操作方向（撤销或重做）。
    /// 【设计模式】：判别联合辅助枚举（Value Tag）。
    /// 【设计原则】：遵循接口隔离原则（ISP），为错误诊断与 UI 状态提示提供明确语义。
    public enum CommandStackDirection: String, Sendable, Equatable, Codable {
        /// 向历史旧状态回退
        case undo = "Undo"
        /// 向已撤销的新状态重演
        case redo = "Redo"
    }

    /// 【业务意图】：生成面向英文界面的地道专业错误标题，严禁包含任何中文字符或底层堆栈乱码。
    /// 【边界条件】：所有枚举分支均返回非空可读英文标题。
    /// 【副作用说明】：纯计算属性，无外部副作用。
    public var title: String {
        switch self {
        case .commandQueueSaturated:
            return "Real-Time Command Ring Saturated"
        case .nonFiniteOrOutOfDomain:
            return "Acoustic Parameter Out of Domain"
        case .stateTransitionDenied:
            return "Guarded Stage Transition Locked"
        case .commandHistoryEmpty:
            return "Command History Boundary Reached"
        case .invalidPresetHeader:
            return "Unrecognized Mechanism Format"
        case .integrityChecksumMismatch:
            return "Archive Checksum Verification Failed"
        case .storageContainerUnavailable:
            return "Shared Vault Container Unavailable"
        case .serializationFailure:
            return "Mechanism Serialization Fault"
        case .audioHardwareConfigurationFailed:
            return "Audio Engine Configuration Fault"
        case .degeneratePolygonGeometry:
            return "Degenerate Resonator Polygon"
        case .presetCorruptedOrTampered:
            return "Preset or Stream Corrupted"
        }
    }

    /// 【业务意图】：生成面向用户的具体英文诊断描述与恢复指引。
    /// 【边界条件】：所有浮点数值均格式化为固定小数位，避免科学计数法抖动。
    /// 【副作用说明】：纯计算属性，无外部副作用。
    public var recoveryGuidance: String {
        switch self {
        case let .commandQueueSaturated(capacity):
            return "The lock-free audio ring (\(capacity) slots) is momentarily full. Allow the audio thread one frame to drain pending gestures."
        case let .nonFiniteOrOutOfDomain(parameterName, receivedValue, validMin, validMax):
            let formattedMin = String(format: "%.3f", validMin)
            let formattedMax = String(format: "%.3f", validMax)
            let formattedActual = receivedValue.isFinite ? String(format: "%.3f", receivedValue) : "non-finite"
            return "\(parameterName) received \(formattedActual), outside the stable physical interval [\(formattedMin), \(formattedMax)]."
        case let .stateTransitionDenied(machineName, fromStage, attemptedStage, reason):
            return "\(machineName) cannot advance from \(fromStage) to \(attemptedStage): \(reason)"
        case let .commandHistoryEmpty(direction):
            return "No further \(direction.rawValue.lowercased()) steps remain in the current horological editing session."
        case let .invalidPresetHeader(expectedMagic, foundSummary):
            return "Expected a \(expectedMagic) horological archive header, but encountered \(foundSummary)."
        case let .integrityChecksumMismatch(artifactName, expectedDigest, actualDigest):
            return "Integrity check rejected \(artifactName) (expected \(expectedDigest.prefix(10)), computed \(actualDigest.prefix(10)))."
        case let .storageContainerUnavailable(identifier):
            return "Unable to resolve local sandbox or App Group directory for \(identifier)."
        case let .serializationFailure(context, underlyingDetail):
            return "Failed while encoding or decoding \(context): \(underlyingDetail)"
        case let .audioHardwareConfigurationFailed(sampleRate, detail):
            let rateText = String(format: "%.0f Hz", sampleRate)
            return "Audio session could not lock onto \(rateText): \(detail)"
        case let .degeneratePolygonGeometry(vertexCount, minimumRequired):
            return "Polygon forge produced \(vertexCount) vertices; at least \(minimumRequired) distinct vertices are required for a closed cavity."
        case let .presetCorruptedOrTampered(reason):
            return "The preset archive or protocol stream could not be validated: \(reason)"
        }
    }

    /// 【业务意图】：满足 CustomStringConvertible 协议以输出标准化英文日志与断言信息。
    /// 【边界条件】：永不返回空字符串。
    /// 【副作用说明】：纯只读拼接。
    public var description: String {
        "\(title) — \(recoveryGuidance)"
    }
}
