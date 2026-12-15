import SwiftUI

/// 【职责说明】：在典藏馆机芯卡片左侧高精度渲染预计算的多腔陀飞轮或行星齿轮微型矢量几何徽章。
/// 【设计模式】：纯声明式矢量画布组件（Precomputed Horological Thumbnail Canvas）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零重数学运算铁律，直接缩放平移 `MechanismThumbnailSpec` 点集并应用双主题声部令牌。
public struct MechanismMicroPolygonBadgeCanvas: View {
    @Environment(\.polyThemeFactory) private var themeFactory

    /// 预计算的机芯多边形与欧几里得星腔几何快照
    public let spec: MechanismThumbnailSpec
    /// 当前卡片是否处于激活装载状态
    public let isActive: Bool

    /// 【业务意图】：使用预计算的轮廓点集构造微型机芯几何徽章视图。
    /// 【边界条件】：当 `spec.rings` 为空时安全绘制中央基准游标环。
    /// 【副作用说明】：纯 `Canvas` 矢量渲染。
    public init(spec: MechanismThumbnailSpec, isActive: Bool) {
        self.spec = spec
        self.isActive = isActive
    }

    /// 渲染带精密外圈刻度、多腔多边形轮廓与激活黄铜辉光的微型机械徽章
    public var body: some View {
        let factory = themeFactory
        let palette = factory.palette

        ZStack {
            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let radius = min(size.width, size.height) * 0.42

                let outerRingRect = CGRect(
                    x: center.x - radius,
                    y: center.y - radius,
                    width: radius * 2.0,
                    height: radius * 2.0
                )
                context.stroke(
                    Path(ellipseIn: outerRingRect),
                    with: .color(palette.bezelHairline.swiftUIColor),
                    lineWidth: 1.0
                )

                for ring in spec.rings {
                    guard ring.normalizedPoints.count >= 3 else { continue }
                    var path = Path()
                    for (idx, pt) in ring.normalizedPoints.enumerated() {
                        let mapped = CGPoint(
                            x: center.x + pt.x * radius,
                            y: center.y + pt.y * radius
                        )
                        if idx == 0 {
                            path.move(to: mapped)
                        } else {
                            path.addLine(to: mapped)
                        }
                    }
                    path.closeSubpath()

                    let ringColor = factory.accentToken(forRotorIndex: ring.colorSlotIndex).swiftUIColor
                    context.stroke(
                        path,
                        with: .color(ringColor.opacity(isActive ? 1.0 : 0.85)),
                        style: StrokeStyle(lineWidth: isActive ? 1.7 : 1.35, lineJoin: .round)
                    )
                }

                let pivotRect = CGRect(x: center.x - 2.5, y: center.y - 2.5, width: 5.0, height: 5.0)
                context.fill(
                    Path(ellipseIn: pivotRect),
                    with: .color(palette.accentTourbillonBrass.swiftUIColor)
                )
            }
            .frame(width: 56, height: 56)
            .horologicalChipSurface(isSelected: false, cornerRadius: 12)
            .phosphorGlow(
                accent: palette.accentTourbillonBrass,
                isIlluminated: isActive,
                cornerRadius: 12
            )
        }
        .accessibilityHidden(true)
    }
}
