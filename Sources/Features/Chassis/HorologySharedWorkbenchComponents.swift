import SwiftUI

/// 【职责说明】：定义紧凑单栏视口下各工作舱二级分析仪分页枚举的统一展示契约。
/// 【设计模式】：视图标签项协议（Polymorphic Sub-Instrument Tab Item Contract）。
/// 【设计原则】：遵循开闭原则（OCP）与 DRY 原则，统一承载 Pieces 2–5 紧凑视口的四档仪器切换栏而零重复布局代码。
public protocol HorologyCompactTabDescriptor: CaseIterable, Identifiable, Equatable, Sendable {
    /// 面向英文 UI 胶囊的短标题
    var tabTitle: String { get }
    /// 对应的 SF Symbols 图标名
    var symbolName: String { get }
    /// 无障碍与 UI 测试标识符后缀
    var accessibilitySlug: String { get }
}

/// 【职责说明】：渲染紧凑视口下统一规格的高对比度二级仪器分页切换条（`>= 44×44pt` 热区）。
/// 【设计模式】：泛型可复用组合控件（Generic Horological Sub-Tab Bar）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 原则，消除各工作舱重复的分页按钮渲染代码。
public struct HorologyCompactSubTabBar<Tab: HorologyCompactTabDescriptor>: View where Tab.AllCases: RandomAccessCollection {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 无障碍标识符命名空间前缀（如 `"luthiery"` 或 `"microtonal"`）
    public let identifierPrefix: String
    /// 当前选中的分页标签绑定
    @Binding public var selection: Tab

    /// 【业务意图】：构造绑定指定泛型分页枚举的紧凑二级仪器切换栏。
    /// 【边界条件】：所有枚举项等宽排布且最小高度锁定 `44pt`。
    /// 【副作用说明】：纯视图构造。
    public init(identifierPrefix: String, selection: Binding<Tab>) {
        self.identifierPrefix = identifierPrefix
        self._selection = selection
    }

    /// 渲染泛型多档精密仪器标签胶囊条
    public var body: some View {
        let palette = themeFactory.palette
        HStack(spacing: 5) {
            ForEach(Tab.allCases) { tab in
                let isSelected = (selection == tab)
                Button {
                    selection = tab
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: tab.symbolName)
                            .font(.system(size: 11.5, weight: .semibold))
                        Text(tab.tabTitle)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(
                        isSelected ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkPrimary.swiftUIColor.opacity(0.84)
                    )
                    .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(
                        isSelected: isSelected,
                        activeFill: palette.cardElevated,
                        activeStroke: palette.accentCeladonPhosphor,
                        inactiveIsPanelSurface: true,
                        cornerRadius: 10
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("\(identifierPrefix).tab.\(tab.accessibilitySlug)")
            }
        }
    }
}

/// 【职责说明】：渲染绑定全局会话协调器的多通道机械阻尼旋钮底座条（供六大工作舱统一复用）。
/// 【设计模式】：参数驱动仪表条组件（Data-Driven Rotary Parameter Strip）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 原则，集中封装 `DampedRotaryKnob` 与 `PolyBoxSessionCoordinator` 的实时写入与松手历史提交桥接。
public struct HorologyParameterKnobStrip: View {
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    private let addresses: [PolyParameterAddress]
    private let isCompact: Bool
    private let onAfterMutation: (() -> Void)?

    /// 【业务意图】：按指定参数地址序列构造等宽阻尼旋钮横条。
    /// 【边界条件】：`onAfterMutation` 在旋钮实时拖动与松手提交后均回调以刷新工作舱预计算快照。
    /// 【副作用说明】：纯视图构造。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        addresses: [PolyParameterAddress],
        isCompact: Bool,
        onAfterMutation: (() -> Void)? = nil
    ) {
        self.coordinator = coordinator
        self.addresses = addresses
        self.isCompact = isCompact
        self.onAfterMutation = onAfterMutation
    }

