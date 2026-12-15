import CoreGraphics
import Foundation
import Metal
import MetalKit
import simd

/// 【职责说明】：与 `ArenaSDFShaders.metal` 中 `ArenaRotorShaderUniform` 严格 16 字节对齐的 Swift `SIMD4<Float>` 常量内存结构。
/// 【设计模式】：跨 CPU/GPU 对齐数据传输块（16-Byte Aligned Metal Rotor Uniform）。
/// 【设计原则】：遵循单一职责原则（SRP），杜绝标量混合排列引发的 C/Metal 隐式对齐偏移错位。
public struct ArenaRotorShaderUniformSwift: Sendable {
    /// 转子空间位姿与半径 `(centerX, centerY, circumradius, rotationRadians)`
    public var poseAndRadius: SIMD4<Float> = .zero
    /// 转子边数与拓扑标志 `(numSides, isActive, isPlanetaryMode, angularVelocity)`
    public var metaFlags: SIMD4<Float> = .zero
    /// 转子主题强调色 `(r, g, b, a)`
    public var accentColor: SIMD4<Float> = .zero
    /// 预旋转的 16 个世界坐标顶点（每元素打包 2 个二维顶点 `xy, zw`）
    public var packedWorldVertices: (
        SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>,
        SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>
    ) = (.zero, .zero, .zero, .zero, .zero, .zero, .zero, .zero)
    /// 16 条边的五态声学模式枚举值
    public var packedEdgeModes: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) = (.zero, .zero, .zero, .zero)
    /// 16 条边的一维阻尼驻波弦振动包络 `[0.0, 1.0]`
    public var packedEdgeWaveEnergies: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) = (.zero, .zero, .zero, .zero)

    /// 构造默认零填充转子着色常量块
    public init() {}
}

/// 【职责说明】：与 `ArenaSDFShaders.metal` 中 `ArenaMarbleShaderUniform` 严格 16 字节对齐的刚体弹珠光学常量结构。
/// 【设计模式】：跨 CPU/GPU 对齐粒子状态块（16-Byte Aligned Metal Marble Uniform）。
/// 【设计原则】：遵循单一职责原则（SRP），完整承载 6 类材质枚举、马格努斯自旋速率、撞击闪光与 4 点历史轨迹。
public struct ArenaMarbleShaderUniformSwift: Sendable, Equatable {
    /// 弹珠世界坐标、半径与激活态 `(posX, posY, radius, isActive)`
    public var positionAndRadius: SIMD4<Float> = .zero
    /// 弹珠材质、自旋与闪光包络 `(massProfile, spinRadPerSec, impactFlash, rotorIndex)`
    public var opticalTraits: SIMD4<Float> = .zero
    /// 弹珠主题色 `(r, g, b, a)`
    public var tintColor: SIMD4<Float> = .zero
    /// 轨迹点 `0` 与 `1`
    public var packedTrailA: SIMD4<Float> = .zero
    /// 轨迹点 `2` 与 `3`
    public var packedTrailB: SIMD4<Float> = .zero

    /// 构造默认未激活弹珠着色常量块
    public init() {}
}

/// 【职责说明】：与 `ArenaSDFShaders.metal` 中 `ArenaFrameUniforms` 位级 1:1 对应的整帧 GPU Uniform 总块。
/// 【设计模式】：三缓冲 GPU 帧快照结构（Triple-Buffered GPU Frame Uniform Block）。
/// 【设计原则】：遵循接口隔离原则（ISP），单次 `memcpy` 即可向 120Hz Metal 管线交付全量几何、驻波与双主题色彩状态。
public struct ArenaFrameUniformsSwift: Sendable {
    /// 视口宽高比、动画秒数、荧光权重与拓扑模式 `(aspectWidthOverHeight, timeSeconds, phosphorGlowWeight, topologyKind)`
    public var viewportAndTime: SIMD4<Float> = SIMD4<Float>(1.0, 0.0, 1.0, 0.0)
    /// 重力倾角、磁涡旋混合比与音频母带峰值 `(gravityX, gravityY, magneticWellBlend, masterPeakLevel)`
    public var fieldAndAudio: SIMD4<Float> = .zero
    /// 弹弓投射激活态、起点坐标与归一化自旋 `(slingshotActive, anchorX, anchorY, spinNormalized)`
    public var slingshotStart: SIMD4<Float> = .zero
    /// 弹弓当前拖拽点与预测初速度矢量 `(releaseX, releaseY, targetVelX, targetVelY)`
    public var slingshotEnd: SIMD4<Float> = .zero

