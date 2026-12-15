import AudioToolbox
import AVFAudio
import CoreAudioKit
import Foundation
import SwiftUI

/// 【职责说明】：实现 GarageBand 与 Logic Pro 沙盒安全的 AUv3 乐器插件核心（`aumu / pbxm / PyBx`），暴露完整 24 参数树与零 ARC 实时渲染闭包。
/// 【设计模式】：适配器与桥接模式（AUv3 Real-Time AudioUnit Adapter）。
/// 【设计原则】：遵循里氏替换原则（LSP）与实时音频线程铁律，`internalRenderBlock` 仅按值捕获 `uintptr_t` 整数地址，彻底杜绝 Swift ARC 自旋锁。
public final class PolyBoxAudioUnit: AUAudioUnit {
    private let engineBridge = PolyAudioBridge()
    private var outputBusArray: AUAudioUnitBusArray!
    private var parameterTreeStorage: AUParameterTree!
    private let monoScratchRightPtr: UnsafeMutablePointer<Float> = {
        let ptr = UnsafeMutablePointer<Float>.allocate(capacity: 4096)
        ptr.initialize(repeating: 0.0, count: 4096)
        return ptr
    }()

    deinit {
        monoScratchRightPtr.deinitialize(count: 4096)
        monoScratchRightPtr.deallocate()
    }

