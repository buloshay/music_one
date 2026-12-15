import Foundation
import Metal
import MetalKit
import simd
import SwiftUI

/// 【职责说明】：标识科学天文台 120Hz GPU 物理场着色器支持的五大可视化模式（克拉尼板节线、弯曲波色散、宝玑游丝应变、开普勒星象玫瑰、二阶球谐辐射瓣）。
/// 【设计模式】：着色器物理渲染核枚举策略（Observatory GPU Field Mode Strategy）。
/// 【设计原则】：遵循开闭原则（OCP），与 `ObservatoryAcousticShaders.metal` 中的 `shaderModeIndex` 0..4 严格一一对应。
public enum ObservatoryGpuFieldMode: Int, CaseIterable, Identifiable, Sendable {
    /// 模式 0：二维正交各向异性克拉尼薄板驻波节线与黄金石英砂汇聚场
    case chladniOrthotropicPlate = 0
    /// 模式 1：二维 Kirchhoff 弯曲色散波包场（高频短波先驱波前）
    case kirchhoffDispersiveWavefield = 1
    /// 模式 2：宝玑—Phillips 终端曲线游丝呼吸应变热力场
    case phillipsHairspringStrain = 2
    /// 模式 3：开普勒本轮—均轮星象周转玫瑰与安提基特拉偏心轨迹
    case keplerianEpicycleRose = 3
    /// 模式 4：二阶 ACN/SN3D Ambisonic 球谐声场极坐标正负相位辐射瓣
    case ambisonicSphericalLobes = 4

    /// 唯一稳定标识符
    public var id: Int { rawValue }

    /// 纯英文界面标题（严格零中文泄漏）
    public var englishTitle: String {
        switch self {
        case .chladniOrthotropicPlate:
            return "Chladni Plate"
        case .kirchhoffDispersiveWavefield:
            return "Kirchhoff Wavefield"
        case .phillipsHairspringStrain:
            return "Phillips Hairspring"
        case .keplerianEpicycleRose:
            return "Keplerian Rose"
        case .ambisonicSphericalLobes:
            return "Ambisonic 2nd-Order"
        }
    }

    /// 纯英文物理场副标题说明
    public var englishSubtitle: String {
        switch self {
        case .chladniOrthotropicPlate:
            return "Orthotropic Ritz Nodal Sand"
        case .kirchhoffDispersiveWavefield:
            return "Dispersive Flexural Precursor"
        case .phillipsHairspringStrain:
            return "Concentric Overcoil Strain"
        case .keplerianEpicycleRose:
            return "Synodic Epicycle Harmonics"
        case .ambisonicSphericalLobes:
            return "ACN/SN3D Max-rE Polar Lobes"
        }
    }
}

/// 【职责说明】：封装向 `ObservatoryAcousticShaders.metal` 传递的全部实时物理场渲染参数，确保 Swift 6 严格并发安全。
/// 【设计模式】：不可变值对象（Immutable GPU Field Configuration DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），将 SwiftUI 交互参数解耦为连续浮点向量供 Metal 渲染核与软件画布共享。
public struct ObservatoryGpuFieldConfiguration: Equatable, Sendable {
    /// 当前激活的 GPU 物理场模式
    public var mode: ObservatoryGpuFieldMode
    /// 主物理参数向量 (modeM/turns/pRatio/azimuth, modeN/phillipsK/qRatio/orderBlend, anisotropy/swing/rInner, couplingMix)
    public var primaryParams: SIMD4<Float>
    /// 辅物理参数向量 (strikeNormX, strikeNormY, secondaryParamA, secondaryParamB)
    public var secondaryParams: SIMD4<Float>
    /// 荧光辉光权重（0..1.5）
    public var phosphorGlowWeight: Float
    /// 是否暂停物理场时间演化
    public var isPaused: Bool

    /// 构造 GPU 物理场渲染配置
    public init(
        mode: ObservatoryGpuFieldMode = .chladniOrthotropicPlate,
        primaryParams: SIMD4<Float> = SIMD4<Float>(3.0, 2.0, 1.45, 0.75),
        secondaryParams: SIMD4<Float> = SIMD4<Float>(0.36, 0.42, 0.5, 0.5),
        phosphorGlowWeight: Float = 0.85,
        isPaused: Bool = false
    ) {
        self.mode = mode
        self.primaryParams = primaryParams
        self.secondaryParams = secondaryParams
        self.phosphorGlowWeight = phosphorGlowWeight
        self.isPaused = isPaused
    }
}

