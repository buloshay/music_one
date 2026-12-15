import SwiftUI

/// 【职责说明】：渲染科学天文台通用精密工程读数徽章卡片（纯英文标签、等宽遥测数值、WCAG AA 高对比配色）。
/// 【设计模式】：原子设计系统展示组件（Atomic Telemetry Metric Tile）。
/// 【设计原则】：遵循单一职责原则（SRP）与 DRY 准则，统一全天文台 8 大实验翼的仪器读数视觉语言。
public struct ObservatoryTelemetryBadge: View {
    private let label: String
    private let value: String
    private let accentColor: Color
    private let palette: PolyThemePalette

    /// 构造精密工程读数徽章
    public init(
        label: String,
        value: String,
        accentColor: Color,
        palette: PolyThemePalette
    ) {
        self.label = label
        self.value = value
        self.accentColor = accentColor
        self.palette = palette
    }

    /// 渲染紧凑单格读数面板
    public var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.uppercased())
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundStyle(accentColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(palette.cardElevated.swiftUIColor)
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

/// 【职责说明】：渲染天文台专用的高精度连续参数滑块行，保证 `>= 44pt` 触控高度、纯英文标签与实时工程单位回显。
/// 【设计模式】：受控表单输入原子组件（Controlled Metrology Slider Row）。
/// 【设计原则】：遵循单一职责原则（SRP），将状态回写与物理求解触发显式分离，避免在 `View.body` 内执行隐式计算。
public struct ObservatoryPrecisionSliderRow: View {
    private let title: String
    private let formattedValue: String
    private let range: ClosedRange<Double>
    private let step: Double
    private let palette: PolyThemePalette
    @Binding private var value: Double
    private let onChanged: () -> Void

    /// 构造精密滑块行组件
    public init(
        title: String,
        formattedValue: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double = 0.01,
        palette: PolyThemePalette,
        onChanged: @escaping () -> Void
    ) {
        self.title = title
        self.formattedValue = formattedValue
        self._value = value
        self.range = range
        self.step = step
        self.palette = palette
        self.onChanged = onChanged
    }

    /// 渲染标签、等宽读数与 44pt 定制黄铜游标精调滑块
    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 8)
                Text(formattedValue)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .lineLimit(1)
            }
            GeometryReader { proxy in
                let trackWidth = max(1.0, proxy.size.width)
                let span = max(1e-9, range.upperBound - range.lowerBound)
                let clampedNorm = min(1.0, max(0.0, (value - range.lowerBound) / span))
                let thumbWidth: CGFloat = 14
                let usableWidth = max(1.0, trackWidth - thumbWidth)
                let thumbCenterX = thumbWidth * 0.5 + CGFloat(clampedNorm) * usableWidth

                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(palette.chassisVoid.swiftUIColor)
                        .frame(height: 8)
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1)
                        )

                    Capsule(style: .continuous)
                        .fill(palette.accentTourbillonBrass.swiftUIColor)
                        .frame(width: max(8, thumbCenterX), height: 6)
                        .padding(.leading, 1)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(palette.accentTourbillonBrass.swiftUIColor)
                        .frame(width: thumbWidth, height: 22)
                        .overlay(
                            Rectangle()
                                .fill(palette.onBrassInk.swiftUIColor)
                                .frame(width: 2, height: 12)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1)
                        )
                        .position(x: thumbCenterX, y: proxy.size.height * 0.5)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let normalized = min(1.0, max(0.0, Double((gesture.location.x - thumbWidth * 0.5) / usableWidth)))
                            let raw = range.lowerBound + normalized * span
                            let snapped: Double
                            if step > 0 {
                                let steps = ((raw - range.lowerBound) / step).rounded()
                                snapped = min(range.upperBound, max(range.lowerBound, range.lowerBound + steps * step))
                            } else {
                                snapped = min(range.upperBound, max(range.lowerBound, raw))
                            }
                            if abs(snapped - value) > 1e-12 {
                                value = snapped
                                onChanged()
                            }
                        }
                )
            }
            .frame(minHeight: 44, maxHeight: 44)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title)
            .accessibilityValue(formattedValue)
            .accessibilityAdjustableAction { direction in
                let delta = step > 0 ? step : (range.upperBound - range.lowerBound) * 0.05
                let updated: Double
                switch direction {
                case .increment:
                    updated = min(range.upperBound, value + delta)
                case .decrement:
                    updated = max(range.lowerBound, value - delta)
                @unknown default:
                    updated = value
                }
                if abs(updated - value) > 1e-12 {
                    value = updated
                    onChanged()
                }
            }
        }
    }
}