    /// 渲染带机械倒角底座的多参数阻尼旋钮阵列
    public var body: some View {
        HStack(spacing: isCompact ? 8 : 16) {
            ForEach(addresses) { address in
                DampedRotaryKnob(
                    title: address.compactKnobLabel,
                    value: Binding(
                        get: { coordinator.value(for: address) },
                        set: { nextVal in
                            coordinator.setParameterLive(address, rawValue: nextVal)
                            onAfterMutation?()
                        }
                    ),
                    in: address.validRange,
                    defaultValue: address.defaultValue,
                    valueFormatter: { address.formattedReadout(for: $0) },
                    onCommitGesture: { prev, next in
                        coordinator.commitParameterMutation(address, from: prev, to: next)
                        onAfterMutation?()
                    }
                )
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 2)
        .padding(.bottom, 2)
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }
}

/// 【职责说明】：渲染跨工作舱共用的交互式声学/微音律/复合律动故障诊断与定量修复抽屉（`HorologyFaultDiagnosisDrawer`）。
/// 【设计模式】：可复用教学诊断面板组件（Shared Physics Fault-Diagnosis Drawer View）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 原则，以参数化命名空间服务制琴、微音律、空间共鸣箱与律动道场全部 36 节故障课程。
public struct HorologyFaultDiagnosisDrawer: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let drawerHeaderTitle: String
    private let identifierPrefix: String
    private let lessons: [InteractiveHorologyLesson]
    private let activeLesson: InteractiveHorologyLesson?
    private let evaluation: LessonDiagnosisEvaluationResult?
    private let onSelectLesson: (InteractiveHorologyLesson) -> Void
    private let onApplyReferenceRepair: () -> Void
    private let onExitDrill: () -> Void

    /// 【业务意图】：构造可复用的交互式物理故障诊断与定量修复抽屉。
    /// 【边界条件】：未激活课程时仅展开紧凑横向课程编号栏，选中后平滑展开逐项物理验收读数与一键修复按钮。
    /// 【副作用说明】：纯视图构造。
    public init(
        drawerHeaderTitle: String,
        identifierPrefix: String,
        lessons: [InteractiveHorologyLesson],
        activeLesson: InteractiveHorologyLesson?,
        evaluation: LessonDiagnosisEvaluationResult?,
        onSelectLesson: @escaping (InteractiveHorologyLesson) -> Void,
        onApplyReferenceRepair: @escaping () -> Void,
        onExitDrill: @escaping () -> Void
    ) {
        self.drawerHeaderTitle = drawerHeaderTitle
        self.identifierPrefix = identifierPrefix
        self.lessons = lessons
        self.activeLesson = activeLesson
        self.evaluation = evaluation
        self.onSelectLesson = onSelectLesson
        self.onApplyReferenceRepair = onApplyReferenceRepair
        self.onExitDrill = onExitDrill
    }

