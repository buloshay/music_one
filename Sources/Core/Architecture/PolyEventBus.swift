import Foundation

/// 【职责说明】：定义在 PolyBox 各领域子系统（物理舞台、模态制琴、微音律、共鸣箱、节奏道场与桌面小组件）之间广播的强类型领域事件。
/// 【设计模式】：观察者/发布订阅事件代数（Typed Domain Event Algebra）。
/// 【设计原则】：遵循开闭原则（OCP）与迪米特法则（LoD），彻底解耦物理参数变更与触觉、MIDI、遥测及 Widget 快照同步。
public enum HorologyDomainEvent: Sendable, Equatable {
    /// 核心实时引擎参数发生变更
    case parameterMutated(address: UInt16, normalizedOrPhysicalValue: Double, sourceTag: String)
    /// 主舞台多腔传动拓扑切换（同心陀飞轮 / 行星齿轮系 / 双摆混沌场）
    case topologySwitched(rawTopologyIndex: Int, activeRotorCount: Int)
    /// 舞台发射或摘除声学弹珠
    case marblePopulationChanged(rotorIndex: Int, activeCountInRotor: Int, archetypeRaw: Int)
    /// 多边形某条腔壁边的声学响应模式变更
    case edgeAcousticModeChanged(rotorIndex: Int, edgeIndex: Int, newModeRaw: Int)
    /// 模态制琴工坊更新连续介质本征频率与克拉尼节线网格
    case luthieryModalSolved(bodyKindRaw: Int, fundamentalHz: Double, highestPartialRatio: Double)
    /// 微音律工坊切换调律体系或自动吸附至粗糙度极小值凹槽
    case temperamentUpdated(temperamentRaw: Int, rootMidi: Int, averageRoughness: Double)
    /// 无缝循环磁带台完成 WAV 或多轨 MIDI 导出
    case seamlessLoopExported(barCount: Int, durationSeconds: Double, formatLabel: String)
    /// 复合律动道场完成一轮五阶校准并写入 FSRS 与 Brier 记录
    case polyrhythmCalibrationCommitted(ratioLabel: String, vectorStrengthR: Double, brierScore: Double)
    /// 载入或保存机芯预设
    case presetActivated(presetID: String, displayName: String)
    /// 切换全局双主题（暗房黄铜黑曜石 / 日光白瓷）
    case themeAppearanceSwitched(isDaylightCeramic: Bool)
    /// 切换当前活跃的六档机械工作舱
    case activeWorkbenchChanged(workbenchSlug: String)
    /// 音频硬件路由变化或系统中断恢复重建完成
    case audioHardwareRouteRecovered(sampleRate: Double, reasonSummary: String)
}

/// 【职责说明】：标识一次事件总线订阅句柄，支持按令牌精确注销监听器。
/// 【设计模式】：不透明订阅令牌值对象（Subscription Handle Token）。
/// 【设计原则】：遵循接口隔离原则（ISP），仅暴露唯一 UUID 标识。
public struct PolyEventSubscriptionToken: Hashable, Sendable {
    /// 订阅唯一标识符
    public let rawID: UUID

    /// 【业务意图】：创建新的唯一订阅令牌。
    /// 【边界条件】：默认生成全局唯一 UUID。
    /// 【副作用说明】：无外部副作用。
    public init(rawID: UUID = UUID()) {
        self.rawID = rawID
    }
}

