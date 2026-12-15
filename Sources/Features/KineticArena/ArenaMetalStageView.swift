import MetalKit
import SwiftUI

/// 【职责说明】：封装 120Hz ProMotion `MTKView` 的 SwiftUI 桥接视图（并在无 GPU 的纯虚拟无头测试环境中自动无缝回退至等比例矢量 `Canvas`）。
/// 【设计模式】：平台视图桥接与优雅降级模式（UIViewRepresentable 120Hz Metal Host）。
/// 【设计原则】：遵循单一职责原则（SRP），零 `View.body` 物理运算，自动同步当前 `PolyThemeFactory` 与 `KineticArenaFacade`。
public struct ArenaMetalStageView: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let facade: KineticArenaFacade

    /// 【业务意图】：绑定主舞台门面控制器构造 120Hz Metal 舞台视图。
    /// 【边界条件】：自动检测宿主设备是否具备 `MTLCreateSystemDefaultDevice()`。
    /// 【副作用说明】：纯视图声明。
    public init(facade: KineticArenaFacade) {
        self.facade = facade
    }

    /// 优先挂载原生 120Hz `MTKView`，若运行于无 Metal 设备的无头环境则回退至轻量遥测矢量画布
    public var body: some View {
        if MTLCreateSystemDefaultDevice() != nil {
            ArenaNativeMTKRepresentable(facade: facade, themeFactory: themeFactory)
        } else {
            headlessVectorFallbackCanvas
        }
    }

    private var headlessVectorFallbackCanvas: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { _ in
            Canvas { context, size in
                let snap = facade.latestTelemetry
                let rotors = ArenaHitTestGeometry.unpackRotors(from: snap)
                let marbles = ArenaHitTestGeometry.unpackMarbles(from: snap)
                let minDim = max(1.0, min(size.width, size.height))
                let scale = minDim / 2.16
                let origin = CGPoint(x: size.width * 0.5, y: size.height * 0.5)

                for (rIdx, rotor) in rotors.enumerated() where rotor.isActive != 0 {
                    let verts = ArenaHitTestGeometry.computeWorldVertices(for: rotor)
                    guard verts.count >= 3 else { continue }
                    let accent = themeFactory.accentToken(forRotorIndex: rIdx).swiftUIColor

                    for eIdx in 0..<verts.count {
                        let pA = verts[eIdx]
                        let pB = verts[(eIdx + 1) % verts.count]
                        var edgePath = Path()
                        edgePath.move(to: CGPoint(x: origin.x + pA.x * scale, y: origin.y + pA.y * scale))
                        edgePath.addLine(to: CGPoint(x: origin.x + pB.x * scale, y: origin.y + pB.y * scale))

                        let mode = ArenaHitTestGeometry.readEdgeMode(of: rotor, edgeIndex: eIdx)
                        if mode == EdgeAcousticModeDescriptor.mutedRubber.rawValue {
                            context.stroke(
                                edgePath,
                                with: .color(themeFactory.palette.mutedRubberBumper.swiftUIColor),
                                style: StrokeStyle(lineWidth: 2.2, lineCap: .round, dash: [5, 4])
                            )
                        } else {
                            context.stroke(edgePath, with: .color(accent), lineWidth: 2.4)
                        }
                    }
                }

                for marble in marbles where marble.isActive != 0 {
                    let mx = origin.x + CGFloat(marble.posX) * scale
                    let my = origin.y + CGFloat(marble.posY) * scale
                    let rad: CGFloat = max(5.0, 0.032 * scale)
                    let rect = CGRect(x: mx - rad, y: my - rad, width: rad * 2.0, height: rad * 2.0)
                    let tint = themeFactory.accentToken(forRotorIndex: Int(marble.rotorIndex)).swiftUIColor
                    context.fill(Path(ellipseIn: rect), with: .color(tint))
                }
            }
            .task {
                while !Task.isCancelled {
                    facade.pollRealtimeFrameTick(dtSeconds: 1.0 / 60.0)
                    do {
                        try await Task.sleep(nanoseconds: 16_666_667)
                    } catch {
                        break
                    }
                }
            }
        }
    }
}

/// 【职责说明】：将 `MTKView` 与 `ArenaMetalRenderer` 桥接至 SwiftUI 视图层级的 `UIViewRepresentable` 容器。
/// 【设计模式】：适配器模式（UIKit-to-SwiftUI Metal View Adapter）。
/// 【设计原则】：遵循单一职责原则（SRP），锁定 `preferredFramesPerSecond = 120` 并在主题变化时零重建热刷新。
private struct ArenaNativeMTKRepresentable: UIViewRepresentable {
    let facade: KineticArenaFacade
    let themeFactory: any PolyThemeFactory

    func makeCoordinator() -> ArenaMetalRenderer {
        let renderer = ArenaMetalRenderer()
        renderer.arenaFacade = facade
        renderer.activeThemeFactory = themeFactory
        return renderer
    }

    func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        mtkView.preferredFramesPerSecond = 120
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.framebufferOnly = true
        mtkView.isPaused = false
        mtkView.enableSetNeedsDisplay = false
        mtkView.isOpaque = true
        mtkView.delegate = context.coordinator
        return mtkView
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.arenaFacade = facade
        context.coordinator.activeThemeFactory = themeFactory
    }
}