/// 【职责说明】：封装 C++17 韦伯斯特 24 段号筒阻抗、唇簧/单簧激波、16 弦共鸣琴马与 12 阶非线性钹片级联的 Swift 强类型快照。
/// 【设计模式】：C ABI 桥接快照值对象（Webster & Sympathetic Coupling Snapshot DTO）。
/// 【设计原则】：遵循单一职责原则（SRP）与零共享可变状态准则，将底层 C 结构体安全转换为不可变 Swift 值类型。
public struct WebsterAndSympatheticSnapshot: Equatable, Sendable {
    /// Benade 号口辐射截止频率（Hz）
    public let benadeBellCutoffHz: Double
    /// 第一输入声阻抗共振峰频率（Hz）
    public let firstImpedancePeakHz: Double
    /// 第二与第一共振峰频率比（铜管趋近 2.0，纯圆柱单簧管趋近 3.0）
    public let secondToFirstPeakRatio: Double
    /// 前 6 阶共振峰相对理想自然泛音列的均方根偏差（cents）
    public let harmonicAlignmentRmsCents: Double
    /// 60 Hz .. 3900 Hz 的 128 点输入声阻抗曲线（dB）
    public let impedanceCurveDb: [Double]
    /// 唇簧或单簧片自激起振阈值口腔风压（Pa）
    public let reedThresholdPressurePa: Double
    /// 当前吹奏压力是否处于稳态自激振荡区
    public let reedIsSelfSustaining: Bool
    /// 簧片/嘴唇拍击闭合占空比（0..1）
    public let reedClosureDutyCycle: Double
    /// Hirschberg 铜管激波陡化金属咆哮指数
    public let brassinessSteepeningIndex: Double
    /// 出口辐射高频泛音明亮度（dB）
    public let highHarmonicBrillianceDb: Double
    /// Weinreich 主拨奏弦快速初始衰减斜率（dB/s）
    public let promptDecaySlopeDbPerSec: Double
    /// Weinreich 反相长余音衰减斜率（dB/s）
    public let aftersoundDecaySlopeDbPerSec: Double
    /// 15 根未拨奏共鸣弦吸收再辐射能量占比（0..1）
    public let sympatheticEnergyTransferRatio: Double
    /// Jawari 抛物线掠射琴马激发的频谱质心抬升量（Hz）
    public let jawariCentroidBoostHz: Double
    /// 16 根弦各自的感应均方根振幅分布
    public let perStringSympatheticRms: [Double]
    /// 非线性钹片击打初始低频频谱质心（Hz）
    public let cymbalInitialCentroidHz: Double
    /// 非线性钹片级联成熟期高频闪烁峰值质心（Hz）
    public let cymbalBloomPeakCentroidHz: Double
    /// 钹片波湍流闪烁级联爬升延迟时间（ms）
    public let cymbalCascadeRiseTimeMs: Double
    /// 12 阶辛 Störmer-Verlet 积分总机械能相对漂移百分比
    public let cymbalSymplecticDriftPercent: Double

    /// 实时调用 C++17 `PolyEvaluateWebsterAndSympatheticC` 联合求解管腔阻抗、唇簧激波、16 弦共鸣桥与 12 阶钹片级联
    public static func evaluate(
        boreProfileIndex: UInt8,
        isOutwardLipReed: Bool,
        blowingPressurePa: Double,
        bridgeCompliance: Double,
        jawariCurvature: Double,
        cymbalNonlinearity: Double
    ) -> WebsterAndSympatheticSnapshot {
        var raw = PolyWebsterAndSympatheticSummaryC()
        PolyEvaluateWebsterAndSympatheticC(
            boreProfileIndex,
            isOutwardLipReed,
            blowingPressurePa,
            bridgeCompliance,
            jawariCurvature,
            cymbalNonlinearity,
            &raw
        )

        let impCurve: [Double] = withUnsafePointer(to: raw.impedanceCurveDb) { ptr in
            ptr.withMemoryRebound(to: Double.self, capacity: 128) { buf in
                Array(UnsafeBufferPointer(start: buf, count: 128))
            }
        }
        let stringRms: [Double] = withUnsafePointer(to: raw.perStringSympatheticRms) { ptr in
            ptr.withMemoryRebound(to: Double.self, capacity: 16) { buf in
                Array(UnsafeBufferPointer(start: buf, count: 16))
            }
        }

        return WebsterAndSympatheticSnapshot(
            benadeBellCutoffHz: raw.benadeBellCutoffHz,
            firstImpedancePeakHz: raw.firstImpedancePeakHz,
            secondToFirstPeakRatio: raw.secondToFirstPeakRatio,
            harmonicAlignmentRmsCents: raw.harmonicAlignmentRmsCents,
            impedanceCurveDb: impCurve,
            reedThresholdPressurePa: raw.reedThresholdPressurePa,
            reedIsSelfSustaining: raw.reedIsSelfSustaining,
            reedClosureDutyCycle: raw.reedClosureDutyCycle,
            brassinessSteepeningIndex: raw.brassinessSteepeningIndex,
            highHarmonicBrillianceDb: raw.highHarmonicBrillianceDb,
            promptDecaySlopeDbPerSec: raw.promptDecaySlopeDbPerSec,
            aftersoundDecaySlopeDbPerSec: raw.aftersoundDecaySlopeDbPerSec,
            sympatheticEnergyTransferRatio: raw.sympatheticEnergyTransferRatio,
            jawariCentroidBoostHz: raw.jawariCentroidBoostHz,
            perStringSympatheticRms: stringRms,
            cymbalInitialCentroidHz: raw.cymbalInitialCentroidHz,
            cymbalBloomPeakCentroidHz: raw.cymbalBloomPeakCentroidHz,
            cymbalCascadeRiseTimeMs: raw.cymbalCascadeRiseTimeMs,
            cymbalSymplecticDriftPercent: raw.cymbalSymplecticDriftPercent
        )
    }
}