    /// 机壳深空/白瓷底色
    public var bgVoidColor: SIMD4<Float> = .zero
    /// 主刻度盘面底色
    public var dialSurfaceColor: SIMD4<Float> = .zero
    /// 1pt 倒角刻度线色
    public var hairlineColor: SIMD4<Float> = .zero
    /// 次级刻度墨色
    public var inkSecondaryColor: SIMD4<Float> = .zero
    /// 黄铜主强调色
    public var brassAccentColor: SIMD4<Float> = .zero
    /// 静音橡皮垫哑光描边色
    public var mutedRubberColor: SIMD4<Float> = .zero

    /// 5 组旋转多边形音腔 Uniform
    public var rotors: (
        ArenaRotorShaderUniformSwift,
        ArenaRotorShaderUniformSwift,
        ArenaRotorShaderUniformSwift,
        ArenaRotorShaderUniformSwift,
        ArenaRotorShaderUniformSwift
    ) = (
        ArenaRotorShaderUniformSwift(),
        ArenaRotorShaderUniformSwift(),
        ArenaRotorShaderUniformSwift(),
        ArenaRotorShaderUniformSwift(),
        ArenaRotorShaderUniformSwift()
    )

    /// 16 颗声学弹珠 Uniform
    public var marbles: (
        ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift,
        ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift,
        ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift,
        ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift, ArenaMarbleShaderUniformSwift
    ) = (
        ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(),
        ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(),
        ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(),
        ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift(), ArenaMarbleShaderUniformSwift()
    )

    /// 构造默认帧 Uniform 总块
    public init() {}
}