    /// 【业务意图】：按系统 AudioComponentDescription 初始化沙盒安全 AUv3 实例并组装 24 项自动化参数树。
    /// 【边界条件】：默认构建 48kHz 立体声浮点输出总线；总线分配失败时向上抛出系统 NSError。
    /// 【副作用说明】：创建底层 C++17 `PolyRealtimeContext` 与双向绑定的 `AUParameterTree`。
    public override init(
        componentDescription: AudioComponentDescription,
        options: AudioComponentInstantiationOptions = []
    ) throws {
        try super.init(componentDescription: componentDescription, options: options)

        guard let defaultFormat = AVAudioFormat(standardFormatWithSampleRate: 48_000.0, channels: 2) else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(kAudio_ParamError))
        }
        let stereoOutBus = try AUAudioUnitBus(format: defaultFormat)
        self.outputBusArray = AUAudioUnitBusArray(
            audioUnit: self,
            busType: .output,
            busses: [stereoOutBus]
        )
        self.maximumFramesToRender = 1024
        self.parameterTreeStorage = Self.buildParameterTree(bridge: engineBridge)
    }

    public override var outputBusses: AUAudioUnitBusArray {
        outputBusArray
    }

    public override var parameterTree: AUParameterTree? {
        get { parameterTreeStorage }
        set { parameterTreeStorage = newValue }
    }

    /// 【业务意图】：向宿主分配实时渲染资源并同步当前音轨硬件采样率与最大切片帧长。
    /// 【边界条件】：调用链完成后 `renderResourcesAllocated` 置为 true。
    /// 【副作用说明】：调用底层 C++ `prepareWithSampleRate:maxFramesPerSlice:`。
    public override func allocateRenderResources() throws {
        try super.allocateRenderResources()
        let activeRate = outputBusArray[0].format.sampleRate
        engineBridge.prepare(withSampleRate: activeRate, maxFramesPerSlice: maximumFramesToRender)
    }

    /// 【业务意图】：释放渲染期状态并清空无锁队列残留指令。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：重置底层引擎状态。
    public override func deallocateRenderResources() {
        engineBridge.resetRealtimeState()
        super.deallocateRenderResources()
    }

    /// 【业务意图】：提供实时高优音频线程调用的零 ARC、零锁渲染块。
    /// 【边界条件】：闭包外部预先提取纯值整数 `rawAddress: UInt`，闭包内部绝不触碰 `self` 或 `engineBridge` 对象引用。
    /// 【副作用说明】：原地填充 `outputData` 左右声道浮点采样。
    public override var internalRenderBlock: AUInternalRenderBlock {
        let rawAddress = engineBridge.rawContextAddress
        let scratchRightAddress = UInt(bitPattern: monoScratchRightPtr)
        return { _, _, frameCount, _, outputData, realtimeEventListHead, _ in
            // 实时音频消费线程直接读取宿主 MIDI 事件并激发模态池（绝不跨线程写入 SPSC 生产者环，零 ARC / 零竞争）
            var eventPtr = realtimeEventListHead
            while let ev = eventPtr {
                if ev.pointee.head.eventType == .MIDI {
                    let midi = ev.pointee.MIDI
                    let status = midi.data.0 & 0xF0
                    if status == 0x90 && midi.data.2 > 0 {
                        let normVel = Float(midi.data.2) / 127.0
                        PolyEngineTriggerExternalMidiNoteOnRenderThreadByAddress(rawAddress, midi.data.1 & 0x7F, normVel)
                    }
                }
                eventPtr = UnsafePointer<AURenderEvent>(ev.pointee.head.next)
            }

            let ablPointer = UnsafeMutableAudioBufferListPointer(outputData)
            guard ablPointer.count >= 1 else {
                return kAudio_ParamError
            }
            guard let leftPtr = ablPointer[0].mData?.assumingMemoryBound(to: Float.self) else {
                return kAudio_ParamError
            }
            let safeFrameCount = min(UInt32(frameCount), 4096)
            let rightPtr: UnsafeMutablePointer<Float>
            if ablPointer.count >= 2, let secondChannel = ablPointer[1].mData?.assumingMemoryBound(to: Float.self) {
                rightPtr = secondChannel
            } else if let scratchPtr = UnsafeMutablePointer<Float>(bitPattern: scratchRightAddress) {
                rightPtr = scratchPtr
            } else {
                return kAudio_ParamError
            }

            PolyEngineRenderRealtimeByAddress(rawAddress, leftPtr, rightPtr, safeFrameCount)
            return noErr
        }
    }

    /// 【业务意图】：提供供宿主紧凑内嵌视图直接同步修改的参数写入窄接口。
    /// 【边界条件】：通过 `AUParameterTree` 触发观察者以同步录制宿主轨道自动化包络。
    /// 【副作用说明】：写入参数树与无锁指令环。
    public func setHostParameter(_ address: PolyParameterAddress, value: Double) {
        let clamped = Float(address.clamp(value))
        if let param = parameterTreeStorage?.parameter(withAddress: AUParameterAddress(address.rawValue)) {
            param.value = clamped
        } else {
            _ = engineBridge.enqueueParameterAddress(address.rawValue, value: clamped)
        }
    }

    /// 【业务意图】：读取指定参数当前数值供宿主插件 UI 初始化与双向刷新。
    /// 【边界条件】：始终返回合法物理区间值。
    /// 【副作用说明】：无状态只读查询。
    public func readHostParameter(_ address: PolyParameterAddress) -> Double {
        Double(engineBridge.currentParameterValue(forAddress: address.rawValue))
    }

    /// 【业务意图】：序列化与恢复宿主工程存档（GarageBand / Logic Pro `fullState`），完整保存全部 24 项 `PolyParameterAddress` 自动化状态。
    /// 【边界条件】：忽略未知键并对恢复值执行合法区间钳位。
    /// 【副作用说明】：读取或批量更新 `AUParameterTree` 与底层引擎原子镜像。
    public override var fullState: [String: Any]? {
        get {
            var dict = super.fullState ?? [:]
            var paramsPayload: [String: Double] = [:]
            for addr in PolyParameterAddress.allCases {
                paramsPayload["\(addr.rawValue)"] = readHostParameter(addr)
            }
            dict["PolyBoxParametersV2"] = paramsPayload
            return dict
        }
        set {
            super.fullState = newValue
            if let paramsPayload = newValue?["PolyBoxParametersV2"] as? [String: Double] {
                for addr in PolyParameterAddress.allCases {
                    if let val = paramsPayload["\(addr.rawValue)"] {
                        setHostParameter(addr, value: val)
                    }
                }
            }
        }
    }

    private static func buildParameterTree(bridge: PolyAudioBridge) -> AUParameterTree {
        var nodes: [AUParameterNode] = []
        nodes.reserveCapacity(PolyParameterAddress.allCases.count)

        for spec in PolyParameterAddress.allCases {
            let param = AUParameterTree.createParameter(
                withIdentifier: "polybox.param.\(spec.rawValue)",
                name: spec.englishName,
                address: AUParameterAddress(spec.rawValue),
                min: AUValue(spec.validRange.lowerBound),
                max: AUValue(spec.validRange.upperBound),
                unit: .generic,
                unitName: nil,
                flags: [.flag_IsReadable, .flag_IsWritable, .flag_CanRamp],
                valueStrings: nil,
                dependentParameters: nil
            )
            param.value = AUValue(spec.defaultValue)
            nodes.append(param)
        }

        let tree = AUParameterTree.createTree(withChildren: nodes)
        let rawAddress = bridge.rawContextAddress
        nonisolated(unsafe) let bridgeRef = bridge

        tree.implementorValueObserver = { param, value in
            _ = PolyEnginePushParameterRealtimeByAddress(rawAddress, UInt16(param.address), value)
        }
        tree.implementorValueProvider = { param in
            bridgeRef.currentParameterValue(forAddress: UInt16(param.address))
        }
        tree.implementorStringFromValueCallback = { param, valuePtr in
            let current = Double(valuePtr?.pointee ?? param.value)
            if let resolved = PolyParameterAddress(rawValue: UInt16(param.address)) {
                return resolved.formattedReadout(for: current)
            }
            return String(format: "%.2f", current)
        }
        return tree
    }
}

