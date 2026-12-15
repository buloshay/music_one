import SwiftUI

/// 【职责说明】：渲染 360° 极坐标圆形玫瑰相位误差直方图（`CircularPhaseRoseCanvas`），直观呈现左右手 24 扇区抢拍/拖拍分布、圆统计平均合成矢量指针 $R \in [0, 1]$ 以及 `GapAudiation` 静音速度漂移率。
/// 【设计模式】：预计算极坐标玫瑰仪表画布（Precomputed 360° Polar Phase Rose Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零三角函数运算铁律，扇区外径严格锚定在安全内圆 `<= 0.37 * minSide`，彻底杜绝扇区溢出或四周标签碰撞。
public struct CircularPhaseRoseCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let telemetry: PolyrhythmPhaseTelemetryReport
    private let geometry: PrecomputedPolarRoseGeometry
    private let isMutedGapActive: Bool
    private let isCompact: Bool
    private let leftTargetPulses: Int
    private let rightTargetPulses: Int

    /// 预计算的常见拍比（2..9 等分）单位圆极坐标引导方向查找表（0° 朝上顺时针），确保 Canvas 零三角函数运算
    private static let precomputedDivisionUnitVectors: [Int: [CGVector]] = [
        2: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.0, dy: 1.0)
        ],
        3: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.8660254, dy: 0.5),
            CGVector(dx: -0.8660254, dy: 0.5)
        ],
        4: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 1.0, dy: 0.0),
            CGVector(dx: 0.0, dy: 1.0),
            CGVector(dx: -1.0, dy: 0.0)
        ],
        5: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.9510565, dy: -0.3090170),
            CGVector(dx: 0.5877853, dy: 0.8090170),
            CGVector(dx: -0.5877853, dy: 0.8090170),
            CGVector(dx: -0.9510565, dy: -0.3090170)
        ],
        6: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.8660254, dy: -0.5),
            CGVector(dx: 0.8660254, dy: 0.5),
            CGVector(dx: 0.0, dy: 1.0),
            CGVector(dx: -0.8660254, dy: 0.5),
            CGVector(dx: -0.8660254, dy: -0.5)
        ],
        7: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.7818315, dy: -0.6234898),
            CGVector(dx: 0.9749279, dy: 0.2225209),
            CGVector(dx: 0.4338837, dy: 0.9009689),
            CGVector(dx: -0.4338837, dy: 0.9009689),
            CGVector(dx: -0.9749279, dy: 0.2225209),
            CGVector(dx: -0.7818315, dy: -0.6234898)
        ],
        8: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.7071068, dy: -0.7071068),
            CGVector(dx: 1.0, dy: 0.0),
            CGVector(dx: 0.7071068, dy: 0.7071068),
            CGVector(dx: 0.0, dy: 1.0),
            CGVector(dx: -0.7071068, dy: 0.7071068),
            CGVector(dx: -1.0, dy: 0.0),
            CGVector(dx: -0.7071068, dy: -0.7071068)
        ],
        9: [
            CGVector(dx: 0.0, dy: -1.0),
            CGVector(dx: 0.6427876, dy: -0.7660444),
            CGVector(dx: 0.9848078, dy: -0.1736482),
            CGVector(dx: 0.8660254, dy: 0.5),
            CGVector(dx: 0.3420201, dy: 0.9396926),
            CGVector(dx: -0.3420201, dy: 0.9396926),
            CGVector(dx: -0.8660254, dy: 0.5),
            CGVector(dx: -0.9848078, dy: -0.1736482),
            CGVector(dx: -0.6427876, dy: -0.7660444)
        ]
    ]

    /// 【业务意图】：使用门面预计算完毕的相位统计报告与极坐标几何包构造 360° 玫瑰直方图。
    /// 【边界条件】：在紧凑视口下自动收缩至高信息密度 `134pt` 表盘高度，确保 iPhone 首屏全要素零折叠。
    /// 【副作用说明】：纯视图构造。
    public init(
        telemetry: PolyrhythmPhaseTelemetryReport,
        geometry: PrecomputedPolarRoseGeometry,
        isMutedGapActive: Bool,
        isCompact: Bool,
        leftTargetPulses: Int = 4,
        rightTargetPulses: Int = 3
    ) {
        self.telemetry = telemetry
        self.geometry = geometry
        self.isMutedGapActive = isMutedGapActive
        self.isCompact = isCompact
        self.leftTargetPulses = leftTargetPulses
        self.rightTargetPulses = rightTargetPulses
    }

    /// 渲染相位集中度与异步误差遥测铭牌及 24 扇区极坐标玫瑰分度盘
    public var body: some View {
        let palette = themeFactory.palette

        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Text(String(format: "R = %.3f", telemetry.combinedVectorStrengthR))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 3)
                    .accessibilityIdentifier("dojo.vectorStrengthReadout")

                Text(
                    String(
                        format: "L %+.1f / R %+.1f ms",
                        telemetry.leftMeanAsynchronyMs,
                        telemetry.rightMeanAsynchronyMs
                    )
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .semibold))
                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityIdentifier("dojo.asynchronyReadout")

                Spacer(minLength: 2)

                Text(
                    isMutedGapActive
                        ? "GAP MUTED"
                        : String(format: "DRIFT %+.1f%%", telemetry.gapTempoDriftPercent)
                )
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                .foregroundStyle(
                    isMutedGapActive
                        ? palette.accentCopperHarmonic.swiftUIColor
                        : palette.accentTourbillonBrass.swiftUIColor
                )
                .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 3)
                .accessibilityIdentifier("dojo.gapDriftReadout")
            }

            ZStack {
                Canvas { context, size in
                    drawPolarRoseReticleAndSectors(
                        context: &context,
                        size: size,
                        palette: palette
                    )
                }
                .allowsHitTesting(false)

                // 四周互不重叠的高对比象限边缘相位标签
                GeometryReader { proxy in
                    ForEach(Array(geometry.cardinalLabels.enumerated()), id: \.offset) { idx, item in
                        Text(item.text)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 8.8, weight: .bold))
                            .foregroundStyle(
                                idx == 0
                                    ? palette.accentCeladonPhosphor.swiftUIColor
                                    : palette.inkPrimary.swiftUIColor.opacity(0.84)
                            )
                            .position(
                                x: item.anchor.x * proxy.size.width,
                                y: item.anchor.y * proxy.size.height
                            )
                    }
                }
                .allowsHitTesting(false)
            }
            .frame(height: isCompact ? 134 : 188)
            .horologicalChipSurface(
                isSelected: true,
                activeFill: palette.chassisVoid,
                activeStroke: isMutedGapActive ? palette.accentCopperHarmonic : palette.bezelHairline,
                cornerRadius: 11
            )
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("dojo.circularPhaseRoseCanvas")
        }
        .horologicalBezel(
            isElevatedCard: false,
            cornerRadius: PolyLayoutTokens.instrumentBezelCornerRadius,
            innerPadding: isCompact ? 8 : 10
        )
    }

    private func drawPolarRoseReticleAndSectors(
        context: inout GraphicsContext,
        size: CGSize,
        palette: PolyThemePalette
    ) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        let maxRadius = min(size.width, size.height) * 0.31

        // 0. 绘制内凹仪表表盘底色衬底以在浅色日光主题与暗色夜光主题下同时提供明晰表盘边界
        let outerScopeRect = CGRect(x: center.x - maxRadius, y: center.y - maxRadius, width: maxRadius * 2.0, height: maxRadius * 2.0)
        context.fill(
            Path(ellipseIn: outerScopeRect),
            with: .color(palette.panelSurface.swiftUIColor.opacity(0.76))
        )

        // 1. 绘制 3 道高对比同心矢量集中度分度环 (R = 0.33, 0.66, 1.00)
        for ring in 1...3 {
            let r = maxRadius * (CGFloat(ring) / 3.0)
            let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2.0, height: r * 2.0)
            context.stroke(
                Path(ellipseIn: rect),
                with: .color(palette.inkPrimary.swiftUIColor.opacity(ring == 3 ? 0.58 : 0.30)),
                style: StrokeStyle(lineWidth: ring == 3 ? 1.5 : 0.95, dash: ring == 3 ? [] : [3, 3])
            )
        }

        // 2. 绘制预计算好的 12 条 30 度放射经线与外圈 12 时钟刻度游标
        for (idx, unitVec) in geometry.radialSpokeUnitVectors.enumerated() {
            var spoke = Path()
            spoke.move(to: center)
            spoke.addLine(
                to: CGPoint(
                    x: center.x + unitVec.dx * maxRadius,
                    y: center.y + unitVec.dy * maxRadius
                )
            )
            context.stroke(
                spoke,
                with: .color(palette.inkPrimary.swiftUIColor.opacity(0.24)),
                lineWidth: 0.85
            )

            let tickInner = (idx % 3 == 0) ? (maxRadius - 5.5) : (maxRadius - 3.5)
            var rimTick = Path()
            rimTick.move(to: CGPoint(x: center.x + unitVec.dx * tickInner, y: center.y + unitVec.dy * tickInner))
            rimTick.addLine(to: CGPoint(x: center.x + unitVec.dx * maxRadius, y: center.y + unitVec.dy * maxRadius))
            context.stroke(
                rimTick,
                with: .color(palette.inkPrimary.swiftUIColor.opacity(idx % 3 == 0 ? 0.68 : 0.42)),
                lineWidth: idx % 3 == 0 ? 1.35 : 0.9
            )
        }

        // 2.5 0 次敲击待机态：绘制目标复合拍比微光引导幅条、锁相目标容差扇区与参考节点
        if telemetry.totalTapCount == 0 {
            var lockWedge = Path()
            lockWedge.move(to: center)
            lockWedge.addArc(
                center: center,
                radius: maxRadius * 0.92,
                startAngle: .degrees(-105),
                endAngle: .degrees(-75),
                clockwise: false
            )
            lockWedge.closeSubpath()
            context.fill(lockWedge, with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.15)))

            let leftVectors = Self.precomputedDivisionUnitVectors[leftTargetPulses] ?? Self.precomputedDivisionUnitVectors[4] ?? []
            let rightVectors = Self.precomputedDivisionUnitVectors[rightTargetPulses] ?? Self.precomputedDivisionUnitVectors[3] ?? []

            for vec in leftVectors {
                let tip = CGPoint(x: center.x + vec.dx * maxRadius * 0.84, y: center.y + vec.dy * maxRadius * 0.84)
                var ray = Path()
                ray.move(to: center)
                ray.addLine(to: tip)
                context.stroke(
                    ray,
                    with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.54)),
                    style: StrokeStyle(lineWidth: 1.35, dash: [4, 3])
                )
                let dot = CGRect(x: tip.x - 2.6, y: tip.y - 2.6, width: 5.2, height: 5.2)
                context.fill(Path(ellipseIn: dot), with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.85)))
            }

            for vec in rightVectors {
                let tip = CGPoint(x: center.x + vec.dx * maxRadius * 0.66, y: center.y + vec.dy * maxRadius * 0.66)
                var ray = Path()
                ray.move(to: center)
                ray.addLine(to: tip)
                context.stroke(
                    ray,
                    with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.56)),
                    lineWidth: 1.25
                )
                let dot = CGRect(x: tip.x - 2.4, y: tip.y - 2.4, width: 4.8, height: 4.8)
                context.fill(Path(ellipseIn: dot), with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.88)))
            }
        }

        // 3. 绘制 24 扇区双层玫瑰花瓣（外层总频数青瓷色，内层左手锚点黄铜色，严格钳位 <= maxRadius）
        for sector in telemetry.roseSectors where sector.combinedCount > 0 {
            let outerR = maxRadius * CGFloat(min(max(sector.normalizedOuterRadius, 0.0), 1.0))
            var outerWedge = Path()
            outerWedge.move(to: center)
            outerWedge.addArc(
                center: center,
                radius: outerR,
                startAngle: .radians(sector.startScreenRadians),
                endAngle: .radians(sector.endScreenRadians),
                clockwise: false
            )
            outerWedge.closeSubpath()
            context.fill(outerWedge, with: .color(palette.accentCeladonPhosphor.swiftUIColor.opacity(0.42)))
            context.stroke(outerWedge, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 1.0)

            if sector.leftHandCount > 0 {
                let leftR = maxRadius * CGFloat(min(max(sector.normalizedLeftRadius, 0.0), 1.0))
                var innerWedge = Path()
                innerWedge.move(to: center)
                innerWedge.addArc(
                    center: center,
                    radius: leftR,
                    startAngle: .radians(sector.startScreenRadians),
                    endAngle: .radians(sector.endScreenRadians),
                    clockwise: false
                )
                innerWedge.closeSubpath()
                context.fill(innerWedge, with: .color(palette.accentTourbillonBrass.swiftUIColor.opacity(0.68)))
            }
        }

        // 4. 绘制 12 点钟准点锁相基准刻度针与圆统计平均合成矢量箭头 R（外延留出 >= 8pt 防与 0° LOCK 重叠）
        var zeroTick = Path()
        zeroTick.move(to: CGPoint(x: center.x, y: center.y - maxRadius - 2.0))
        zeroTick.addLine(to: CGPoint(x: center.x, y: center.y - maxRadius + 6.0))
        context.stroke(zeroTick, with: .color(palette.accentCeladonPhosphor.swiftUIColor), lineWidth: 2.2)

        if telemetry.totalTapCount > 0 {
            let tip = CGPoint(
                x: center.x + geometry.meanVectorTipOffset.dx * maxRadius,
                y: center.y + geometry.meanVectorTipOffset.dy * maxRadius
            )
            var vecLine = Path()
            vecLine.move(to: center)
            vecLine.addLine(to: tip)
            context.stroke(vecLine, with: .color(palette.accentCopperHarmonic.swiftUIColor), lineWidth: 2.2)

            let tipDot = CGRect(x: tip.x - 3.5, y: tip.y - 3.5, width: 7.0, height: 7.0)
            context.fill(Path(ellipseIn: tipDot), with: .color(palette.accentCopperHarmonic.swiftUIColor))
        }

        let hubRect = CGRect(x: center.x - 3.0, y: center.y - 3.0, width: 6.0, height: 6.0)
        context.fill(Path(ellipseIn: hubRect), with: .color(palette.inkPrimary.swiftUIColor))
    }
}