/// 【职责说明】：与 `ObservatoryAcousticShaders.metal` 中 `ObservatoryShaderUniforms` 内存布局字节级对齐的 Swift Uniform 结构体。
/// 【设计模式】：16 字节对齐跨语言内存镜像对象（Aligned Metal Uniform Mirror）。
/// 【设计原则】：遵循单一职责原则（SRP），全部采用 `SIMD4<Float>` 字段避免 Swift/Metal 对齐差异。
private struct ObservatoryMetalUniformMirror {
    var viewportTimeAndMode: SIMD4<Float>
    var primaryPhysicsParams: SIMD4<Float>
    var secondaryPhysicsParams: SIMD4<Float>
    var chassisBackgroundColor: SIMD4<Float>
    var panelSurfaceColor: SIMD4<Float>
    var hairlineGridColor: SIMD4<Float>
    var primaryBrassColor: SIMD4<Float>
    var celadonPhosphorColor: SIMD4<Float>
    var copperHarmonicColor: SIMD4<Float>
    var cobaltGearColor: SIMD4<Float>
}

/// 【职责说明】：承载三缓冲 Metal 渲染管线的 `MTKViewDelegate` 协调器，安全驱动 `ObservatoryAcousticShaders.metal`。
/// 【设计模式】：代理协调器模式（MainActor MTKViewDelegate Coordinator）。
/// 【设计原则】：遵循单一职责原则（SRP）与 Swift 6 严格并发隔离准则，所有渲染状态与缓冲区索引均在主隔离域维护。
@MainActor
private final class ObservatoryMetalCoordinator: NSObject, MTKViewDelegate {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipelineState: MTLRenderPipelineState
    private let uniformBuffers: [MTLBuffer]
    private var frameSlotIndex: Int = 0
    private var accumulatedTime: Float = 0.0
    private var lastFrameTimestamp: CFTimeInterval = CACurrentMediaTime()

    var configuration: ObservatoryGpuFieldConfiguration
    var palette: PolyThemePalette

