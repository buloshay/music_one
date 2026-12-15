import Foundation

/// 【职责说明】：提供跨平台 100% 位级可复现的 64 位确定性伪随机数生成器（SplitMix64 算法）。
/// 【设计模式】：值类型确定性随机策略（Deterministic Value PRNG）。
/// 【设计原则】：遵循单一职责原则（SRP）与纯函数式状态演进，供水琴窟泊松水滴、弹珠微扰动与离线单测共享可复现随机源。
public struct SplitMix64RNG: RandomNumberGenerator, Sendable, Equatable, Codable {
    /// 当前 64 位内部演进种子状态
    public private(set) var state: UInt64

    /// 【业务意图】：以指定 64 位种子初始化确定性随机数发生器。
    /// 【边界条件】：即使传入 seed == 0，SplitMix64 步进常数亦保证首步立即脱离零态。
    /// 【副作用说明】：仅初始化结构体字段。
    public init(seed: UInt64) {
        self.state = seed
    }

    /// 【业务意图】：推进内部状态并产出下一个均匀分布的 64 位无符号随机整数。
    /// 【边界条件】：采用溢出算术运算符（&+ / &*），在任意初值下严格周期 2^64 无溢出崩溃。
    /// 【副作用说明】：原地更新当前实例的 state 字段。
    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// 【业务意图】：生成 [0.0, 1.0) 左闭右开区间内的高精度双精度均匀分布浮点数。
    /// 【边界条件】：取高 53 位有效尾数除以 2^53，返回值严格 >= 0.0 且 < 1.0。
    /// 【副作用说明】：消耗一次 next() 状态步进。
    public mutating func nextUnitDouble() -> Double {
        let mantissa = next() >> 11
        return Double(mantissa) * 0x1.0p-53
    }

    /// 【业务意图】：生成指定闭区间 [lower, upper] 内的均匀分布双精度随机数。
    /// 【边界条件】：当 lower >= upper 时直接安全返回 lower，绝不崩溃。
    /// 【副作用说明】：当 lower < upper 时消耗一次 next() 状态步进。
    public mutating func nextDouble(in lower: Double, through upper: Double) -> Double {
        guard lower < upper, lower.isFinite, upper.isFinite else {
            return lower
        }
        return lower + (upper - lower) * nextUnitDouble()
    }

    /// 【业务意图】：使用 Box-Muller 变换生成均值为 mean、标准差为 standardDeviation 的高斯正态分布样本。
    /// 【边界条件】：对 u1 施加 1e-12 下界保护防止 log(0) 产生负无穷；standardDeviation <= 0 时直接返回 mean。
    /// 【副作用说明】：消耗两次 next() 状态步进。
    public mutating func nextGaussian(mean: Double = 0.0, standardDeviation: Double = 1.0) -> Double {
        guard standardDeviation > 0.0, mean.isFinite, standardDeviation.isFinite else {
            return mean
        }
        let u1 = max(1.0e-12, nextUnitDouble())
        let u2 = nextUnitDouble()
        let radius = (-2.0 * Foundation.log(u1)).squareRoot()
        let theta = 2.0 * Double.pi * u2
        return mean + standardDeviation * radius * Foundation.cos(theta)
    }

    /// 【业务意图】：生成速率参数为 ratePerSecond 的指数分布等待间隔（秒），用于模拟水琴窟水滴自然泊松滴落时序。
    /// 【边界条件】：ratePerSecond <= 1e-4 时返回上限安全间隔 60.0 秒，u 钳位 >= 1e-12 防除零/无穷。
    /// 【副作用说明】：消耗一次 next() 状态步进。
    public mutating func nextExponentialIntervalSeconds(ratePerSecond: Double) -> Double {
        guard ratePerSecond > 1.0e-4, ratePerSecond.isFinite else {
            return 60.0
        }
        let u = max(1.0e-12, 1.0 - nextUnitDouble())
        return -Foundation.log(u) / ratePerSecond
    }
}

/// 【职责说明】：抽象系统墙钟与高精度单调递增计时器，解除 FSRS 排程器与节奏道场对真实系统时间的硬编码耦合。
/// 【设计模式】：依赖倒置时钟接口（Clock Abstraction Seam）。
/// 【设计原则】：遵循依赖倒置原则（DIP）与里氏替换原则（LSP），允许测试注入可快进的确定性虚拟时钟。
public protocol HorologyClockProtocol: Sendable {
    /// 【业务意图】：获取当前日历时间点（用于 FSRS v4.5 间隔天数计算与备份时间戳）。
    /// 【边界条件】：返回值恒为有效 Date。
    /// 【副作用说明】：无状态只读查询。
    func nowDate() -> Date

    /// 【业务意图】：获取高精度单调递增秒数（用于双垫敲击亚毫秒级相位差测量，不受系统修改时区或 NTP 跳变影响）。
    /// 【边界条件】：连续两次调用返回值单调不减。
    /// 【副作用说明】：无状态只读查询。
    func monotonicSeconds() -> Double
}

/// 【职责说明】：生产环境默认使用的 Apple 原生系统墙钟与 ProcessInfo 单调运行时间实现。
/// 【设计模式】：具体基础设施适配器（Production Clock Adapter）。
/// 【设计原则】：遵循里氏替换原则（LSP），无锁 Sendable 值类型可在任意并发域安全读取。
public struct SystemHorologyClock: HorologyClockProtocol, Sendable {
    /// 【业务意图】：构造默认系统时钟适配器。
    /// 【边界条件】：无前置依赖。
    /// 【副作用说明】：无外部副作用。
    public init() {}

    /// 【业务意图】：返回系统当前 Date()。
    /// 【边界条件】：遵循设备当前 UTC 时间基准。
    /// 【副作用说明】：无状态只读查询。
    public func nowDate() -> Date {
        Date()
    }

    /// 【业务意图】：返回系统启动以来的高精度单调秒数。
    /// 【边界条件】：返回值恒大于 0。
    /// 【副作用说明】：读取内核 mach 连续时间基。
    public func monotonicSeconds() -> Double {
        ProcessInfo.processInfo.systemUptime
    }
}