/// 【职责说明】：基于 Swift 6 Actor 隔离实现的线程安全领域事件发布-订阅总线与近期事件环形审计缓冲。
/// 【设计模式】：观察者模式 / 发布-订阅中介者（Actor-Isolated Observer & Event Bus）。
/// 【设计原则】：遵循单一职责原则（SRP）与依赖倒置原则（DIP），零数据竞争地衔接引擎外观层、感官反馈与 Widget 同步器。
public actor PolyEventBus {
    /// 【职责说明】：持有单个领域事件订阅者令牌、调试标签与异步回调闭包的内部注册条目。
    /// 【设计模式】：观察者注册记录值对象（Subscriber Registry Entry）。
    /// 【设计原则】：遵循单一职责原则（SRP），仅供 PolyEventBus Actor 内部维护确定性回调表。
    private struct SubscriberEntry: Sendable {
        let token: PolyEventSubscriptionToken
        let label: String
        let handler: @Sendable (HorologyDomainEvent) async -> Void
    }

    private var subscribers: [PolyEventSubscriptionToken: SubscriberEntry] = [:]
    private var orderedTokens: [PolyEventSubscriptionToken] = []
    private var recentEventHistory: [HorologyDomainEvent] = []
    private let maxHistoryCapacity: Int

    /// 累计已分发的事件总次数（供性能遥测与单元测试断言）
    public private(set) var totalPublishedCount: Int = 0

    /// 【业务意图】：初始化领域事件总线并设定近期事件审计历史容量上限。
    /// 【边界条件】：maxHistoryCapacity 自动钳位在 [16, 512] 区间，杜绝长时间运行内存无限增长。
    /// 【副作用说明】：初始化内部空字典与固定上限环形历史数组。
    public init(maxHistoryCapacity: Int = 128) {
        self.maxHistoryCapacity = min(max(maxHistoryCapacity, 16), 512)
    }

    /// 【业务意图】：注册一个异步 Sendable 事件监听闭包并返回可注销令牌。
    /// 【边界条件】：按注册先后顺序维护确定性广播次序。
    /// 【副作用说明】：将监听器存入 Actor 隔离表。
    @discardableResult
    public func subscribe(
        label: String,
        handler: @escaping @Sendable (HorologyDomainEvent) async -> Void
    ) -> PolyEventSubscriptionToken {
        let token = PolyEventSubscriptionToken()
        let entry = SubscriberEntry(token: token, label: label, handler: handler)
        subscribers[token] = entry
        orderedTokens.append(token)
        return token
    }

    /// 【业务意图】：根据订阅令牌移除对应监听器，释放闭包捕获资源。
    /// 【边界条件】：若令牌不存在或已移除则幂等安全返回 false。
    /// 【副作用说明】：从 subscribers 与 orderedTokens 中剔除该条目。
    @discardableResult
    public func unsubscribe(_ token: PolyEventSubscriptionToken) -> Bool {
        guard subscribers.removeValue(forKey: token) != nil else {
            return false
        }
        orderedTokens.removeAll { $0 == token }
        return true
    }

    /// 【业务意图】：向所有当前活跃订阅者按注册顺序广播一条领域事件并记入有界审计历史。
    /// 【边界条件】：广播前先快照当前订阅者快照，即便某监听器在回调中调用 unsubscribe 亦不会引发迭代冲突。
    /// 【副作用说明】：递增 totalPublishedCount、追加有界历史并逐一 await 订阅回调。
    public func publish(_ event: HorologyDomainEvent) async {
        totalPublishedCount += 1
        if recentEventHistory.count >= maxHistoryCapacity {
            recentEventHistory.removeFirst(recentEventHistory.count - maxHistoryCapacity + 1)
        }
        recentEventHistory.append(event)

        let activeSnapshot: [SubscriberEntry] = orderedTokens.compactMap { subscribers[$0] }
        for subscriber in activeSnapshot {
            if Task.isCancelled {
                break
            }
            await subscriber.handler(event)
        }
    }

    /// 【业务意图】：读取最近广播的领域事件快照列表（按时间升序排列）。
    /// 【边界条件】：返回长度不超过 maxHistoryCapacity 的值拷贝数组。
    /// 【副作用说明】：无状态只读拷贝。
    public func recentEventsSnapshot() -> [HorologyDomainEvent] {
        recentEventHistory
    }

    /// 【业务意图】：返回当前活跃监听器数量。
    /// 【边界条件】：返回值 >= 0。
    /// 【副作用说明】：无状态只读查询。
    public func activeSubscriberCount() -> Int {
        subscribers.count
    }

    /// 【业务意图】：清空历史记录与全部订阅者（供单元测试隔离重置使用）。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：重置所有内部集合与计数器。
    public func resetAllForTesting() {
        subscribers.removeAll()
        orderedTokens.removeAll()
        recentEventHistory.removeAll()
        totalPublishedCount = 0
    }
}