/// 【职责说明】：覆盖在 120Hz `ArenaMetalStageView` 之上的透明多手势识别交互层（统一分派弹弓划动发射、双击消珠、单击腔壁五态切换与外圈 72 齿切向搓盘）。
/// 【设计模式】：手势控制器覆盖层（Direct-Manipulation Gesture Controller Overlay）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `View.body` 零物理计算铁律，所有屏幕坐标转换与碰撞拾取全部委托 `ArenaHitTestGeometry` 与 `KineticArenaFacade` 执行。
public struct ArenaGestureOverlay: View {
    private let facade: KineticArenaFacade

    @State private var isScrubbingOuterRim: Bool = false
    @State private var previousDragArenaPoint: CGPoint?
    @State private var dragMidpointArenaSample: CGPoint?
    @State private var dragStepCount: Int = 0
    @State private var lastDragTimestamp: TimeInterval = 0.0

    /// 【业务意图】：构造绑定 `KineticArenaFacade` 的四大直觉手势覆盖层。
    /// 【边界条件】：不阻塞辅助功能标识读取，完整覆盖正方形竞技场区域。
    /// 【副作用说明】：纯视图构造。
    public init(facade: KineticArenaFacade) {
        self.facade = facade
    }

    /// 声明无冲突的双击、单击与分区拖拽（内腔弹弓投珠 vs 外圈切向搓盘）手势矩阵
    public var body: some View {
        GeometryReader { proxy in
            let viewSize = proxy.size

            Color.clear
                .contentShape(Rectangle())
                .accessibilityIdentifier("arena.gestureCanvas")
                .gesture(
                    SpatialTapGesture(count: 2)
                        .onEnded { value in
                            let arenaPt = ArenaHitTestGeometry.viewPointToNormalizedArena(
                                location: value.location,
                                viewportSize: viewSize
                            )
                            do {
                                _ = try facade.removeMarbleNearArenaPoint(arenaPt)
                            } catch {
                                // 满队列瞬态由顶层会话横幅统一提示
                            }
                        }
                )
                .simultaneousGesture(
                    SpatialTapGesture(count: 1)
                        .onEnded { value in
                            let arenaPt = ArenaHitTestGeometry.viewPointToNormalizedArena(
                                location: value.location,
                                viewportSize: viewSize
                            )
                            do {
                                _ = try facade.cycleNearestEdgeAtArenaPoint(arenaPt)
                            } catch {
                                // 非命中或满队列安全忽略
                            }
                        }
                )
                .gesture(
                    DragGesture(minimumDistance: 7.0)
                        .onChanged { value in
                            handleDragChanged(value: value, viewportSize: viewSize)
                        }
                        .onEnded { value in
                            handleDragEnded(value: value, viewportSize: viewSize)
                        }
                )
        }
    }

    private func handleDragChanged(value: DragGesture.Value, viewportSize: CGSize) {
        let startArena = ArenaHitTestGeometry.viewPointToNormalizedArena(
            location: value.startLocation,
            viewportSize: viewportSize
        )
        let currentArena = ArenaHitTestGeometry.viewPointToNormalizedArena(
            location: value.location,
            viewportSize: viewportSize
        )
        let nowSec = value.time.timeIntervalSinceReferenceDate

        if dragStepCount == 0 {
            isScrubbingOuterRim = ArenaHitTestGeometry.isPointInOuterRimScrubZone(startArena)
            previousDragArenaPoint = startArena
            dragMidpointArenaSample = nil
            lastDragTimestamp = nowSec
            if isScrubbingOuterRim {
                facade.beginOuterRimScrub(at: startArena)
            }
        }

        dragStepCount += 1
        if dragStepCount == 4 {
            dragMidpointArenaSample = currentArena
        }

        if isScrubbingOuterRim {
            let prevPt = previousDragArenaPoint ?? startArena
            let dt = max(1.0 / 240.0, nowSec - lastDragTimestamp)
            do {
                try facade.stepOuterRimScrub(from: prevPt, to: currentArena, dtSeconds: dt)
            } catch {
                // 实时瞬态忽略
            }
        } else {
            facade.updateSlingshotPreview(
                anchorArenaPoint: startArena,
                currentArenaPoint: currentArena,
                midArenaPoint: dragMidpointArenaSample
            )
        }

        previousDragArenaPoint = currentArena
        lastDragTimestamp = nowSec
    }

    private func handleDragEnded(value: DragGesture.Value, viewportSize: CGSize) {
        let startArena = ArenaHitTestGeometry.viewPointToNormalizedArena(
            location: value.startLocation,
            viewportSize: viewportSize
        )
        let releaseArena = ArenaHitTestGeometry.viewPointToNormalizedArena(
            location: value.location,
            viewportSize: viewportSize
        )

        if isScrubbingOuterRim {
            facade.endOuterRimScrub()
        } else {
            do {
                try facade.commitSlingshotRelease(
                    anchorArenaPoint: startArena,
                    releaseArenaPoint: releaseArena,
                    midArenaPoint: dragMidpointArenaSample
                )
            } catch {
                // 满队列瞬态忽略
            }
        }

        isScrubbingOuterRim = false
        previousDragArenaPoint = nil
        dragMidpointArenaSample = nil
        dragStepCount = 0
    }
}