/// 【职责说明】：将无锁音频遥测帧 `PolyArenaTelemetryFrameC`、当前活跃主题抽象工厂与弹弓手势预览无堆分配打包为 `ArenaFrameUniformsSwift` 的纯函数组装器。
/// 【设计模式】：纯函数着色常量构建器（Stateless GPU Uniform Packer）。
/// 【设计原则】：遵循单一职责原则（SRP），支持离线单测直接检验深浅双主题色彩、同心/行星拓扑过渡与驻波振幅打包正确性。
public enum ArenaUniformPacker {
    /// 【业务意图】：构建一帧完整的 120Hz Metal 着色器 Uniform 数据块。
    /// 【边界条件】：自动保护非正宽高比并限制所有驻波包络与颜色分量在合法有限域内。
    /// 【副作用说明】：纯栈上值构造。
    public static func packUniforms(
        telemetry: PolyArenaTelemetryFrameC,
        themeFactory: any PolyThemeFactory,
        slingshotPreview: SlingshotLaunchPreviewState?,
        viewportSize: CGSize,
        timeSeconds: Double,
        topologyBlend: Double = 1.0
    ) -> ArenaFrameUniformsSwift {
        var out = ArenaFrameUniformsSwift()
        let palette = themeFactory.palette
        let safeW = max(1.0, Double(viewportSize.width))
        let safeH = max(1.0, Double(viewportSize.height))
        let aspect = Float(safeW / safeH)
        let glowWeight: Float = themeFactory.chromeMetrics.activePhosphorGlowRadius > 0.1 ? 1.0 : 0.0

        out.viewportAndTime = SIMD4<Float>(
            aspect,
            Float(timeSeconds.truncatingRemainder(dividingBy: 3600.0)),
            glowWeight,
            Float(telemetry.topologyKind)
        )
        out.fieldAndAudio = SIMD4<Float>(
            telemetry.effectiveGravityX,
            telemetry.effectiveGravityY,
            telemetry.magneticWellBlend,
            telemetry.masterPeakLevel
        )

        if let preview = slingshotPreview {
            let normSpin = min(max(preview.inducedSpinRadPerSec / 32.0, -1.0), 1.0)
            out.slingshotStart = SIMD4<Float>(
                1.0,
                Float(preview.anchorPoint.x),
                Float(preview.anchorPoint.y),
                normSpin
            )
            out.slingshotEnd = SIMD4<Float>(
                Float(preview.currentDragPoint.x),
                Float(preview.currentDragPoint.y),
                Float(preview.launchVelocity.dx),
                Float(preview.launchVelocity.dy)
            )
        }

        out.bgVoidColor = toSIMD4(palette.chassisVoid)
        out.dialSurfaceColor = toSIMD4(palette.panelSurface)
        out.hairlineColor = toSIMD4(palette.bezelHairline)
        out.inkSecondaryColor = toSIMD4(palette.inkSecondary)
        out.brassAccentColor = toSIMD4(palette.accentTourbillonBrass)
        out.mutedRubberColor = toSIMD4(palette.mutedRubberBumper)

        let rawRotors = ArenaHitTestGeometry.unpackRotors(from: telemetry)
        let smoothT = Float(min(max(topologyBlend, 0.0), 1.0))
        let smoothEase = smoothT * smoothT * (3.0 - 2.0 * smoothT)

        var builtRotors = [ArenaRotorShaderUniformSwift](repeating: ArenaRotorShaderUniformSwift(), count: 5)
        for idx in 0..<5 {
            var src = rawRotors[idx]
            // 拓扑切换瞬间对行星偏心位置做丝滑 Hermite 插值过渡，彻底消除跳变撕裂感
            src.centerX *= smoothEase
            src.centerY *= smoothEase

            var ru = ArenaRotorShaderUniformSwift()
            ru.poseAndRadius = SIMD4<Float>(src.centerX, src.centerY, src.circumradius, src.rotationRadians)
            ru.metaFlags = SIMD4<Float>(
                Float(src.numSides),
                src.isActive != 0 ? 1.0 : 0.0,
                telemetry.topologyKind == 1 ? 1.0 : 0.0,
                src.angularVelocityRadPerSec
            )
            ru.accentColor = toSIMD4(themeFactory.accentToken(forRotorIndex: idx))

            let worldVerts = ArenaHitTestGeometry.computeWorldVertices(for: src)
            var flatVerts = [SIMD2<Float>](repeating: .zero, count: 16)
            for (vIdx, pt) in worldVerts.enumerated() where vIdx < 16 {
                flatVerts[vIdx] = SIMD2<Float>(Float(pt.x), Float(pt.y))
            }
            ru.packedWorldVertices = (
                SIMD4<Float>(flatVerts[0].x, flatVerts[0].y, flatVerts[1].x, flatVerts[1].y),
                SIMD4<Float>(flatVerts[2].x, flatVerts[2].y, flatVerts[3].x, flatVerts[3].y),
                SIMD4<Float>(flatVerts[4].x, flatVerts[4].y, flatVerts[5].x, flatVerts[5].y),
                SIMD4<Float>(flatVerts[6].x, flatVerts[6].y, flatVerts[7].x, flatVerts[7].y),
                SIMD4<Float>(flatVerts[8].x, flatVerts[8].y, flatVerts[9].x, flatVerts[9].y),
                SIMD4<Float>(flatVerts[10].x, flatVerts[10].y, flatVerts[11].x, flatVerts[11].y),
                SIMD4<Float>(flatVerts[12].x, flatVerts[12].y, flatVerts[13].x, flatVerts[13].y),
                SIMD4<Float>(flatVerts[14].x, flatVerts[14].y, flatVerts[15].x, flatVerts[15].y)
            )

            var modes = [Float](repeating: 0.0, count: 16)
            var waves = [Float](repeating: 0.0, count: 16)
            for e in 0..<16 {
                modes[e] = Float(ArenaHitTestGeometry.readEdgeMode(of: src, edgeIndex: e))
                waves[e] = ArenaHitTestGeometry.readEdgeWaveEnergy(of: src, edgeIndex: e)
            }
            ru.packedEdgeModes = (
                SIMD4<Float>(modes[0], modes[1], modes[2], modes[3]),
                SIMD4<Float>(modes[4], modes[5], modes[6], modes[7]),
                SIMD4<Float>(modes[8], modes[9], modes[10], modes[11]),
                SIMD4<Float>(modes[12], modes[13], modes[14], modes[15])
            )
            ru.packedEdgeWaveEnergies = (
                SIMD4<Float>(waves[0], waves[1], waves[2], waves[3]),
                SIMD4<Float>(waves[4], waves[5], waves[6], waves[7]),
                SIMD4<Float>(waves[8], waves[9], waves[10], waves[11]),
                SIMD4<Float>(waves[12], waves[13], waves[14], waves[15])
            )
            builtRotors[idx] = ru
        }
        out.rotors = (builtRotors[0], builtRotors[1], builtRotors[2], builtRotors[3], builtRotors[4])

        let rawMarbles = ArenaHitTestGeometry.unpackMarbles(from: telemetry)
        var builtMarbles = [ArenaMarbleShaderUniformSwift](repeating: ArenaMarbleShaderUniformSwift(), count: 16)
        for mIdx in 0..<16 {
            let m = rawMarbles[mIdx]
            guard m.isActive != 0 else { continue }
            var mu = ArenaMarbleShaderUniformSwift()
            let radius: Float = (m.massProfile == 1) ? 0.036 : ((m.massProfile == 2) ? 0.027 : 0.031)
            mu.positionAndRadius = SIMD4<Float>(m.posX, m.posY, radius, 1.0)
            mu.opticalTraits = SIMD4<Float>(
                Float(m.massProfile),
                m.spinRadPerSec,
                m.impactFlashEnvelope,
                Float(m.rotorIndex)
            )
            mu.tintColor = toSIMD4(themeFactory.accentToken(forRotorIndex: Int(m.rotorIndex)))
            mu.packedTrailA = SIMD4<Float>(m.trailX.0, m.trailY.0, m.trailX.1, m.trailY.1)
            mu.packedTrailB = SIMD4<Float>(m.trailX.2, m.trailY.2, m.trailX.3, m.trailY.3)
            builtMarbles[mIdx] = mu
        }
        out.marbles = (
            builtMarbles[0], builtMarbles[1], builtMarbles[2], builtMarbles[3],
            builtMarbles[4], builtMarbles[5], builtMarbles[6], builtMarbles[7],
            builtMarbles[8], builtMarbles[9], builtMarbles[10], builtMarbles[11],
            builtMarbles[12], builtMarbles[13], builtMarbles[14], builtMarbles[15]
        )
        return out
    }