/// 【职责说明】：承载 `PolyBoxAUv3` 插件自适应内嵌界面的视图控制器与工厂入口，在高度 < 360pt 宿主槽中自动切换为左右紧凑双栏台。
/// 【设计模式】：工厂入口与自适应宿主视图控制器（AUAudioUnitFactory & Adaptive Plugin Host VC）。
/// 【设计原则】：遵循单一职责原则（SRP）与响应式零裁切契约，共享主应用 `PolyThemeFactory` 与阻尼旋钮设计系统。
public final class PolyBoxAUv3ViewController: AUViewController {
    private var attachedAudioUnit: PolyBoxAudioUnit?
    private var hostingController: UIHostingController<PolyBoxAUv3EmbeddedView>?

    /// 【业务意图】：视图加载完成时挂载适配宿主尺寸的内嵌 SwiftUI 插件工作台。
    /// 【边界条件】：未绑定音频单元前先呈现默认出厂参数视图，避免宿主加载瞬间白屏。
    /// 【副作用说明】：创建并约束子控制器视图。
    public override func viewDidLoad() {
        super.viewDidLoad()
        installEmbeddedViewIfNeeded()
    }

    private func installEmbeddedViewIfNeeded() {
        guard isViewLoaded else { return }
        if let oldHost = hostingController {
            oldHost.willMove(toParent: nil)
            oldHost.view.removeFromSuperview()
            oldHost.removeFromParent()
        }
        let rootView = PolyBoxAUv3EmbeddedView(audioUnit: attachedAudioUnit)
        let hostVC = UIHostingController(rootView: rootView)
        addChild(hostVC)
        hostVC.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hostVC.view)
        NSLayoutConstraint.activate([
            hostVC.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostVC.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostVC.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostVC.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        hostVC.didMove(toParent: self)
        self.hostingController = hostVC
    }
    private func attachAudioUnitOnMainActor(_ unit: PolyBoxAudioUnit) {
        self.attachedAudioUnit = unit
        installEmbeddedViewIfNeeded()
    }
}

extension PolyBoxAUv3ViewController: AUAudioUnitFactory {
    /// 【业务意图】：在宿主 AudioToolbox/CoreAudio 任意调用线程安全创建 `PolyBoxAudioUnit` 并将 UI 挂载派发回 `@MainActor`。
    /// 【边界条件】：使用 `nonisolated` 实现避免 Swift 6 运行时主线程执行器断言崩溃。
    /// 【副作用说明】：创建 `PolyBoxAudioUnit` 并异步连接宿主视图。
    nonisolated public func createAudioUnit(with desc: AudioComponentDescription) throws -> AUAudioUnit {
        let unit = try PolyBoxAudioUnit(componentDescription: desc)
        nonisolated(unsafe) let createdUnit = unit
        Task { @MainActor [weak self] in
            self?.attachAudioUnitOnMainActor(createdUnit)
        }
        return unit
    }
}

/// 【职责说明】：为主线程 AUv3 SwiftUI 界面安全托管 `AUParameterObserverToken` 观察回调并双向刷新旋钮状态。
/// 【设计模式】：观察者适配器（Swift 6 Safe AUv3 Parameter Bridge）。
/// 【设计原则】：遵循单一职责原则（SRP）与 Swift 6 严格并发安全，避免在 View Struct 中直接逃逸捕获非 Sendable 令牌。
@MainActor
@Observable
public final class PolyAUv3ParameterBridge {
    private var observerToken: AUParameterObserverToken?

