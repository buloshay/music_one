import Foundation
import Observation

/// 【职责说明】：定义所有支持可逆撤销与重做的钟表/制琴/律制编辑操作必须实现的命令契约。
/// 【设计模式】：命令模式（GoF Command Pattern）。
/// 【设计原则】：遵循开闭原则（OCP）与单一职责原则（SRP），将参数编辑、静音边切换、弹珠编排与场景变形统一封装为自包含可逆单元。
@MainActor
public protocol UndoableHorologyCommand: AnyObject {
    /// 面向英文界面顶部 Undo/Redo 提示胶囊的简短动作名称（如 "Adjust Mallet Hardness"）
    var actionTitle: String { get }

    /// 可选的高频连续手势合并键（同一旋钮在短时间窗内的连续微调自动合并为单步撤销）
    var coalescingKey: String? { get }

    /// 命令创建时的单调秒级时间戳
    var timestampSeconds: Double { get }

    /// 【业务意图】：正向应用或重演该命令的目标状态变更。
    /// 【边界条件】：若底层参数越界或引擎拒绝状态切换，抛出类型化 PolyBoxError。
    /// 【副作用说明】：修改领域 Facade / 引擎状态。
    func applyForward() throws

    /// 【业务意图】：精确回退至该命令执行前的捕获快照状态。
    /// 【边界条件】：必须与 applyForward 严格互逆，还原误差为 0。
    /// 【副作用说明】：将领域 Facade / 引擎状态恢复至前态。
    func revertBackward() throws

    /// 【业务意图】：当连续高频拖拽具有相同 coalescingKey 时，尝试将更新后的新命令终值吸收到当前栈顶命令中。
    /// 【边界条件】：仅当类型匹配且支持合并时返回 true；默认不合并返回 false。
    /// 【副作用说明】：更新当前命令持有的目标终态值而保留最初的起始回退值。
    func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool
}

/// 【职责说明】：基于泛化前后状态值快照实现的通用闭包型可逆命令，覆盖 90% 的旋钮、滑杆、音阶与几何边状态变更。
/// 【设计模式】：参数化备忘录命令模式（Parameterized Memento Command）。
/// 【设计原则】：遵循里氏替换原则（LSP）与干爽原则（DRY），避免为每个参数重复编写样板命令子类。
@MainActor
public final class ValueSnapshotCommand<Value: Equatable & Sendable>: UndoableHorologyCommand {
    /// 面向 UI 展示的英文操作名称
    public let actionTitle: String
    /// 连续手势合并标识键
    public let coalescingKey: String?
    /// 命令首次创建时间戳
    public let timestampSeconds: Double

    private let previousValue: Value
    private var targetValue: Value
    private let mutator: @MainActor (Value) throws -> Void

    /// 【业务意图】：使用变更前旧值、变更后新值及幂等状态写入闭包构造可逆命令。
    /// 【边界条件】：previousValue 与 targetValue 若相等仍可安全执行，但推荐调用方先行跳过无变化写入。
    /// 【副作用说明】：仅保存值快照与主线程写入闭包，构造时不立即触发 mutator。
    public init(
        actionTitle: String,
        coalescingKey: String? = nil,
        timestampSeconds: Double,
        previousValue: Value,
        targetValue: Value,
        mutator: @escaping @MainActor (Value) throws -> Void
    ) {
        self.actionTitle = actionTitle
        self.coalescingKey = coalescingKey
        self.timestampSeconds = timestampSeconds
        self.previousValue = previousValue
        self.targetValue = targetValue
        self.mutator = mutator
    }

    /// 【业务意图】：将状态推进至 targetValue。
    /// 【边界条件】：透传 mutator 抛出的任何 PolyBoxError。
    /// 【副作用说明】：触发底层状态修改。
    public func applyForward() throws {
        try mutator(targetValue)
    }

    /// 【业务意图】：将状态精确恢复至最初记录的 previousValue。
    /// 【边界条件】：即便经历多次 tryCoalesce 合并，previousValue 始终保持手势起点的原始值。
    /// 【副作用说明】：触发底层状态回滚。
    public func revertBackward() throws {
        try mutator(previousValue)
    }

