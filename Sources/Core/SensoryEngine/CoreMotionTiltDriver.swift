import CoreGraphics
import CoreMotion
import Foundation
import Observation

/// 【职责说明】：标识主舞台加速度驱动场的当前激活模式（手持真实重力倾角 vs 桌面静置磁涡旋势阱）。
/// 【设计模式】：物理场运行态枚举（Force-Field Coupling Mode Tag）。
/// 【设计原则】：遵循单一职责原则（SRP），向舞台遥测胶囊与着色器提供清晰的重力/涡旋来源标识。
public enum MotionFieldOperatingMode: String, Codable, CaseIterable, Sendable {
    /// 手持倾斜设备：以真实二维重力分量为主导驱动弹珠滚落
    case handHeldGravity = "HAND TILT"
    /// 正在平滑过渡中（0.0 < flatDeskBlend < 1.0）
    case crossfadingToVortex = "BLENDING"
    /// 设备平放桌面（az < -0.92g 持续 >= 0.8s）：自动平滑切入向心磁涡旋势阱保持稳态循环律动
    case flatDeskMagneticVortex = "VORTEX LOCK"
}

/// 【职责说明】：封装一次加速度采样处理后的二维有效倾角、平放持续时长与磁涡旋混合权重快照。
/// 【设计模式】：不可变传感器遥测值对象（Motion Tilt Telemetry DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），零硬件耦合，支持离线单测逐帧断言无突变平滑过渡曲线。
public struct MotionTiltTelemetrySnapshot: Sendable, Equatable, Codable {
    /// 当前物理场模式标识
    public let operatingMode: MotionFieldOperatingMode
    /// 经低通滤波与平放衰减后的水平有效重力倾角 `[-1.0, +1.0]`
    public let effectiveGravityX: Double
    /// 经低通滤波与平放稳态偏置后的纵向有效重力倾角 `[-1.0, +1.0]`
    public let effectiveGravityY: Double
    /// 实时注入引擎的磁涡旋向心势阱混合比 `[0.0, 1.0]`
    public let effectiveMagneticWellBlend: Double
    /// 满足桌面平放判据（`az < -0.92g` 且平面倾角微弱）的连续累积秒数
    public let flatDeskDwellSeconds: Double
    /// 平放桌面到磁涡旋势阱的连续无跳变插值因子 `[0.0, 1.0]`
    public let flatDeskTransitionFactor: Double
}

/// 【职责说明】：采集 `CoreMotion` 设备重力加速度并在手持真实二维重力场与桌面静置（`az < -0.92g` 持续 `0.8s`）向心磁涡旋势阱之间执行一阶临界阻尼平滑切换的传感器驱动器。
/// 【设计模式】：传感器适配器与无跳变状态混合器（CoreMotion Sensor Driver & Smooth Field Blender）。
/// 【设计原则】：遵循单一职责原则（SRP）与依赖倒置原则（DIP），将硬件 `CMMotionManager` 采样与确定性纯数学积分接缝分离，严防桌面静置抖动或阶跃跳变。
@MainActor
@Observable
public final class CoreMotionTiltDriver {
    /// 判定设备平放桌面的 Z 轴重力加速度阈值（单位 g，屏幕朝上平放时约为 `-1.0g`）
    public static let flatDeskAzThresholdG: Double = -0.92
    /// 判定进入桌面磁涡旋模式的最小连续静置驻留秒数（严格对齐 Ticket 04 `0.8s` 门禁）
    public static let flatDeskActivationDwellSeconds: Double = 0.80

    /// 用户是否启用了物理倾角耦合开关（关闭时保持预设静态重力与涡旋参数）
    public var isMotionCouplingEnabled: Bool = true
    /// 当前最新加速度耦合遥测快照
    public private(set) var telemetry: MotionTiltTelemetrySnapshot

    private let audioBridge: any PolyAudioBridgeProtocol
    private let motionManager: CMMotionManager?
    private let allowHardwareMotion: Bool