    init?(
        device: MTLDevice,
        pixelFormat: MTLPixelFormat,
        configuration: ObservatoryGpuFieldConfiguration,
        palette: PolyThemePalette
    ) {
        guard let queue = device.makeCommandQueue(),
              let library = device.makeDefaultLibrary(),
              let vertexFn = library.makeFunction(name: "vertex_observatory_fullscreen"),
              let fragmentFn = library.makeFunction(name: "fragment_observatory_physics") else {
            return nil
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertexFn
        descriptor.fragmentFunction = fragmentFn
        descriptor.colorAttachments[0].pixelFormat = pixelFormat

        let builtPipeline: MTLRenderPipelineState
        do {
            builtPipeline = try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            return nil
        }

        let stride = MemoryLayout<ObservatoryMetalUniformMirror>.stride
        var ring: [MTLBuffer] = []
        ring.reserveCapacity(3)
        for _ in 0..<3 {
            guard let buf = device.makeBuffer(length: stride, options: [.storageModeShared]) else {
                return nil
            }
            ring.append(buf)
        }

        self.device = device
        self.commandQueue = queue
        self.pipelineState = builtPipeline
        self.uniformBuffers = ring
        self.configuration = configuration
        self.palette = palette
        super.init()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        _ = size
    }

    func draw(in view: MTKView) {
        let now = CACurrentMediaTime()
        let dt = Float(max(0.0, min(0.05, now - lastFrameTimestamp)))
        lastFrameTimestamp = now
        if !configuration.isPaused {
            accumulatedTime += dt
        }

        guard let renderPassDescriptor = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        let width = max(1.0, Float(view.drawableSize.width))
        let height = max(1.0, Float(view.drawableSize.height))
        let aspect = width / height

        var uniforms = ObservatoryMetalUniformMirror(
            viewportTimeAndMode: SIMD4<Float>(
                aspect,
                accumulatedTime,
                Float(configuration.mode.rawValue),
                configuration.phosphorGlowWeight
            ),
            primaryPhysicsParams: configuration.primaryParams,
            secondaryPhysicsParams: configuration.secondaryParams,
            chassisBackgroundColor: Self.simdColor(palette.chassisVoid),
            panelSurfaceColor: Self.simdColor(palette.panelSurface),
            hairlineGridColor: Self.simdColor(palette.subtleGridLine),
            primaryBrassColor: Self.simdColor(palette.accentTourbillonBrass),
            celadonPhosphorColor: Self.simdColor(palette.accentCeladonPhosphor),
            copperHarmonicColor: Self.simdColor(palette.accentCopperHarmonic),
            cobaltGearColor: Self.simdColor(palette.accentCobaltGear)
        )

        let slot = frameSlotIndex % uniformBuffers.count
        frameSlotIndex = (frameSlotIndex + 1) % uniformBuffers.count
        let activeBuffer = uniformBuffers[slot]
        memcpy(activeBuffer.contents(), &uniforms, MemoryLayout<ObservatoryMetalUniformMirror>.stride)

        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentBuffer(activeBuffer, offset: 0, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    private static func simdColor(_ rgba: PolyRGBAColor) -> SIMD4<Float> {
        SIMD4<Float>(Float(rgba.red), Float(rgba.green), Float(rgba.blue), Float(rgba.alpha))
    }
}

/// 【职责说明】：将三缓冲 `MTKView` 包装为 SwiftUI 声明式组件，并在无可用 Metal 管线时优雅退回至高对比度软件 `Canvas` 场图。
/// 【设计模式】：硬件加速宿主适配器模式（UIViewRepresentable Metal Host with Graceful Fallback）。
/// 【设计原则】：遵循里氏替换原则（LSP）与依赖倒置原则（DIP），在真机与无 GPU 模拟器环境均保证零崩溃可视化输出。
private struct ObservatoryMetalCanvasRepresentable: UIViewRepresentable {
    let configuration: ObservatoryGpuFieldConfiguration
    let palette: PolyThemePalette

    func makeCoordinator() -> CoordinatorBox {
        CoordinatorBox()
    }

    func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView()
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = configuration.isPaused
        mtkView.preferredFramesPerSecond = 60
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.framebufferOnly = true
        mtkView.backgroundColor = .clear

        if let device = MTLCreateSystemDefaultDevice(),
           let coord = ObservatoryMetalCoordinator(
               device: device,
               pixelFormat: .bgra8Unorm,
               configuration: configuration,
               palette: palette
           ) {
            mtkView.device = device
            mtkView.delegate = coord
            context.coordinator.metalDelegate = coord
        }
        return mtkView
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        uiView.isPaused = configuration.isPaused
        context.coordinator.metalDelegate?.configuration = configuration
        context.coordinator.metalDelegate?.palette = palette
    }

    /// 【职责说明】：持有可选 `ObservatoryMetalCoordinator` 引用以隔离 `MTKViewDelegate` 生命周期。
    /// 【设计模式】：弱耦合容器模式（Coordinator Reference Box）。
    /// 【设计原则】：遵循单一职责原则（SRP），避免在管线初始化失败时触发强制解包崩溃。
    @MainActor
    final class CoordinatorBox {
        var metalDelegate: ObservatoryMetalCoordinator?
    }
}

/// 【职责说明】：科学天文台公共 GPU 物理场宿主视图，自动在真机启用 Metal 着色器渲染，在不支持 Metal 默认库的环境渲染确定性软件物理场叠加层。
/// 【设计模式】：复合视图策略模式（Adaptive GPU/Software Observatory Field Host）。
/// 【设计原则】：遵循单一职责原则（SRP）与 WCAG AA 对比度约束，所有界面标注保持纯英文并支持点击/拖拽探测点交互。
public struct MetalObservatoryShaderHostView: View {
    private let configuration: ObservatoryGpuFieldConfiguration
    private let palette: PolyThemePalette
    private let onProbeMoved: ((CGPoint) -> Void)?

    /// 初始化科学天文台 GPU 物理场宿主视图
    public init(
        configuration: ObservatoryGpuFieldConfiguration,
        palette: PolyThemePalette,
        onProbeMoved: ((CGPoint) -> Void)? = nil
    ) {
        self.configuration = configuration
        self.palette = palette
        self.onProbeMoved = onProbeMoved
    }

    private var supportsMetalObservatoryPipeline: Bool {
        guard let device = MTLCreateSystemDefaultDevice(),
              let library = device.makeDefaultLibrary(),
              library.makeFunction(name: "vertex_observatory_fullscreen") != nil,
              library.makeFunction(name: "fragment_observatory_physics") != nil else {
            return false
        }
        return true
    }

    /// 渲染物理场视口、探针拖拽热区与左上角工程铭牌
    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                if supportsMetalObservatoryPipeline {
                    ObservatoryMetalCanvasRepresentable(
                        configuration: configuration,
                        palette: palette
                    )
                } else {
                    softwareFallbackFieldCanvas
                }

                // 顶部工程铭牌标签（纯英文）
                HStack(spacing: 8) {
                    Circle()
                        .fill(palette.accentCeladonPhosphor.swiftUIColor)
                        .frame(width: 7, height: 7)
                    Text(configuration.mode.englishTitle.uppercased())
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    Text(supportsMetalObservatoryPipeline ? "METAL" : "CANVAS")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(palette.translucentDockOverlay.swiftUIColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .padding(10)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard let callback = onProbeMoved,
                              proxy.size.width > 1,
                              proxy.size.height > 1 else {
                            return
                        }
                        let nx = max(0.05, min(0.95, value.location.x / proxy.size.width))
                        let ny = max(0.05, min(0.95, value.location.y / proxy.size.height))
                        callback(CGPoint(x: nx, y: ny))
                    }
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1)
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(configuration.mode.englishTitle) Physics Field")
            .accessibilityValue(configuration.mode.englishSubtitle)
        }
    }