    /// 【业务意图】：在高频旋钮拖拽期间吸收同一控件的最新 targetValue，防止生成上百条碎片化撤销记录。
    /// 【边界条件】：要求 newerCommand 亦为相同 Value 类型的 ValueSnapshotCommand 且 coalescingKey 非空相等。
    /// 【副作用说明】：原地覆写 self.targetValue。
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        guard let myKey = coalescingKey,
              let other = newerCommand as? ValueSnapshotCommand<Value>,
              other.coalescingKey == myKey else {
            return false
        }
        self.targetValue = other.targetValue
        return true
    }
}

/// 【职责说明】：将多条原子命令打包为单次宏事务的复合命令（如“一键将音阶吸附至 Sethares 粗糙度极小值并重配三腔边数”）。
/// 【设计模式】：宏命令组合模式（Composite Macro Command）。
/// 【设计原则】：遵循单一职责原则（SRP）与原子性原则，回滚时严格按逆序执行子命令还原。
@MainActor
public final class CompositeHorologyCommand: UndoableHorologyCommand {
    /// 宏命令英文标题
    public let actionTitle: String
    /// 宏命令禁止连续合并，恒为 nil
    public let coalescingKey: String? = nil
    /// 创建单调时间戳
    public let timestampSeconds: Double
    private let children: [any UndoableHorologyCommand]

    /// 【业务意图】：组装一组有序子命令为原子撤销单元。
    /// 【边界条件】：children 为空时正向与反向执行均为安全空操作。
    /// 【副作用说明】：持有子命令数组引用。
    public init(actionTitle: String, timestampSeconds: Double, children: [any UndoableHorologyCommand]) {
        self.actionTitle = actionTitle
        self.timestampSeconds = timestampSeconds
        self.children = children
    }

    /// 【业务意图】：按正序依次执行全部子命令；若中途某步失败则自动逆序回滚已生效的前序步骤以保证事务原子性。
    /// 【边界条件】：任一子命令抛错时保证不遗留半途脏状态。
    /// 【副作用说明】：批量修改领域状态。
    public func applyForward() throws {
        var appliedCount = 0
        do {
            for child in children {
                try child.applyForward()
                appliedCount += 1
            }
        } catch {
            if appliedCount > 0 {
                for idx in stride(from: appliedCount - 1, through: 0, by: -1) {
                    do {
                        try children[idx].revertBackward()
                    } catch {
                        // 保留最初导致宏事务中止的首要错误继续向上抛出
                    }
                }
            }
            throw error
        }
    }

    /// 【业务意图】：严格按正序相反方向（LIFO）逐一回滚所有子命令。
    /// 【边界条件】：透传回滚过程中遇到的首个错误。
    /// 【副作用说明】：批量恢复领域状态。
    public func revertBackward() throws {
        for child in children.reversed() {
            try child.revertBackward()
        }
    }

    /// 【业务意图】：宏命令不支持与后续命令合并。
    /// 【边界条件】：恒返回 false。
    /// 【副作用说明】：无。
    public func tryCoalesce(with newerCommand: any UndoableHorologyCommand) -> Bool {
        false
    }
}

/// 【职责说明】：管理全工作站多步撤销/重做双栈、高频手势时间窗合并与重入锁保护的可观测历史协调器。
/// 【设计模式】：命令历史管理器模式（Command History Invoker & Caretaker）。
/// 【设计原则】：遵循单一职责原则（SRP）与迪米特法则（LoD），向顶部工具栏暴露只读 canUndo/canRedo/title 状态。
@MainActor
@Observable
public final class HorologyCommandHistory {
    private var undoStack: [any UndoableHorologyCommand] = []
    private var redoStack: [any UndoableHorologyCommand] = []
    private let maxDepth: Int
    private let coalescingWindowSeconds: Double
    private var isPerformingStackMutation: Bool = false