    /// 【业务意图】：构造 AUv3 参数观察生命周期桥接器。
    /// 【边界条件】：未绑定前保持空令牌状态。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：为宿主参数树注册实时自动化回调并在值变化时派发至主线程状态同步闭包。
    /// 【边界条件】：重复调用自动幂等跳过。
    /// 【副作用说明】：向 `AUParameterTree` 注册观察者令牌。
    public func attachObserver(
        to tree: AUParameterTree?,
        onParameterChange: @escaping @MainActor (PolyParameterAddress, Double) -> Void
    ) {
        guard observerToken == nil, let tree else { return }
        observerToken = tree.token(byAddingParameterObserver: { address, value in
            let rawAddr = UInt16(address)
            let doubleVal = Double(value)
            Task { @MainActor in
                if let resolved = PolyParameterAddress(rawValue: rawAddr) {
                    onParameterChange(resolved, doubleVal)
                }
            }
        })
    }

    /// 【业务意图】：从参数树注销观察者令牌防止插件关闭后悬垂回调。
    /// 【边界条件】：无活跃令牌或参数树时安全忽略。
    /// 【副作用说明】：释放参数树观察者。
    public func detachObserver(from tree: AUParameterTree?) {
        if let token = observerToken, let tree {
            tree.removeParameterObserver(token)
        }
        observerToken = nil
    }
}

/// 【职责说明】：标识 AUv3 紧凑插件面板当前映射的四组旋钮参数通道页，方便在窄窗内控制全部主要物理声学参数。
/// 【设计模式】：分页策略枚举（AUv3 Parameter Bank Selector）。
/// 【设计原则】：遵循开闭原则（OCP），避免窄视口拥挤。
public enum PolyAUv3KnobBank: String, CaseIterable, Sendable, Identifiable {
    /// 制琴与模态腔体参数页
    case luthiery = "LUTHIERY"
    /// 旋转运动学与重力磁井参数页
    case kinematics = "KINEMATICS"

    /// Identifiable 协议唯一键
    public var id: String { rawValue }
}

/// 【职责说明】：渲染 AUv3 宿主插件槽内的紧凑双栏钟表声学操控面板。
/// 【设计模式】：响应式插件面板视图（Adaptive AUv3 Embedded View）。
/// 【设计原则】：遵循单一职责原则（SRP），在 `< 360pt` 高度下自动切换为左几何舞台 + 右四旋钮双栏布局，在 `<= 430pt` 窄宽下自动切换 `2×2` 零裁切旋钮矩阵。
public struct PolyBoxAUv3EmbeddedView: View {
    private let audioUnit: PolyBoxAudioUnit?
    private let themeFactory: any PolyThemeFactory = SmokedObsidianThemeFactory()

    @State private var activeBank: PolyAUv3KnobBank = .luthiery
    @State private var modulusVal: Double = PolyParameterAddress.youngsModulusNormalized.defaultValue
    @State private var decayVal: Double = PolyParameterAddress.modalDecaySeconds.defaultValue
    @State private var chamberVal: Double = PolyParameterAddress.soundboxFDNWetMix.defaultValue
    @State private var motionVal: Double = PolyParameterAddress.motionRateMultiplier.defaultValue
    @State private var malletVal: Double = PolyParameterAddress.malletHardness.defaultValue
    @State private var bubbleVal: Double = PolyParameterAddress.suikinkutsuBubbleMix.defaultValue
    @State private var vortexVal: Double = PolyParameterAddress.magneticWellBlend.defaultValue
    @State private var tempoVal: Double = PolyParameterAddress.masterTempoBpm.defaultValue
    @State private var outerSides: Int = Int(PolyParameterAddress.rotor0Sides.defaultValue)
    @State private var parameterBridge = PolyAUv3ParameterBridge()