    /// 渲染课程编号拨片条、故障操作指引、逐条定量验收绿灯及一键参考修复动作组
    public var body: some View {
        let palette = themeFactory.palette

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(drawerHeaderTitle)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Spacer()
                if let eval = evaluation {
                    Text(eval.isFullyRepaired ? "REPAIRED 100%" : String(format: "PROGRESS %.0f%%", eval.completionFraction * 100.0))
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                        .foregroundStyle(
                            eval.isFullyRepaired
                                ? palette.accentCeladonPhosphor.swiftUIColor
                                : palette.accentCopperHarmonic.swiftUIColor
                        )
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(lessons) { lesson in
                        let isActive = (activeLesson?.id == lesson.id)
                        Button {
                            onSelectLesson(lesson)
                        } label: {
                            Text(String(format: "L%02d", lesson.lessonNumber))
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .bold))
                                .foregroundStyle(
                                    isActive ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor
                                )
                                .frame(
                                    minWidth: PolyLayoutTokens.minimumHitTargetDimension,
                                    minHeight: PolyLayoutTokens.minimumHitTargetDimension
                                )
                                .horologicalChipSurface(isSelected: isActive, cornerRadius: 9)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(lesson.numberedLessonTitle)
                        .accessibilityIdentifier("\(identifierPrefix).lesson.\(lesson.lessonNumber)")
                    }
                }
                .padding(.trailing, 24)
            }
            .horizontalScrollEdgeFade(trailingFadeFraction: 0.22)

            if let lesson = activeLesson, let eval = evaluation {
                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.numberedLessonTitle)
                        .font(PolyLayoutTokens.controlLabelFont(size: 13.0, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)

                    Text(lesson.repairActionDirective)
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .regular))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)

                    ForEach(Array(eval.checkDetails.enumerated()), id: \.offset) { _, detail in
                        HStack(spacing: 6) {
                            Image(systemName: detail.isSatisfied ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                                .foregroundStyle(
                                    detail.isSatisfied
                                        ? palette.accentCeladonPhosphor.swiftUIColor
                                        : palette.accentCopperHarmonic.swiftUIColor
                                )
                            Text("\(detail.requirementTitle) — \(detail.measuredReadout)")
                                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .medium))
                                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                .lineLimit(2)
                        }
                    }

                    HStack(spacing: 8) {
                        Button(action: onApplyReferenceRepair) {
                            Text("Apply Reference Repair")
                                .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                                .foregroundStyle(palette.onBrassInk.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                                .horologicalChipSurface(isSelected: true, cornerRadius: 10)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("\(identifierPrefix).applyReferenceRepairButton")

                        Button(action: onExitDrill) {
                            Text("Exit Drill")
                                .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .medium))
                                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                .padding(.horizontal, 12)
                                .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                                .horologicalChipSurface(isSelected: false, cornerRadius: 10)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(8)
                .horologicalChipSurface(isSelected: false, cornerRadius: 10)
            }
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: 10
        )
    }
}

/// 【职责说明】：集中封装故障诊断课程在各工作舱门面中的参数注入、实时定量评估与可撤销参考修复宏命令构建服务。
/// 【设计模式】：无状态应用层协调助手（Stateless Fault-Lesson Session Helper）。
/// 【设计原则】：遵循 DRY 原则，彻底消除多个工作舱门面之间的故障载入与参考修复宏命令重复代码。
@MainActor
public enum HorologyFaultLessonSessionHelper {
    /// 【业务意图】：将指定故障课程的基准机芯与故障参数集注入 `PolyBoxSessionCoordinator`。
    /// 【边界条件】：若基准机芯不存在则仅在当前参数上叠加故障覆写。
    /// 【副作用说明】：更新协调器实时参数镜像。
    public static func injectBrokenLessonState(
        _ lesson: InteractiveHorologyLesson,
        into coordinator: PolyBoxSessionCoordinator
    ) {
        if let basePreset = CuratedHorologyCatalog.mechanism(withID: lesson.baseMechanismID) {
            coordinator.loadMechanismPreset(basePreset)
        }
        for (addr, brokenVal) in lesson.brokenParameterOverrides {
            coordinator.setParameterLive(addr, rawValue: brokenVal)
        }
    }

    /// 【业务意图】：读取协调器当前全部 24 项参数并对激活的故障课程执行定量物理验收评估。
    /// 【边界条件】：`lesson` 为 `nil` 时直接返回 `nil`。
    /// 【副作用说明】：纯只读评估。
    public static func evaluateActiveLesson(
        _ lesson: InteractiveHorologyLesson?,
        using coordinator: PolyBoxSessionCoordinator
    ) -> LessonDiagnosisEvaluationResult? {
        guard let lesson else { return nil }
        var currentParams: [PolyParameterAddress: Double] = [:]
        for addr in PolyParameterAddress.allCases {
            currentParams[addr] = coordinator.value(for: addr)
        }
        return InteractiveLessonRepairEvaluator.evaluate(lesson: lesson, parameters: currentParams)
    }