    private var filteredAccelX: Double = 0.04
    private var filteredAccelY: Double = 0.34
    private var flatDwellAccumulator: Double = 0.0
    private var transitionBlend: Double = 0.75
    private var deskVortexTargetWell: Double = 0.82
    private var deskEquilibriumTiltY: Double = 0.30
    private var handHeldBaseWell: Double = 0.20

    /// 【业务意图】：初始化重力倾角与磁涡旋平滑切换驱动器。
    /// 【边界条件】：在模拟器或 UI 自动化测试（`allowHardwareSensors == false`）下不启动硬件轮询，保持 100% 确定性初始读数。
    /// 【副作用说明】：按需配置 `CMMotionManager` 60Hz 设备运动更新周期。
    public init(
        audioBridge: any PolyAudioBridgeProtocol,
        allowHardwareSensors: Bool = true
    ) {
        self.audioBridge = audioBridge
        self.allowHardwareMotion = allowHardwareSensors
        self.motionManager = allowHardwareSensors ? CMMotionManager() : nil
        self.telemetry = MotionTiltTelemetrySnapshot(
            operatingMode: .flatDeskMagneticVortex,
            effectiveGravityX: 0.04,
            effectiveGravityY: 0.30,
            effectiveMagneticWellBlend: 0.78,
            flatDeskDwellSeconds: 0.80,
            flatDeskTransitionFactor: 1.0
        )
    }