    private var softwareFallbackFieldCanvas: some View {
        Canvas { context, size in
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .color(palette.panelSurface.swiftUIColor)
            )
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
            let radius = min(size.width, size.height) * 0.42

            // 同心测微刻度环
            for ring in 1...4 {
                let rr = radius * CGFloat(ring) / 4.0
                let rect = CGRect(x: center.x - rr, y: center.y - rr, width: rr * 2, height: rr * 2)
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(palette.subtleGridLine.swiftUIColor.opacity(0.65)),
                    lineWidth: 1
                )
            }

            // 依据当前模式绘制确定性解析轮廓线
            var contour = Path()
            let sampleCount = 128
            let pX = Double(configuration.primaryParams.x)
            let pY = Double(configuration.primaryParams.y)
            for i in 0...sampleCount {
                let t = Double(i) / Double(sampleCount) * 2.0 * Double.pi
                let rMod: Double
                switch configuration.mode {
                case .chladniOrthotropicPlate:
                    rMod = 0.72 + 0.24 * cos(max(1.0, pX) * t) * cos(max(1.0, pY) * t)
                case .kirchhoffDispersiveWavefield:
                    rMod = 0.65 + 0.28 * sin(6.0 * t + pX)
                case .phillipsHairspringStrain:
                    rMod = 0.16 + 0.80 * (Double(i) / Double(sampleCount))
                case .keplerianEpicycleRose:
                    let ratio = max(1.0, pY) / max(1.0, pX)
                    rMod = 0.54 + 0.36 * cos(ratio * t)
                case .ambisonicSphericalLobes:
                    let beam = 0.28 + 0.46 * cos(t - pX) + 0.26 * cos(2.0 * (t - pX))
                    rMod = max(0.08, abs(beam) * 0.92)
                }
                let pt = CGPoint(
                    x: center.x + CGFloat(cos(t) * rMod) * radius,
                    y: center.y + CGFloat(sin(t) * rMod) * radius
                )
                if i == 0 {
                    contour.move(to: pt)
                } else {
                    contour.addLine(to: pt)
                }
            }
            context.stroke(
                contour,
                with: .color(palette.accentTourbillonBrass.swiftUIColor),
                lineWidth: 2
            )

            // 敲击/探测十字点
            let probePt = CGPoint(
                x: CGFloat(configuration.secondaryParams.x) * size.width,
                y: CGFloat(configuration.secondaryParams.y) * size.height
            )
            let dotRect = CGRect(x: probePt.x - 5, y: probePt.y - 5, width: 10, height: 10)
            context.fill(Path(ellipseIn: dotRect), with: .color(palette.accentCeladonPhosphor.swiftUIColor))
        }
    }
}
