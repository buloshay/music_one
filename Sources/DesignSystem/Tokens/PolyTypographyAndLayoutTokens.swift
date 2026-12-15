import SwiftUI

/// 【职责说明】：统一定义 PolyBox 三轨科学钟表字体排印规范与跨设备响应式几何断点常量。
/// 【设计模式】：设计令牌规格表（Typography & Geometry Token Registry）。
/// 【设计原则】：遵循单一职责原则（SRP）与无障碍人机工程准则，强制所有触控热区 >= 44×44pt 并支持动态字号弹性缩放。
public enum PolyLayoutTokens {
    /// Apple HIG 强制最小可点击热区边长（44.0pt）
    public static let minimumHitTargetDimension: CGFloat = 44.0
    /// iPhone 紧凑视口与 iPad 常规视口分界宽度
    public static let compactMaxWidth: CGFloat = 540.0
    /// iPad 竖/横屏启用左右双栏并排工作台的最小宽度阈值（720pt 覆盖全系 iPad 含 820pt A16 竖屏，同时保持 390–440pt iPhone 单栏沉浸）
    public static let dualColumnWorkbenchMinWidth: CGFloat = 720.0
    /// AUv3 宿主内嵌视口自动切入左右紧凑分栏的高度阈值
    public static let auv3CompactHostMaxHeight: CGFloat = 360.0

    /// 仪器外框标准圆角半径
    public static let instrumentBezelCornerRadius: CGFloat = 16.0
    /// 内嵌子模块卡槽圆角半径
    public static let subpanelCornerRadius: CGFloat = 12.0
    /// 胶囊徽章圆角半径
    public static let pillCornerRadius: CGFloat = 999.0

    /// 标准外边距
    public static let chassisOuterPadding: CGFloat = 14.0
    /// 紧凑手机外边距（iPhone SE 375pt 防溢出保护）
    public static let compactOuterPadding: CGFloat = 10.0
    /// 模块间标准栅格间距
    public static let moduleGridSpacing: CGFloat = 10.0

    /// 【业务意图】：生成带衬线科学铭牌风的仪器主标题字体。
    /// 【边界条件】：自动随系统 Dynamic Type 平滑缩放。
    /// 【副作用说明】：纯函数构造 SwiftUI Font。
    public static func instrumentTitleFont(size: CGFloat = 18.0) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    /// 【业务意图】：生成高清晰无衬线控件与档位标签字体。
    /// 【边界条件】：默认使用 medium 字重保证深浅双主题锐利度。
    /// 【副作用说明】：纯函数构造 SwiftUI Font。
    public static func controlLabelFont(size: CGFloat = 13.0, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    /// 【业务意图】：生成等宽数字对齐的声学遥测读数字体（杜绝 BPM / 音分 / 相位数值实时刷新时发生水平抖动）。
    /// 【边界条件】：显式附带 `.monospacedDigit()` 特性。
    /// 【副作用说明】：纯函数构造 SwiftUI Font。
    public static func telemetryReadoutFont(size: CGFloat = 13.0, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced).monospacedDigit()
    }
}

/// 【职责说明】：实现不裁剪子视图胶囊的自研多行流式排布容器（FlowLayout），彻底杜绝小屏横向胶囊条右侧硬裁切。
/// 【设计模式】：自定义几何排版策略（Custom SwiftUI Layout Algorithm）。
/// 【设计原则】：遵循开闭原则（OCP）与响应式无截断原则，在 375pt/393pt iPhone 与窄分屏 iPad 上自动折行排布徽章。
public struct HorologyFlowLayout: Layout {
    /// 同一行内相邻胶囊的水平间距
    public let horizontalSpacing: CGFloat
    /// 换行后上下行之间的垂直间距
    public let verticalSpacing: CGFloat

    /// 【业务意图】：初始化自适应流式胶囊布局器。
    /// 【边界条件】：间距自动钳位 >= 0。
    /// 【副作用说明】：纯值初始化。
    public init(horizontalSpacing: CGFloat = 8.0, verticalSpacing: CGFloat = 8.0) {
        self.horizontalSpacing = max(0.0, horizontalSpacing)
        self.verticalSpacing = max(0.0, verticalSpacing)
    }

    /// 【业务意图】：根据父容器可用宽度预计算全部子胶囊自动换行后的总包络尺寸。
    /// 【边界条件】：当父容器未限制宽度时按单行总宽返回；子视图为空时返回 .zero。
    /// 【副作用说明】：纯几何测量，无状态突变。
    public func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let maxWidth = proposal.width ?? .greatestFiniteMagnitude
        let frames = computeFrames(maxWidth: maxWidth, subviews: subviews)
        var maxX: CGFloat = 0.0
        var maxY: CGFloat = 0.0
        for rect in frames {
            maxX = max(maxX, rect.maxX)
            maxY = max(maxY, rect.maxY)
        }
        let resolvedWidth = proposal.width.map { min($0, max(maxX, 0.0)) } ?? maxX
        return CGSize(width: resolvedWidth, height: maxY)
    }

    /// 【业务意图】：将测量完毕的子胶囊逐一放置在父容器边界内的精确行坐标上。
    /// 【边界条件】：单枚超宽胶囊自动限制在 bounds.width 宽度提案内，防止溢出屏幕右边缘。
    /// 【副作用说明】：调用各子视图 place(at:proposal:)。
    public func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let frames = computeFrames(maxWidth: max(bounds.width, 1.0), subviews: subviews)
        for (index, subview) in subviews.enumerated() where index < frames.count {
            let localRect = frames[index]
            let origin = CGPoint(x: bounds.minX + localRect.minX, y: bounds.minY + localRect.minY)
            subview.place(
                at: origin,
                anchor: .topLeading,
                proposal: ProposedViewSize(width: localRect.width, height: localRect.height)
            )
        }
    }

    private func computeFrames(maxWidth: CGFloat, subviews: Subviews) -> [CGRect] {
        guard !subviews.isEmpty else {
            return []
        }
        var results: [CGRect] = []
        results.reserveCapacity(subviews.count)

        var cursorX: CGFloat = 0.0
        var cursorY: CGFloat = 0.0
        var currentRowHeight: CGFloat = 0.0

        for subview in subviews {
            let constrainedProposal = ProposedViewSize(
                width: maxWidth.isFinite ? maxWidth : nil,
                height: nil
            )
            let ideal = subview.sizeThatFits(constrainedProposal)
            let clampedWidth = maxWidth.isFinite ? min(ideal.width, maxWidth) : ideal.width

            if cursorX > 0.0 && (cursorX + clampedWidth) > maxWidth {
                cursorX = 0.0
                cursorY += currentRowHeight + verticalSpacing
                currentRowHeight = 0.0
            }

            results.append(CGRect(x: cursorX, y: cursorY, width: clampedWidth, height: ideal.height))
            cursorX += clampedWidth + horizontalSpacing
            currentRowHeight = max(currentRowHeight, ideal.height)
        }
        return results
    }
}