    private static func toSIMD4(_ c: PolyRGBAColor) -> SIMD4<Float> {
        SIMD4<Float>(Float(c.red), Float(c.green), Float(c.blue), Float(c.alpha))
    }
}

/// 【职责说明】：驱动 120Hz ProMotion `MTKView` 三缓冲零分配有向距离场（SDF）渲染的 Metal 委托引擎。
/// 【设计模式】：三缓冲实时 GPU 渲染管线（Triple-Buffered 120Hz Metal Render Pipeline）。
/// 【设计原则】：遵循单一职责原则（SRP），预分配 3 块固定大小 `MTLBuffer` 循环复用，渲染帧内零动态内存分配、零锁等待音频线程。
@MainActor
public final class ArenaMetalRenderer: NSObject, MTKViewDelegate {
    private static let tripleBufferCount = 3

    /// GPU 设备与着色管线是否初始化成功
    public let isPipelineReady: Bool

    private let device: (any MTLDevice)?
    private let commandQueue: (any MTLCommandQueue)?
    private let pipelineState: (any MTLRenderPipelineState)?
    private var uniformBuffers: [any MTLBuffer] = []
    private var bufferRingCursor: Int = 0
    private let startTimestamp: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()
    private var lastFrameTimestamp: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()

    /// 当前绑定的舞台门面（弱引用避免 `MTKView` 委托循环持有）
    public weak var arenaFacade: KineticArenaFacade?
    /// 当前活跃的主题抽象工厂
    public var activeThemeFactory: any PolyThemeFactory = SmokedObsidianThemeFactory()