    /// 【业务意图】：开启 60Hz `CMMotionManager` 设备重力矢量监听（若硬件不可用则安全退回桌面涡旋稳态）。
    /// 【边界条件】：幂等安全，零权限弹窗（重力加速度无需隐私授权）。
    /// 【副作用说明】：启动 `deviceMotion` 队列回调并在主线程喂入 `ingestAccelerationSample`。
    public func startHardwareMonitoringIfAvailable() {
        guard allowHardwareMotion, let manager = motionManager, manager.isDeviceMotionAvailable else {
            return
        }
        if manager.isDeviceMotionActive {
            return
        }
        let interval = 1.0 / 60.0
        manager.deviceMotionUpdateInterval = interval
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let gravity = motion?.gravity else { return }
            self.ingestAccelerationSample(
                ax: gravity.x,
                ay: gravity.y,
                az: gravity.z,
                deltaSeconds: interval
            )
        }
    }

    /// 【业务意图】：停止硬件 `CMMotionManager` 采样以节省后台电量。
    /// 【边界条件】：未启动时安全空操作。
    /// 【副作用说明】：停止设备运动传感器队列。
    public func stopHardwareMonitoring() {
        motionManager?.stopDeviceMotionUpdates()
    }

    /// 【业务意图】：注入一帧三轴重力加速度样本 `(ax, ay, az)`（单位 g）与时间步长 `deltaSeconds`，更新平放驻留计时器、平滑混合因子并无锁同步至音频桥。
    /// 【边界条件】：`deltaSeconds` 自动钳位在 `[1e-4, 0.25]` 秒，输入分量自动剔除 `NaN/Inf` 并限制在 `[-1.5, +1.5] g`。
    /// 【副作用说明】：更新 `telemetry`，并在 `isMotionCouplingEnabled == true` 时向 `audioBridge` 推送 `gravityTiltX/Y` 与 `magneticWellBlend`。
    @discardableResult
    public func ingestAccelerationSample(
        ax: Double,
        ay: Double,
        az: Double,
        deltaSeconds: Double
    ) -> MotionTiltTelemetrySnapshot {
        let dt = deltaSeconds.isFinite ? min(max(deltaSeconds, 1.0e-4), 0.25) : (1.0 / 60.0)
        let cleanAx = ax.isFinite ? min(max(ax, -1.5), 1.5) : 0.0
        let cleanAy = ay.isFinite ? min(max(ay, -1.5), 1.5) : 0.0
        let cleanAz = az.isFinite ? min(max(az, -1.5), 1.5) : -1.0

        // 1. 一阶指数低通滤波（时间常数 tau = 0.085s）滤除手部生理微颤，杜绝加速度毛刺
        let lowPassAlpha = 1.0 - Foundation.exp(-dt / 0.085)
        let targetHandX = min(max(cleanAx * 1.15, -1.0), 1.0)
        // iOS 设备竖握向上时 gravity.y 为负（约 -0.7g），映射为舞台向下正重力 +Y 以符合直觉坠落方向
        let targetHandY = min(max(-cleanAy * 1.15, -1.0), 1.0)

        filteredAccelX += (targetHandX - filteredAccelX) * lowPassAlpha
        filteredAccelY += (targetHandY - filteredAccelY) * lowPassAlpha

        // 2. 桌面平放驻留检测：当 az < -0.92g 且平面残余倾角模长 < 0.36g 时累积驻留秒数，否则以 3.5x 速率平滑退回手持态
        let planarTiltNorm = hypot(cleanAx, cleanAy)
        let isFlatSample = (cleanAz < Self.flatDeskAzThresholdG) && (planarTiltNorm < 0.36)

        if isFlatSample {
            flatDwellAccumulator = min(2.40, flatDwellAccumulator + dt)
        } else {
            flatDwellAccumulator = max(0.0, flatDwellAccumulator - dt * 3.5)
        }

        // 3. 当连续平放满 0.80s 后目标切向 1.0（桌面磁涡旋态），否则目标切向 0.0（手持重力态）；
        // 使用 tau = 0.18s 的连续指数追随确保切入瞬间零一阶阶跃突变！
        let targetTransition = (flatDwellAccumulator >= Self.flatDeskActivationDwellSeconds) ? 1.0 : 0.0
        let blendAlpha = 1.0 - Foundation.exp(-dt / 0.18)
        transitionBlend = min(max(transitionBlend + (targetTransition - transitionBlend) * blendAlpha, 0.0), 1.0)

        // Hermite smoothstep 进一步柔化起止斜率
        let smoothFactor = transitionBlend * transitionBlend * (3.0 - 2.0 * transitionBlend)

        let outGx = filteredAccelX * (1.0 - smoothFactor) + 0.03 * smoothFactor
        let outGy = filteredAccelY * (1.0 - smoothFactor) + deskEquilibriumTiltY * smoothFactor
        let outWell = handHeldBaseWell * (1.0 - smoothFactor) + deskVortexTargetWell * smoothFactor

        let mode: MotionFieldOperatingMode
        if smoothFactor >= 0.86 {
            mode = .flatDeskMagneticVortex
        } else if smoothFactor <= 0.14 {
            mode = .handHeldGravity
        } else {
            mode = .crossfadingToVortex
        }

        let nextSnap = MotionTiltTelemetrySnapshot(
            operatingMode: mode,
            effectiveGravityX: min(max(outGx, -1.0), 1.0),
            effectiveGravityY: min(max(outGy, -1.0), 1.0),
            effectiveMagneticWellBlend: min(max(outWell, 0.0), 1.0),
            flatDeskDwellSeconds: flatDwellAccumulator,
            flatDeskTransitionFactor: smoothFactor
        )
        self.telemetry = nextSnap

        if isMotionCouplingEnabled {
            pushFieldParametersNonThrowing(nextSnap)
        }
        return nextSnap
    }

    /// 【业务意图】：在载入新出厂机芯时同步该机芯偏好的桌面稳态磁涡旋强度与平衡偏置。
    /// 【边界条件】：自动钳位至 `[0.55, 0.95]`，确保平放桌面时弹珠维持健康闭合轨道。
    /// 【副作用说明】：更新内部桌面稳态目标值。
    public func calibrateDeskVortexAnchor(presetWellBlend: Double, presetTiltY: Double) {
        deskVortexTargetWell = min(max(presetWellBlend, 0.55), 0.95)
        deskEquilibriumTiltY = min(max(presetTiltY, 0.15), 0.48)
    }

    private func pushFieldParametersNonThrowing(_ snap: MotionTiltTelemetrySnapshot) {
        do {
            try audioBridge.pushParameter(.gravityTiltX, value: snap.effectiveGravityX)
            try audioBridge.pushParameter(.gravityTiltY, value: snap.effectiveGravityY)
            try audioBridge.pushParameter(.magneticWellBlend, value: snap.effectiveMagneticWellBlend)
        } catch {
            // 实时帧瞬态满环时跳过单次传感器微调，下一帧自动追平
        }
    }
}