    /// 【业务意图】：绑定可选 `PolyBoxAudioUnit` 实例构造内嵌操控面板。
    /// 【边界条件】：当宿主仅预览 UI 尚未挂载实例时，安全使用出厂默认参数值展示。
    /// 【副作用说明】：纯视图构造。
    public init(audioUnit: PolyBoxAudioUnit?) {
        self.audioUnit = audioUnit
    }

    /// 渲染自适应宿主窗口高度与宽度的双栏、2×2 或纵向 AUv3 操控面板视图，紧凑高度下支持纵向平滑滚动防裁剪
    public var body: some View {
        let palette = themeFactory.palette

        GeometryReader { geo in
            let isCompactDualColumn = (geo.size.height < PolyLayoutTokens.auv3CompactHostMaxHeight) || (geo.size.width <= 360.0)
            let isNarrowHostWidth = geo.size.width < 430.0

            ZStack {
                palette.chassisVoid.swiftUIColor.ignoresSafeArea()

                if isCompactDualColumn {
                    ScrollView(.vertical, showsIndicators: false) {
                        HStack(alignment: .top, spacing: 6) {
                            miniRotorPreview(palette: palette)
                                .frame(
                                    width: isNarrowHostWidth ? max(108.0, geo.size.width * 0.36) : geo.size.width * 0.42,
                                    height: max(184.0, min(geo.size.height - 14.0, 260.0))
                                )
                            compactKnobMatrix(palette: palette, useTwoByTwoGrid: isNarrowHostWidth || geo.size.width < 560.0)
                        }
                        .padding(6)
                    }
                } else {
                    VStack(spacing: 10) {
                        miniRotorPreview(palette: palette)
                        compactKnobMatrix(palette: palette, useTwoByTwoGrid: isNarrowHostWidth)
                    }
                    .padding(10)
                }
            }
        }
        .environment(\.polyThemeFactory, themeFactory)
        .onAppear {
            syncAllKnobStatesFromHost()
            parameterBridge.attachObserver(to: audioUnit?.parameterTree) { resolved, doubleVal in
                switch resolved {
                case .youngsModulusNormalized: modulusVal = doubleVal
                case .modalDecaySeconds: decayVal = doubleVal
                case .soundboxFDNWetMix: chamberVal = doubleVal
                case .motionRateMultiplier: motionVal = doubleVal
                case .malletHardness: malletVal = doubleVal
                case .suikinkutsuBubbleMix: bubbleVal = doubleVal
                case .magneticWellBlend: vortexVal = doubleVal
                case .masterTempoBpm: tempoVal = doubleVal
                case .rotor0Sides: outerSides = Int(doubleVal.rounded())
                default: break
                }
            }
        }
        .onDisappear {
            parameterBridge.detachObserver(from: audioUnit?.parameterTree)
        }
    }

    private func syncAllKnobStatesFromHost() {
        guard let au = audioUnit else { return }
        modulusVal = au.readHostParameter(.youngsModulusNormalized)
        decayVal = au.readHostParameter(.modalDecaySeconds)
        chamberVal = au.readHostParameter(.soundboxFDNWetMix)
        motionVal = au.readHostParameter(.motionRateMultiplier)
        malletVal = au.readHostParameter(.malletHardness)
        bubbleVal = au.readHostParameter(.suikinkutsuBubbleMix)
        vortexVal = au.readHostParameter(.magneticWellBlend)
        tempoVal = au.readHostParameter(.masterTempoBpm)
        outerSides = Int(au.readHostParameter(.rotor0Sides).rounded())
    }