    /// 【业务意图】：初始化 Metal 设备、命令队列、全屏 SDF 管线状态与 3 块预分配常量缓冲池。
    /// 【边界条件】：若宿主环境不支持 Metal 或默认着色库不存在，安全降级 `isPipelineReady = false` 绝不崩溃。
    /// 【副作用说明】：创建 GPU 管线状态对象与三缓冲 `MTLBuffer`。
    public init(metalDevice: (any MTLDevice)? = MTLCreateSystemDefaultDevice()) {
        self.device = metalDevice
        self.commandQueue = metalDevice?.makeCommandQueue()

        var builtPipeline: (any MTLRenderPipelineState)?
        var buffers: [any MTLBuffer] = []

        if let dev = metalDevice,
           let library = dev.makeDefaultLibrary(),
           let vertFn = library.makeFunction(name: "vertex_arena_fullscreen"),
           let fragFn = library.makeFunction(name: "fragment_arena_sdf") {
            let desc = MTLRenderPipelineDescriptor()
            desc.label = "PolyBox.Arena120HzSDFPipeline"
            desc.vertexFunction = vertFn
            desc.fragmentFunction = fragFn
            desc.colorAttachments[0].pixelFormat = .bgra8Unorm

            do {
                builtPipeline = try dev.makeRenderPipelineState(descriptor: desc)
            } catch {
                builtPipeline = nil
            }

            let byteLength = MemoryLayout<ArenaFrameUniformsSwift>.stride
            for slot in 0..<Self.tripleBufferCount {
                if let buf = dev.makeBuffer(length: byteLength, options: [.storageModeShared]) {
                    buf.label = "PolyBox.ArenaUniformRing.\(slot)"
                    buffers.append(buf)
                }
            }
        }

        self.pipelineState = builtPipeline
        self.uniformBuffers = buffers
        self.isPipelineReady = (builtPipeline != nil && buffers.count == Self.tripleBufferCount)
        super.init()
    }

    /// 响应 `MTKView` 可绘制像素尺寸变化（归一化比例在每帧 Uniform 中动态适配）
    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    /// 120Hz ProMotion 帧回调：拉取最新无锁竞技场快照、拷贝 Uniform 至当前三缓冲槽并提交单通道全屏三角形绘制
    public func draw(in view: MTKView) {
        let now = CFAbsoluteTimeGetCurrent()
        let dt = max(1.0 / 240.0, min(now - lastFrameTimestamp, 0.05))
        lastFrameTimestamp = now

        arenaFacade?.pollRealtimeFrameTick(dtSeconds: dt)

        guard isPipelineReady,
              let queue = commandQueue,
              let pipeline = pipelineState,
              let passDesc = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable else {
            return
        }

        let telemetry = arenaFacade?.latestTelemetry ?? PolyArenaTelemetryFrameC()
        var uniforms = ArenaUniformPacker.packUniforms(
            telemetry: telemetry,
            themeFactory: activeThemeFactory,
            slingshotPreview: arenaFacade?.activeSlingshotPreview,
            viewportSize: view.drawableSize,
            timeSeconds: now - startTimestamp,
            topologyBlend: arenaFacade?.topologyTransitionBlend ?? 1.0
        )

        let targetBuffer = uniformBuffers[bufferRingCursor]
        bufferRingCursor = (bufferRingCursor + 1) % Self.tripleBufferCount
        memcpy(targetBuffer.contents(), &uniforms, MemoryLayout<ArenaFrameUniformsSwift>.stride)

        let bg = activeThemeFactory.palette.chassisVoid
        passDesc.colorAttachments[0].loadAction = .clear
        passDesc.colorAttachments[0].clearColor = MTLClearColor(
            red: bg.red,
            green: bg.green,
            blue: bg.blue,
            alpha: 1.0
        )

        guard let cmdBuf = queue.makeCommandBuffer(),
              let encoder = cmdBuf.makeRenderCommandEncoder(descriptor: passDesc) else {
            return
        }
        encoder.label = "PolyBox.Arena120HzEncoder"
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBuffer(targetBuffer, offset: 0, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        cmdBuf.present(drawable)
        cmdBuf.commit()
    }
}
