import SwiftUI

/// 【职责说明】：提供多边形转子边数快速切换机械拨片组（支持 OFF 及 3/4/5/6/7/8/12 边即时啮合切换）。
/// 【设计模式】：离散机械选择拨片（Discrete Horological Paddle Selector）。
/// 【设计原则】：遵循单一职责原则（SRP）与触控无障碍标准，每枚拨片严格满足 >= 44×44pt 触控面积与 WCAG AA 反差色。
public struct PolygonRotorPaddles: View {
    @Environment(\.polyThemeFactory) private var themeFactory

    /// 当前聚焦的转子索引（0..4，用于匹配对应声部强调色）
    public let rotorIndex: Int
    /// 可供切换的边数选项列表（0 代表关闭该转子 OFF）
    public let sideChoices: [Int]
    /// 当前选中的边数绑定值
    @Binding private var selectedSides: Int
    /// 选择变更提交回调（传入旧边数与新边数以入栈 Undo 命令）
    public let onSelectSides: ((Int, Int) -> Void)?
    /// 是否将全部拨片等宽均匀铺满单行（消除紧凑手机末位按钮折行孤儿项）
    public let distributeEvenly: Bool

    /// 【业务意图】：构造指定转子声部的多边形边数机械拨片条。
    /// 【边界条件】：默认提供 [0, 3, 4, 5, 6, 8] 经典欧几里得与陀飞轮复合边数集。
    /// 【副作用说明】：点击拨片时更新绑定值并触发命令提交回调。
    public init(
        rotorIndex: Int,
        selectedSides: Binding<Int>,
        sideChoices: [Int] = [0, 3, 4, 5, 6, 8],
        distributeEvenly: Bool = false,
        onSelectSides: ((Int, Int) -> Void)? = nil
    ) {
        self.rotorIndex = rotorIndex
        self._selectedSides = selectedSides
        self.sideChoices = sideChoices.isEmpty ? [0, 3, 4, 5, 6, 8] : sideChoices
        self.distributeEvenly = distributeEvenly
        self.onSelectSides = onSelectSides
    }

    /// 【业务意图】：以自动换行流式或等宽单行铺满布局渲染全部可选多边形边数机械拨片。
    /// 【边界条件】：每枚拨片均满足 >= 44×44pt 触控面积与声部高对比度着色。
    /// 【副作用说明】：纯 SwiftUI 视图声明。
    public var body: some View {
        let palette = themeFactory.palette
        let rotorAccent = themeFactory.accentToken(forRotorIndex: rotorIndex)
        let onAccent = contrastInk(for: rotorAccent, palette: palette)

        if distributeEvenly {
            HStack(spacing: 5) {
                paddleButtons(palette: palette, rotorAccent: rotorAccent, onAccent: onAccent, fillWidth: true)
            }
        } else {
            HorologyFlowLayout(horizontalSpacing: 6, verticalSpacing: 6) {
                paddleButtons(palette: palette, rotorAccent: rotorAccent, onAccent: onAccent, fillWidth: false)
            }
        }
    }

    @ViewBuilder
    private func paddleButtons(
        palette: PolyThemePalette,
        rotorAccent: PolyRGBAColor,
        onAccent: PolyRGBAColor,
        fillWidth: Bool
    ) -> some View {
        ForEach(sideChoices, id: \.self) { choice in
            let isSelected = (selectedSides == choice)
            Button {
                let previous = selectedSides
                guard previous != choice else { return }
                selectedSides = choice
                onSelectSides?(previous, choice)
            } label: {
                Text(paddleTitle(for: choice))
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 12.5, weight: .semibold))
                    .foregroundStyle(
                        isSelected ? onAccent.swiftUIColor : palette.inkPrimary.swiftUIColor
                    )
                    .padding(.horizontal, fillWidth ? 6 : 12)
                    .frame(
                        minWidth: fillWidth ? nil : PolyLayoutTokens.minimumHitTargetDimension,
                        maxWidth: fillWidth ? .infinity : nil,
                        minHeight: PolyLayoutTokens.minimumHitTargetDimension
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isSelected ? rotorAccent.swiftUIColor : palette.cardElevated.swiftUIColor)
                    )
                    .phosphorGlow(accent: rotorAccent, isIlluminated: isSelected, cornerRadius: 10)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Rotor \(rotorIndex + 1) \(paddleAccessibilityName(for: choice))")
            .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        }
    }

    private func paddleTitle(for sides: Int) -> String {
        sides < 3 ? "OFF" : "\(sides)G"
    }

    private func paddleAccessibilityName(for sides: Int) -> String {
        sides < 3 ? "Disabled" : "\(sides)-sided polygon"
    }

    private func contrastInk(for accent: PolyRGBAColor, palette: PolyThemePalette) -> PolyRGBAColor {
        let norm = ((rotorIndex % 4) + 4) % 4
        switch norm {
        case 0: return palette.onBrassInk
        case 1: return palette.onCeladonInk
        case 2: return palette.onCopperInk
        default: return palette.onCobaltInk
        }
    }
}
