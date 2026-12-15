import SwiftUI

/// 【职责说明】：为桌面 WidgetKit 小组件提供纯 SwiftUI Canvas 绘制的 Meeus 月相渐开线表盘与 Bresenham 欧几里得复节奏环形复杂功能视图。
/// 【设计模式】：轻量无状态复杂功能矢量渲染器（WidgetKit Complication Canvas Renderer）。
/// 【设计原则】：遵循单一职责原则（SRP），零重型计算、零中文 UI 泄漏，严格适配 WidgetKit 低内存预算。
public struct HorologyMoonphaseAndEuclideanRingView: View {
    private let snapshot: HorologyWidgetComplicationSnapshot
    private let brassColor: Color
    private let phosphorColor: Color
    private let dialInkColor: Color

    /// 构造桌面复杂功能表盘视图并注入预计算的 Meeus/Euclidean 快照
    public init(
        snapshot: HorologyWidgetComplicationSnapshot,
        brassColor: Color = Color(red: 0.85, green: 0.68, blue: 0.34),
        phosphorColor: Color = Color(red: 0.35, green: 0.88, blue: 0.72),
        dialInkColor: Color = Color(red: 0.92, green: 0.91, blue: 0.87)
    ) {
        self.snapshot = snapshot
        self.brassColor = brassColor
        self.phosphorColor = phosphorColor
        self.dialInkColor = dialInkColor
    }

    /// 渲染外圈欧几里得脉冲环与内盘月相渐开线扇窗
    public var body: some View {
        VStack(spacing: 6) {
            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let radius = min(size.width, size.height) * 0.44

                // 外圈刻痕轨道
                let outerRing = Path(ellipseIn: CGRect(
                    x: center.x - radius,
                    y: center.y - radius,
                    width: radius * 2.0,
                    height: radius * 2.0
                ))
                context.stroke(outerRing, with: .color(dialInkColor.opacity(0.24)), lineWidth: 1.2)

                // 绘制 Bresenham 欧几里得复节奏脉冲节点
                let steps = snapshot.euclideanStepMask
                if !steps.isEmpty {
                    for (idx, isOnset) in steps.enumerated() {
                        let angle = -Double.pi * 0.5 + (2.0 * Double.pi * Double(idx)) / Double(steps.count)
                        let pt = CGPoint(
                            x: center.x + CGFloat(cos(angle)) * radius,
                            y: center.y + CGFloat(sin(angle)) * radius
                        )
                        let dotR: CGFloat = isOnset ? 3.6 : 1.6
                        let dotRect = CGRect(x: pt.x - dotR, y: pt.y - dotR, width: dotR * 2.0, height: dotR * 2.0)
                        context.fill(
                            Path(ellipseIn: dotRect),
                            with: .color(isOnset ? phosphorColor : dialInkColor.opacity(0.35))
                        )
                    }
                }

                // 内盘 Meeus 月相圆盘与明暗界线
                let moonR = radius * 0.42
                let moonRect = CGRect(x: center.x - moonR, y: center.y - moonR, width: moonR * 2.0, height: moonR * 2.0)
                context.fill(Path(ellipseIn: moonRect), with: .color(brassColor.opacity(0.22)))
                context.stroke(Path(ellipseIn: moonRect), with: .color(brassColor), lineWidth: 1.4)

                let illum = CGFloat(min(1.0, max(0.0, snapshot.lunarIlluminationFraction)))
                let litWidth = max(2.0, moonR * 2.0 * illum)
                let litRect = CGRect(
                    x: center.x - moonR,
                    y: center.y - moonR,
                    width: litWidth,
                    height: moonR * 2.0
                )
                context.fill(Path(ellipseIn: litRect), with: .color(brassColor.opacity(0.88)))
            }
            .aspectRatio(1.0, contentMode: .fit)

            HStack(spacing: 4) {
                Text(snapshot.lunarPhaseTitle)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(brassColor)
                    .lineLimit(1)
                Spacer(minLength: 2)
                Text(snapshot.euclideanRatioLabel)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(phosphorColor)
            }
        }
    }
}