    private func miniRotorPreview(palette: PolyThemePalette) -> some View {
        ZStack {
            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.52)
                let radius = min(size.width, size.height) * 0.34
                let sides = max(3, outerSides)
                var path = Path()
                for i in 0...sides {
                    let angle = (Double(i % sides) / Double(sides)) * 2.0 * Double.pi - Double.pi * 0.5
                    let pt = CGPoint(
                        x: center.x + radius * CGFloat(Foundation.cos(angle)),
                        y: center.y + radius * CGFloat(Foundation.sin(angle))
                    )
                    if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
                }
                path.closeSubpath()
                context.stroke(path, with: .color(palette.accentTourbillonBrass.swiftUIColor), lineWidth: 2.0)
            }
            .vernierScaleRing(tickCount: 24, insetPadding: 6)

            VStack {
                HStack {
                    Text("POLYBOX AUv3")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 2)
                }
                Spacer()
            }
            .padding(8)
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 12, innerPadding: 4)
    }

    private func compactKnobMatrix(palette: PolyThemePalette, useTwoByTwoGrid: Bool) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                ForEach(PolyAUv3KnobBank.allCases) { bank in
                    let isSelected = (activeBank == bank)
                    Button {
                        activeBank = bank
                    } label: {
                        Text(bank.rawValue)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .bold))
                            .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkSecondary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 7)
                    }
                    .buttonStyle(.plain)
                }
            }

            PolygonRotorPaddles(
                rotorIndex: 0,
                selectedSides: Binding(
                    get: { outerSides },
                    set: { newSides in
                        outerSides = newSides
                        audioUnit?.setHostParameter(.rotor0Sides, value: Double(newSides))
                    }
                ),
                sideChoices: [3, 4, 5, 6, 8]
            )

            if useTwoByTwoGrid {
                VStack(spacing: 6) {
                    HStack(spacing: 6) {
                        firstKnobSlot()
                        secondKnobSlot()
                    }
                    HStack(spacing: 6) {
                        thirdKnobSlot()
                        fourthKnobSlot()
                    }
                }
            } else {
                HStack(spacing: 6) {
                    firstKnobSlot()
                    secondKnobSlot()
                    thirdKnobSlot()
                    fourthKnobSlot()
                }
            }
        }
        .horologicalBezel(isElevatedCard: false, cornerRadius: 12, innerPadding: 8)
    }

    @ViewBuilder
    private func firstKnobSlot() -> some View {
        if activeBank == .luthiery {
            auv3Knob(address: .youngsModulusNormalized, title: "MODULUS", binding: $modulusVal)
        } else {
            auv3Knob(address: .masterTempoBpm, title: "TEMPO", binding: $tempoVal)
        }
    }

    @ViewBuilder
    private func secondKnobSlot() -> some View {
        if activeBank == .luthiery {
            auv3Knob(address: .modalDecaySeconds, title: "DECAY", binding: $decayVal)
        } else {
            auv3Knob(address: .motionRateMultiplier, title: "MOTION", binding: $motionVal)
        }
    }

    @ViewBuilder
    private func thirdKnobSlot() -> some View {
        if activeBank == .luthiery {
            auv3Knob(address: .malletHardness, title: "MALLET", binding: $malletVal)
        } else {
            auv3Knob(address: .magneticWellBlend, title: "VORTEX", binding: $vortexVal)
        }
    }

    @ViewBuilder
    private func fourthKnobSlot() -> some View {
        if activeBank == .luthiery {
            auv3Knob(address: .soundboxFDNWetMix, title: "CHAMBER", binding: $chamberVal)
        } else {
            auv3Knob(address: .suikinkutsuBubbleMix, title: "DRIP CAV", binding: $bubbleVal)
        }
    }

    private func auv3Knob(
        address: PolyParameterAddress,
        title: String,
        binding: Binding<Double>
    ) -> some View {
        DampedRotaryKnob(
            title: title,
            value: Binding(
                get: { binding.wrappedValue },
                set: {
                    binding.wrappedValue = $0
                    audioUnit?.setHostParameter(address, value: $0)
                }
            ),
            in: address.validRange,
            defaultValue: address.defaultValue,
            valueFormatter: { address.formattedReadout(for: $0) }
        )
    }
}