    /// 【业务意图】：为当前激活的故障课程构造并执行一键可撤销的大师参考修复宏命令。
    /// 【边界条件】：所有参数按地址升序确定性打包进 `CompositeHorologyCommand`。
    /// 【副作用说明】：向 `commandHistory` 执行宏命令并回调 `onRecompute`。
    public static func executeReferenceRepairCommand(
        for lesson: InteractiveHorologyLesson,
        coordinator: PolyBoxSessionCoordinator,
        commandHistory: HorologyCommandHistory,
        timestampSeconds: Double,
        onRecompute: @escaping @MainActor () -> Void
    ) throws {
        var children: [any UndoableHorologyCommand] = []
        for (addr, targetVal) in lesson.referenceRepairOverrides.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
            let prevVal = coordinator.value(for: addr)
            children.append(
                ValueSnapshotCommand<Double>(
                    actionTitle: "Repair \(addr.englishName)",
                    timestampSeconds: timestampSeconds,
                    previousValue: prevVal,
                    targetValue: targetVal
                ) { applied in
                    coordinator.setParameterLive(addr, rawValue: applied)
                    onRecompute()
                }
            )
        }
        let macro = CompositeHorologyCommand(
            actionTitle: "Solve \(lesson.numberedLessonTitle)",
            timestampSeconds: timestampSeconds,
            children: children
        )
        try commandHistory.execute(macro)
        onRecompute()
    }

    /// 【业务意图】：若当前存在激活的故障课程，构造并执行可撤销的大师参考修复宏命令并联动凸轮棘爪触觉反馈。
    /// 【边界条件】：`activeLesson` 为 `nil` 时安全空操作。
    /// 【副作用说明】：向 `commandHistory` 提交宏命令、回调 `onRecompute` 并触发机械棘爪触觉。
    public static func applyReferenceRepairIfActive(
        activeLesson: InteractiveHorologyLesson?,
        coordinator: PolyBoxSessionCoordinator,
        commandHistory: HorologyCommandHistory,
        haptics: CoreHapticsTransientSynthesizer,
        timestampSeconds: Double,
        onRecompute: @escaping @MainActor () -> Void
    ) throws {
        guard let lesson = activeLesson else { return }
        try executeReferenceRepairCommand(
            for: lesson,
            coordinator: coordinator,
            commandHistory: commandHistory,
            timestampSeconds: timestampSeconds,
            onRecompute: onRecompute
        )
        haptics.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
    }
}

/// 【职责说明】：渲染跨工作舱共用的双行目录选项卡片按钮（主标题 + 物理遥测副标题 + 选中黄铜荧光描边，最小高度 `44pt`）。
/// 【设计模式】：可复用组合卡片控件（Shared Horological Catalog Option Card）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 原则，统一承载 24 种制琴材料、11 种世界微音律与 16 种建筑共鸣壁材选择器卡片。
public struct HorologicalCatalogOptionCard: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    /// 卡片首行英文主标题
    public let title: String
    /// 卡片次行等宽物理指标副标题
    public let telemetrySubtitle: String
    /// 当前是否处于选中高亮态
    public let isSelected: Bool
    /// 无障碍与 UI 测试标识符
    public let accessibilityID: String
    /// 点击触发动作回调
    public let action: () -> Void

    /// 【业务意图】：构造带双行铭牌与选中黄铜辉光的横向目录卡片按钮。
    /// 【边界条件】：触控高度恒定不低于 `PolyLayoutTokens.minimumHitTargetDimension`（`44pt`）。
    /// 【副作用说明】：纯视图构造。
    public init(
        title: String,
        telemetrySubtitle: String,
        isSelected: Bool,
        accessibilityID: String,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.telemetrySubtitle = telemetrySubtitle
        self.isSelected = isSelected
        self.accessibilityID = accessibilityID
        self.action = action
    }

    /// 渲染带精密金属边框与选中辉光的双行目录卡片按钮
    public var body: some View {
        let palette = themeFactory.palette
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.2, weight: .semibold))
                    .foregroundStyle(
                        isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.inkPrimary.swiftUIColor
                    )
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                    .fixedSize(horizontal: false, vertical: true)
                Text(telemetrySubtitle)
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.4, weight: .medium))
                    .foregroundStyle(
                        isSelected ? palette.accentTourbillonBrass.swiftUIColor.opacity(0.92) : palette.inkSecondary.swiftUIColor
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(minWidth: 132, maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension, alignment: .leading)
            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
            .phosphorGlow(
                accent: palette.accentTourbillonBrass,
                isIlluminated: isSelected,
                cornerRadius: 10
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(accessibilityID)
    }
}