    /// 当前撤销栈深度
    public var undoCount: Int { undoStack.count }
    /// 当前重做栈深度
    public var redoCount: Int { redoStack.count }
    /// 是否存在可撤销步骤
    public var canUndo: Bool { !undoStack.isEmpty && !isPerformingStackMutation }
    /// 是否存在可重做步骤
    public var canRedo: Bool { !redoStack.isEmpty && !isPerformingStackMutation }
    /// 栈顶可撤销动作英文标题
    public var nextUndoTitle: String? { undoStack.last?.actionTitle }
    /// 栈顶可重做动作英文标题
    public var nextRedoTitle: String? { redoStack.last?.actionTitle }

    /// 【业务意图】：初始化具有有界容量上限与手势合并时间窗的命令历史栈。
    /// 【边界条件】：maxDepth 自动钳位在 [16, 256]（默认 96 步，覆盖不少于 64 步要求），时间窗钳位 >= 0.0。
    /// 【副作用说明】：初始化空撤销栈与重做栈。
    public init(maxDepth: Int = 96, coalescingWindowSeconds: Double = 0.35) {
        self.maxDepth = min(max(maxDepth, 16), 256)
        self.coalescingWindowSeconds = max(0.0, coalescingWindowSeconds)
    }

    /// 【业务意图】：正向执行一条新命令，清空失效的 redoStack，并在时间窗内自动合并同键连续调节。
    /// 【边界条件】：若当前正处于 undo/redo 回放过程中（isPerformingStackMutation == true），拒绝递归嵌套入栈。
    /// 【副作用说明】：执行 command.applyForward()，变更 undoStack 与 redoStack。
    public func execute(_ command: any UndoableHorologyCommand) throws {
        guard !isPerformingStackMutation else {
            return
        }
        isPerformingStackMutation = true
        defer { isPerformingStackMutation = false }

        try command.applyForward()
        redoStack.removeAll()

        if let top = undoStack.last,
           (command.timestampSeconds - top.timestampSeconds) <= coalescingWindowSeconds,
           top.tryCoalesce(with: command) {
            return
        }

        if undoStack.count >= maxDepth {
            undoStack.removeFirst(undoStack.count - maxDepth + 1)
        }
        undoStack.append(command)
    }

    /// 【业务意图】：弹出最近一条已执行命令并回退其状态，同时将其移入重做栈。
    /// 【边界条件】：当 undoStack 为空时显式抛出 PolyBoxError.commandHistoryEmpty(direction: .undo)。
    /// 【副作用说明】：调用 revertBackward() 并更新双栈游标。
    @discardableResult
    public func undoLast() throws -> String {
        guard !undoStack.isEmpty else {
            throw PolyBoxError.commandHistoryEmpty(direction: .undo)
        }
        isPerformingStackMutation = true
        defer { isPerformingStackMutation = false }

        let cmd = undoStack.removeLast()
        do {
            try cmd.revertBackward()
            redoStack.append(cmd)
            return cmd.actionTitle
        } catch {
            undoStack.append(cmd)
            throw error
        }
    }

    /// 【业务意图】：从重做栈弹出最近被撤销的命令并重新正向应用。
    /// 【边界条件】：当 redoStack 为空时显式抛出 PolyBoxError.commandHistoryEmpty(direction: .redo)。
    /// 【副作用说明】：调用 applyForward() 并将其推回 undoStack。
    @discardableResult
    public func redoNext() throws -> String {
        guard !redoStack.isEmpty else {
            throw PolyBoxError.commandHistoryEmpty(direction: .redo)
        }
        isPerformingStackMutation = true
        defer { isPerformingStackMutation = false }

        let cmd = redoStack.removeLast()
        do {
            try cmd.applyForward()
            undoStack.append(cmd)
            return cmd.actionTitle
        } catch {
            redoStack.append(cmd)
            throw error
        }
    }

    /// 【业务意图】：在切换整套出厂机芯或重置会话时清空历史双栈。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：移除全部已缓存命令引用。
    public func clearAll() {
        undoStack.removeAll()
        redoStack.removeAll()
    }
}