/// 【职责说明】：渲染科学天文台第 1 翼——24 种历史擒纵机构 RK4 极限环相图、宝玑 Phillips 过圈游丝、声学走时仪与 ISO 3159 COSC 认证工作台。
/// 【设计模式】：仪器面板组合视图（Horological Escapement & COSC Instrument Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），零 `View.body` 物理积分，所有绘图均直接消费 `ObservatorySessionViewModel` 缓存的确定性快照。
public struct ObservatoryHorologyEscapementWingView: View {
    @Environment(\.horizontalSizeClass) private var hSizeClass
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    /// 构造第 1 翼擒纵与天文台认证工作台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    private var usesCompactMetrics: Bool {
        isCompact || hSizeClass == .compact
    }

    /// 渲染历史擒纵目录条、相图/游丝双仪表与 COSC 校准控制区
    public var body: some View {
        let allEsc = HorologyEscapementHairspringAndCoscEngine.all24Escapements
        let activeEntry = allEsc[min(max(viewModel.selectedEscapementIndex, 0), max(0, allEsc.count - 1))]
        let snap = viewModel.escapementSnapshot
        let diag = viewModel.timegrapherDiagnostic

        VStack(alignment: .leading, spacing: usesCompactMetrics ? 10 : 14) {
            // 24 历史擒纵水平选择带（避免系统 List/Form）
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("HISTORICAL ESCAPEMENT ATLAS (24 TOPOLOGIES)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    Spacer()
                    Text("\(activeEntry.horologistInventor) · \(activeEntry.yearLabel)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(allEsc.enumerated()), id: \.element.id) { index, item in
                            let selected = (index == viewModel.selectedEscapementIndex)
                            Button {
                                viewModel.selectedEscapementIndex = index
                                viewModel.phillipsCompliance = item.recommendedPhillipsCompliance
                                viewModel.liftAngleDeg = item.nominalLiftAngleDeg
                                viewModel.impulseMicroJoules = item.typicalImpulseMicroJoules
                                viewModel.recomputeEscapementLab()
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.englishName)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                        .lineLimit(1)
                                    Text("\(item.nominalVibrationsPerHour) vph · \(item.yearLabel)")
                                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                                        .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor.opacity(0.85) : palette.inkSecondary.swiftUIColor)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(minHeight: 44)
                                .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text(activeEntry.tribologyAndIsochronismNotes)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
            .padding(usesCompactMetrics ? 10 : 12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // 顶部 4 格 ISO 3159 COSC 核心指标卡
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "ISO 3159 COSC",
                    value: snap.passesIso3159Chronometer ? "CERTIFIED PASS" : "OUT OF SPEC",
                    accentColor: snap.passesIso3159Chronometer
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentCopperHarmonic.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Combined Rate",
                    value: String(format: "%+.2f s/d", snap.combinedDailyRateSecPerDay),
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Steady Amplitude",
                    value: String(format: "%.1f deg", snap.steadyAmplitudeDeg),
                    accentColor: palette.inkPrimary.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Beat Error / Eff",
                    value: String(format: "%.2f ms · %.0f%%", snap.beatErrorMilliseconds, snap.mechanicalEfficiency * 100.0),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 相图 + 游丝螺旋双画布
            Group {
                if isCompact {
                    VStack(spacing: usesCompactMetrics ? 10 : 12) {
                        limitCyclePhasePortraitCard(snap: snap)
                        phillipsHairspringSpiralCard(snap: snap)
                    }
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        limitCyclePhasePortraitCard(snap: snap)
                        phillipsHairspringSpiralCard(snap: snap)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }

            // 声学走时仪三峰包络 + 纸带双轨迹
            acousticTimegrapherCard(diag: diag, snap: snap)

            // 实时调校滑块面板
            VStack(alignment: .leading, spacing: 6) {
                Text("CHRONOMETER REGULATION BENCH")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                ObservatoryPrecisionSliderRow(
                    title: "Phillips Terminal Curve Compliance",
                    formattedValue: String(format: "%.2f", viewModel.phillipsCompliance),
                    value: $viewModel.phillipsCompliance,
                    range: 0.0...1.0,
                    step: 0.01,
                    palette: palette
                ) {
                    viewModel.recomputeEscapementLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Escapement Lift Angle",
                    formattedValue: String(format: "%.1f deg", viewModel.liftAngleDeg),
                    value: $viewModel.liftAngleDeg,
                    range: 28.0...64.0,
                    step: 0.5,
                    palette: palette
                ) {
                    viewModel.recomputeEscapementLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Pallet Impulse Energy",
                    formattedValue: String(format: "%.2f uJ", viewModel.impulseMicroJoules),
                    value: $viewModel.impulseMicroJoules,
                    range: 0.8...8.0,
                    step: 0.1,
                    palette: palette
                ) {
                    viewModel.recomputeEscapementLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Balance Deflection Snapshot",
                    formattedValue: String(format: "%.0f deg", viewModel.balanceDeflectionDeg),
                    value: $viewModel.balanceDeflectionDeg,
                    range: -290.0...290.0,
                    step: 5.0,
                    palette: palette
                ) {
                    viewModel.recomputeEscapementLab()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func limitCyclePhasePortraitCard(snap: EscapementMetrologyAndSpiralSnapshot) -> some View {
        let ratePills: [String] = [
            String(format: "Airy %+.2f s/d", snap.airyRateSecPerDay),
            String(format: "Terminal %+.2f s/d", snap.terminalCurveRateSecPerDay),
            String(format: "Poise %+.2f s/d", snap.poiseGravityRateSecPerDay)
        ]

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("RK4 LIMIT-CYCLE PHASE PORTRAIT")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                Spacer()
                Text(String(format: "f0 %.2f Hz", snap.nominalFrequencyHz))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                var quarterGrid = Path()
                for fraction in [0.25, 0.75] as [CGFloat] {
                    let gx = size.width * fraction
                    quarterGrid.move(to: CGPoint(x: gx, y: 10))
                    quarterGrid.addLine(to: CGPoint(x: gx, y: size.height - 10))
                    let gy = size.height * fraction
                    quarterGrid.move(to: CGPoint(x: 10, y: gy))
                    quarterGrid.addLine(to: CGPoint(x: size.width - 10, y: gy))
                }
                context.stroke(
                    quarterGrid,
                    with: .color(palette.subtleGridLine.swiftUIColor.opacity(0.45)),
                    lineWidth: 0.75
                )

                var axes = Path()
                axes.move(to: CGPoint(x: 10, y: center.y))
                axes.addLine(to: CGPoint(x: size.width - 10, y: center.y))
                axes.move(to: CGPoint(x: center.x, y: 10))
                axes.addLine(to: CGPoint(x: center.x, y: size.height - 10))
                context.stroke(axes, with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 1)

                let count = min(snap.phaseThetaRad64.count, snap.phaseOmegaRadPerSec64.count)
                guard count > 2 else { return }
                let maxTheta = max(0.2, snap.phaseThetaRad64.map { abs($0) }.max() ?? 1.0)
                let maxOmega = max(0.5, snap.phaseOmegaRadPerSec64.map { abs($0) }.max() ?? 1.0)

                let axisLabelColor = palette.inkSecondary.swiftUIColor.opacity(0.88)
                let axisLabelFont = Font.system(size: 8.5, weight: .medium, design: .monospaced)
                context.draw(
                    Text(String(format: "+%.2f rad", maxTheta))
                        .font(axisLabelFont)
                        .foregroundColor(axisLabelColor),
                    at: CGPoint(x: size.width - 6, y: center.y - 3),
                    anchor: .bottomTrailing
                )
                context.draw(
                    Text(String(format: "-%.2f rad", maxTheta))
                        .font(axisLabelFont)
                        .foregroundColor(axisLabelColor),
                    at: CGPoint(x: 6, y: center.y - 3),
                    anchor: .bottomLeading
                )
                context.draw(
                    Text(String(format: "+%.0f s-1", maxOmega))
                        .font(axisLabelFont)
                        .foregroundColor(axisLabelColor),
                    at: CGPoint(x: center.x + 5, y: 12),
                    anchor: .leading
                )
                context.draw(
                    Text(String(format: "-%.0f s-1", maxOmega))
                        .font(axisLabelFont)
                        .foregroundColor(axisLabelColor),
                    at: CGPoint(x: center.x + 5, y: size.height - 12),
                    anchor: .leading
                )

                var orbitPoints: [CGPoint] = []
                orbitPoints.reserveCapacity(count)
                for i in 0..<count {
                    let nx = snap.phaseThetaRad64[i] / maxTheta
                    let ny = snap.phaseOmegaRadPerSec64[i] / maxOmega
                    orbitPoints.append(
                        CGPoint(
                            x: center.x + CGFloat(nx) * (size.width * 0.33),
                            y: center.y - CGFloat(ny) * (size.height * 0.33)
                        )
                    )
                }
                let orbit = smoothedPath(through: orbitPoints, closed: true)
                context.stroke(
                    orbit,
                    with: .color(palette.accentCeladonPhosphor.swiftUIColor),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                )
            }
            .frame(height: usesCompactMetrics ? 148 : 175)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            HorologyFlowLayout(horizontalSpacing: 6, verticalSpacing: 4) {
                ForEach(ratePills, id: \.self) { metric in
                    Text(metric)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 3)
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(usesCompactMetrics ? 10 : 12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func phillipsHairspringSpiralCard(snap: EscapementMetrologyAndSpiralSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("BREGUET-PHILLIPS OVERCOIL SPIRAL")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(String(format: "M %+.2f · V %.2f", snap.coscMeanDailyRateM, snap.coscMeanVariationV))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let radius = min(size.width, size.height) * 0.44
                let count = min(snap.hairspringSpiralX128.count, snap.hairspringSpiralY128.count)
                guard count > 2 else { return }

                var spiralPoints: [CGPoint] = []
                spiralPoints.reserveCapacity(count)
                for i in 0..<count {
                    spiralPoints.append(
                        CGPoint(
                            x: center.x + CGFloat(snap.hairspringSpiralX128[i]) * radius,
                            y: center.y - CGFloat(snap.hairspringSpiralY128[i]) * radius
                        )
                    )
                }
                let spiral = smoothedPath(through: spiralPoints, closed: false)
                context.stroke(
                    spiral,
                    with: .color(palette.accentTourbillonBrass.swiftUIColor),
                    style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)
                )

                let collet = CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)
                context.fill(Path(ellipseIn: collet), with: .color(palette.accentCopperHarmonic.swiftUIColor))
            }
            .frame(height: usesCompactMetrics ? 148 : 175)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(String(format: "COSC Thermal Coeff C: %+.3f s/d/C · Spec [-0.6, +0.6]", snap.coscThermalCoeffC))
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(usesCompactMetrics ? 10 : 12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func smoothedPath(through points: [CGPoint], closed: Bool) -> Path {
        var path = Path()
        let count = points.count
        guard count >= 2 else { return path }
        if count == 2 {
            path.move(to: points[0])
            path.addLine(to: points[1])
            return path
        }
        if closed {
            let startMid = CGPoint(
                x: (points[count - 1].x + points[0].x) * 0.5,
                y: (points[count - 1].y + points[0].y) * 0.5
            )
            path.move(to: startMid)
            for i in 0..<count {
                let next = points[(i + 1) % count]
                let mid = CGPoint(x: (points[i].x + next.x) * 0.5, y: (points[i].y + next.y) * 0.5)
                path.addQuadCurve(to: mid, control: points[i])
            }
            path.closeSubpath()
        } else {
            path.move(to: points[0])
            for i in 1..<(count - 1) {
                let mid = CGPoint(
                    x: (points[i].x + points[i + 1].x) * 0.5,
                    y: (points[i].y + points[i + 1].y) * 0.5
                )
                path.addQuadCurve(to: mid, control: points[i])
            }
            path.addLine(to: points[count - 1])
        }
        return path
    }

    private func acousticTimegrapherCard(
        diag: AcousticTimegrapherDiagnostic,
        snap: EscapementMetrologyAndSpiralSnapshot
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ACOUSTIC TIMEGRAPHER (UNLOCK · IMPULSE · DROP)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                Spacer()
                Text(String(format: "Tick %.1f ms · Lift %.2f ms", diag.nominalTickIntervalMs, diag.liftTransitDurationMs))
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                let samples = diag.triplePeakAcousticEnvelope96
                guard samples.count > 1 else { return }
                let maxVal = max(0.05, samples.max() ?? 1.0)
                var trace = Path()
                for (idx, val) in samples.enumerated() {
                    let x = CGFloat(idx) / CGFloat(samples.count - 1) * size.width
                    let y = size.height - CGFloat(val / maxVal) * (size.height * 0.85) - 6
                    if idx == 0 {
                        trace.move(to: CGPoint(x: x, y: y))
                    } else {
                        trace.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                context.stroke(trace, with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 1.8)
            }
            .frame(height: 84)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(
                String(
                    format: "Inferred Amplitude %.1f deg · Paper-Tape Drift %+.2f s/d · Escapement ID %@",
                    diag.acousticallyInferredAmplitudeDeg,
                    diag.dailyRateSecPerDay,
                    snap.escapementID
                )
            )
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// 【职责说明】：渲染科学天文台第 2 翼——Stern-Brocot 复合齿轮组综合、安提基特拉偏心变速曲线、拉格朗日双摆混沌与太阳系开普勒星历仪/三问报时台。
/// 【设计模式】：多物理天文钟表组合视图（Astronomical Orrery & Lyapunov Chaos Wing）。
/// 【设计原则】：遵循单一职责原则（SRP），所有曲线与行星坐标均来自缓存快照，触控元素全部满足 `>= 44×44pt`。
public struct ObservatoryAstronomyAndChaosWingView: View {
    @Bindable private var viewModel: ObservatorySessionViewModel
    private let palette: PolyThemePalette
    private let isCompact: Bool

    /// 构造第 2 翼天文星历与混沌工作台
    public init(
        viewModel: ObservatorySessionViewModel,
        palette: PolyThemePalette,
        isCompact: Bool
    ) {
        self.viewModel = viewModel
        self.palette = palette
        self.isCompact = isCompact
    }

    /// 渲染齿轮比综合、星历仪、安提基特拉变速曲线与三问报时敲击轴
    public var body: some View {
        let gear = viewModel.gearAndChaosSummary
        let planets = viewModel.solarSystemPlanets
        let repeater = viewModel.repeaterPlan

        VStack(alignment: .leading, spacing: 14) {
            // 顶部 4 格齿轮与混沌指标
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompact ? 2 : 4),
                spacing: 8
            ) {
                ObservatoryTelemetryBadge(
                    label: "Stern-Brocot Train",
                    value: "(\(gear.stage1WheelTeeth)/\(gear.stage1PinionLeaves))x(\(gear.stage2WheelTeeth)/\(gear.stage2PinionLeaves))",
                    accentColor: palette.accentTourbillonBrass.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Ratio Error",
                    value: String(format: "%.2f ppm", gear.relativeErrorPpm),
                    accentColor: palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Lyapunov Lambda",
                    value: String(format: "%.3f /s · %@", gear.maximalLyapunovExponentPerSec, gear.isChaoticRegime ? "CHAOS" : "REGULAR"),
                    accentColor: gear.isChaoticRegime
                        ? palette.accentCopperHarmonic.swiftUIColor
                        : palette.accentCeladonPhosphor.swiftUIColor,
                    palette: palette
                )
                ObservatoryTelemetryBadge(
                    label: "Foucault Precession",
                    value: String(format: "%.2f deg/h", gear.foucaultPrecessionDegPerHour),
                    accentColor: palette.accentCobaltGear.swiftUIColor,
                    palette: palette
                )
            }

            // 天文目标传动比快捷按钮组
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    gearPresetChip(title: "Synodic Month", ratio: 29.530589)
                    gearPresetChip(title: "Tropical Year", ratio: 365.24219)
                    gearPresetChip(title: "Golden Phi", ratio: 1.6180339)
                    gearPresetChip(title: "Venus 13:8", ratio: 1.625)
                    gearPresetChip(title: "Metonic 235:19", ratio: 12.368421)
                }
            }

            // 星历仪 + 安提基特拉变速曲线双画布
            Group {
                if isCompact {
                    VStack(spacing: 12) {
                        keplerianOrreryCanvasCard(planets: planets)
                        antikytheraVelocityCanvasCard(gear: gear)
                    }
                } else {
                    HStack(spacing: 12) {
                        keplerianOrreryCanvasCard(planets: planets)
                        antikytheraVelocityCanvasCard(gear: gear)
                    }
                }
            }

            // 三问报时与大自鸣时序图
            minuteRepeaterTimelineCard(repeater: repeater)

            // 混沌与星历参数滑块台
            VStack(alignment: .leading, spacing: 6) {
                Text("ANTIKYTHERA, CHAOS & ORRERY PARAMETERS")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

                ObservatoryPrecisionSliderRow(
                    title: "Antikythera Pin-Slot Eccentricity",
                    formattedValue: String(format: "%.3f", viewModel.antikytheraEccentricity),
                    value: $viewModel.antikytheraEccentricity,
                    range: 0.02...0.26,
                    step: 0.005,
                    palette: palette
                ) {
                    viewModel.recomputeAstronomyAndChaosLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Double-Pendulum Release Angle",
                    formattedValue: String(format: "%.0f deg", viewModel.doublePendulumAngleDeg),
                    value: $viewModel.doublePendulumAngleDeg,
                    range: 15.0...165.0,
                    step: 3.0,
                    palette: palette
                ) {
                    viewModel.recomputeAstronomyAndChaosLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Foucault Observatory Latitude",
                    formattedValue: String(format: "%+.1f deg", viewModel.foucaultLatitudeDeg),
                    value: $viewModel.foucaultLatitudeDeg,
                    range: -90.0...90.0,
                    step: 1.0,
                    palette: palette
                ) {
                    viewModel.recomputeAstronomyAndChaosLab()
                }

                ObservatoryPrecisionSliderRow(
                    title: "Ephemeris Epoch Offset (Days from J2000)",
                    formattedValue: String(format: "%.0f d", viewModel.daysSinceJ2000),
                    value: $viewModel.daysSinceJ2000,
                    range: 0.0...20000.0,
                    step: 30.0,
                    palette: palette
                ) {
                    viewModel.recomputeAstronomyAndChaosLab()
                }
            }
            .padding(12)
            .background(palette.panelSurface.swiftUIColor)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func gearPresetChip(title: String, ratio: Double) -> some View {
        let isSelected = abs(viewModel.targetGearRatio - ratio) < 0.002
        return Button {
            viewModel.targetGearRatio = ratio
            viewModel.recomputeAstronomyAndChaosLab()
        } label: {
            Text("\(title) · \(String(format: "%.4f", ratio))")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(isSelected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func keplerianOrreryCanvasCard(planets: [KeplerianPlanetEphemerisState]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("HELIOCENTRIC KEPLERIAN ORRERY (HARMONICES MUNDI)")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let maxR = min(size.width, size.height) * 0.44

                let sunRect = CGRect(x: center.x - 6, y: center.y - 6, width: 12, height: 12)
                context.fill(Path(ellipseIn: sunRect), with: .color(palette.accentCopperHarmonic.swiftUIColor))

                for (idx, planet) in planets.enumerated() {
                    let normR = maxR * CGFloat(idx + 1) / CGFloat(max(1, planets.count))
                    let orbitRect = CGRect(x: center.x - normR, y: center.y - normR, width: normR * 2, height: normR * 2)
                    context.stroke(Path(ellipseIn: orbitRect), with: .color(palette.subtleGridLine.swiftUIColor), lineWidth: 1)

                    let angle = planet.trueAnomalyRad
                    let px = center.x + CGFloat(cos(angle)) * normR
                    let py = center.y - CGFloat(sin(angle)) * normR
                    let dot = CGRect(x: px - 4, y: py - 4, width: 8, height: 8)
                    let dotColor = (idx % 2 == 0)
                        ? palette.accentCeladonPhosphor.swiftUIColor
                        : palette.accentTourbillonBrass.swiftUIColor
                    context.fill(Path(ellipseIn: dot), with: .color(dotColor))
                }
            }
            .frame(height: 185)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            if let earth = planets.first(where: { $0.planetName.contains("Earth") }) ?? planets.first {
                Text("\(earth.planetName): \(earth.kepler1619IntervalAnnotation) · Span \(String(format: "%.1f", earth.harmonicesMundiSpanCents)) cents")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func antikytheraVelocityCanvasCard(gear: PolyGearAndChaosSummaryC) -> some View {
        let curve: [Double] = withUnsafePointer(to: gear.antikytheraVelocityCurve) { ptr in
            ptr.withMemoryRebound(to: Double.self, capacity: 64) { buf in
                Array(UnsafeBufferPointer(start: buf, count: 64))
            }
        }
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ANTIKYTHERA PIN-SLOT VELOCITY")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                Spacer()
                Text(String(format: "Apsidal %.3f", gear.apsidalVelocityRatio))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            Canvas { context, size in
                guard curve.count > 1 else { return }
                let minV = curve.min() ?? 0.5
                let maxV = max(minV + 0.05, curve.max() ?? 1.5)
                var line = Path()
                for (idx, val) in curve.enumerated() {
                    let x = CGFloat(idx) / CGFloat(curve.count - 1) * size.width
                    let norm = (val - minV) / (maxV - minV)
                    let y = size.height - CGFloat(norm) * (size.height * 0.80) - 10
                    if idx == 0 {
                        line.move(to: CGPoint(x: x, y: y))
                    } else {
                        line.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                context.stroke(line, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 2)
            }
            .frame(height: 185)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(String(format: "Carrier Omega %.3f rad/s · Energy Drift %.3f%%", gear.carrierOmegaRadPerSec, gear.energyConservationDriftPercent))
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func minuteRepeaterTimelineCard(repeater: MinuteRepeaterStrikePlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("MINUTE REPEATER & GRANDE SONNERIE STRIKE PLAN")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                Spacer()
                Text(String(format: "%02d:%02d · %d Strikes · %.1fs", repeater.spokenHour1To12, repeater.spokenQuarters0To3 * 15 + repeater.spokenResidualMinutes0To14, repeater.strikeEvents.count, repeater.totalDurationSeconds))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(GrandeSonnerieChimeScheme.allCases) { scheme in
                        let selected = (scheme == viewModel.selectedRepeaterScheme)
                        Button {
                            viewModel.selectedRepeaterScheme = scheme
                            viewModel.recomputeAstronomyAndChaosLab()
                        } label: {
                            Text(scheme.rawValue)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(selected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                                .padding(.horizontal, 10)
                                .frame(minHeight: 44)
                                .background(selected ? palette.accentTourbillonBrass.swiftUIColor : palette.cardElevated.swiftUIColor)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Canvas { context, size in
                let total = max(0.5, repeater.totalDurationSeconds)
                for ev in repeater.strikeEvents {
                    let x = CGFloat(ev.timestampSeconds / total) * (size.width - 16) + 8
                    let barHeight: CGFloat = ev.mechanicalStage == "Hour" ? 42 : (ev.mechanicalStage == "Quarter" ? 30 : 20)
                    let rect = CGRect(x: x - 2, y: size.height - barHeight - 6, width: 4, height: barHeight)
                    let color: Color = ev.gongIndex == 0
                        ? palette.accentTourbillonBrass.swiftUIColor
                        : (ev.gongIndex == 1 ? palette.accentCeladonPhosphor.swiftUIColor : palette.accentCopperHarmonic.swiftUIColor)
                    context.fill(Path(rect), with: .color(color))
                }
            }
            .frame(height: 60)
            .background(palette.chassisVoid.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(12)
        .background(palette.panelSurface.swiftUIColor)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.bezelHairline.swiftUIColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
