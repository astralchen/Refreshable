import UIKit

/// 刷新视图的展示方式。
public enum RefreshablePresentation: Sendable, Equatable {
    /// 将刷新视图放在滚动内容边缘，并在 action 执行期间通过 `contentInset` 保持可见。
    case contentInset

    /// 将刷新视图叠放在滚动内容上，位置由 `overlayAnchor` 指定。
    ///
    /// 使用浮层时，滚动视图保留现有的 `contentInset`。
    ///
    /// - Parameters:
    ///   - spacing: 浮层与锚定边缘之间的间距，以点为单位。默认值为 12。
    ///   - locksContentOffset: 用户在边界拖动时是否固定内容偏移。默认值为 `false`。
    case overlay(spacing: CGFloat = 12, locksContentOffset: Bool = false)
}

/// 浮层刷新视图的锚定方式。
public enum RefreshableOverlayAnchor: Sendable, Equatable {
    /// 固定在滚动视图当前可见区域的边缘内侧。
    case viewport

    /// 跟随滚动内容边界，显示在内容起始或结束边缘外侧。
    case contentBoundary
}

extension RefreshablePresentation {
    var usesContentInset: Bool {
        switch self {
        case .contentInset:
            true
        case .overlay:
            false
        }
    }

    var locksContentOffset: Bool {
        switch self {
        case .contentInset:
            false
        case .overlay(_, let locksContentOffset):
            locksContentOffset
        }
    }
}

/// 控制刷新样式视觉视图在组件布局区域内的位置。
public struct RefreshablePlacement: Sendable, Equatable {
    /// 刷新轴方向上，视觉控件与内容边缘之间的间距。
    public var contentSpacing: CGFloat

    /// 刷新轴方向上，视觉控件与可见外侧边缘之间的间距。
    public var outerSpacing: CGFloat

    /// 垂直于刷新方向的对称边距。
    public var crossAxisInset: CGFloat

    /// 创建刷新样式视觉视图的位置配置。
    ///
    /// - Parameters:
    ///   - contentSpacing: 刷新轴方向上，视觉控件与内容边缘之间的间距。
    ///   - outerSpacing: 刷新轴方向上，视觉控件与可见外侧边缘之间的间距。
    ///   - crossAxisInset: 垂直于刷新方向的对称边距。
    public init(contentSpacing: CGFloat = 0, outerSpacing: CGFloat = 0, crossAxisInset: CGFloat = 0) {
        self.contentSpacing = contentSpacing
        self.outerSpacing = outerSpacing
        self.crossAxisInset = crossAxisInset
    }
}

/// 默认刷新控件在各状态下显示的文本及其无障碍标签。
///
/// 将此配置赋给 `RefreshableOptions.textConfiguration` 可启用状态文本。
/// 各状态只显示调用方提供的非空文本。VoiceOver 可单独配置，也可朗读该状态的可见文本。
public struct RefreshableTextConfiguration: Sendable, Equatable {
    /// 操作空闲时的文本。
    public var idle: String?

    /// 用户拖动但尚未达到触发距离时的文本。
    public var pulling: String?

    /// 已达到触发距离，等待用户松手时的文本。
    public var triggered: String?

    /// 操作正在执行时的文本。
    public var active: String?

    /// 控件收起时的文本。
    public var ending: String?

    /// 没有更多内容可加载时的文本。
    public var noMoreData: String?

    /// 辅助功能用于标识控件的标签。
    public var accessibilityLabel: String?

    /// 空闲状态的朗读文案，省略时朗读该状态的可见文案。
    public var idleAccessibilityValue: String?

    /// 拖动状态的朗读文案，省略时朗读该状态的可见文案。
    public var pullingAccessibilityValue: String?

    /// 等待松手状态的朗读文案，省略时朗读该状态的可见文案。
    public var triggeredAccessibilityValue: String?

    /// 执行中状态的朗读文案，省略时朗读该状态的可见文案。
    public var activeAccessibilityValue: String?

    /// 收起状态的朗读文案，省略时朗读该状态的可见文案。
    public var endingAccessibilityValue: String?

    /// 没有更多数据状态的朗读文案，省略时朗读该状态的可见文案。
    public var noMoreDataAccessibilityValue: String?

    /// 创建默认控件的文本配置。
    ///
    /// - Parameters:
    ///   - idle: 操作空闲时的文本。
    ///   - pulling: 用户拖动但尚未达到触发距离时的文本。
    ///   - triggered: 已达到触发距离，等待用户松手时的文本。
    ///   - active: 操作正在执行时的文本。
    ///   - ending: 控件收起时的文本。
    ///   - noMoreData: 没有更多内容可加载时的文本。
    ///   - accessibilityLabel: 辅助功能用于标识控件的标签。
    public init(
        idle: String? = nil,
        pulling: String? = nil,
        triggered: String? = nil,
        active: String? = nil,
        ending: String? = nil,
        noMoreData: String? = nil,
        accessibilityLabel: String? = nil,
        idleAccessibilityValue: String? = nil,
        pullingAccessibilityValue: String? = nil,
        triggeredAccessibilityValue: String? = nil,
        activeAccessibilityValue: String? = nil,
        endingAccessibilityValue: String? = nil,
        noMoreDataAccessibilityValue: String? = nil
    ) {
        self.idle = idle
        self.pulling = pulling
        self.triggered = triggered
        self.active = active
        self.ending = ending
        self.noMoreData = noMoreData
        self.accessibilityLabel = accessibilityLabel
        self.idleAccessibilityValue = idleAccessibilityValue
        self.pullingAccessibilityValue = pullingAccessibilityValue
        self.triggeredAccessibilityValue = triggeredAccessibilityValue
        self.activeAccessibilityValue = activeAccessibilityValue
        self.endingAccessibilityValue = endingAccessibilityValue
        self.noMoreDataAccessibilityValue = noMoreDataAccessibilityValue
    }
}

/// 一组用于配置刷新和加载更多行为的选项。
public struct RefreshableOptions: Sendable {
    /// 自动触发刷新或加载更多的边缘距离配置。
    public enum AutomaticTriggerDistance: Sendable, Equatable {
        /// 使用组件的内置自动触发策略。
        ///
        /// 底部的加载更多操作在滚动到达底部时触发。其他边缘或操作默认通过拖动触发。
        case `default`

        /// 在距离边缘小于或等于指定点数时触发。
        ///
        /// 距离为零表示到达边缘时触发。负数和非有限值会关闭自动触发。
        case distance(CGFloat)
    }

    /// 触发操作所需的拖动距离，以点为单位。
    ///
    /// 默认值为 `nil`，表示使用样式的 `defaultTriggerDistance`。
    /// 进入刷新中后，`contentInset` 保持的可见范围由样式的 `extent`、
    /// `placement.outerSpacing` 和 `placement.contentSpacing` 决定。
    public var triggerDistance: CGFloat?

    /// 展开和恢复内容边距的动画时长，以秒为单位。默认值为 0.25，设为零可立即完成。
    public var animationDuration: TimeInterval

    /// 一个布尔值，指示刷新动作结束后是否自动收起刷新组件。
    ///
    /// 默认值为 `true`。如果设置为 `false`，需要在 `action` 完成后手动调用
    /// `endRefreshing(for:)`。
    public var automaticallyEnds: Bool

    /// 一个布尔值，指示内容未填满当前滚动轴时是否仍允许触发加载更多。
    ///
    /// 默认值为 `false`。此选项控制短内容列表的滚动触发，仅适用于 `.loadMore`。
    public var allowsLoadMoreWhenContentFits: Bool

    /// 自动触发刷新或加载更多的边缘距离。
    ///
    /// 默认值为 `.default`，表示使用组件内置自动触发策略。传入 `0` 时滚动到对应边缘自动开始刷新
    /// 或加载更多；传入正值时会在距离对应边缘小于等于该距离时提前触发；传入 `nil` 时关闭自动触发。
    public var automaticTriggerDistance: AutomaticTriggerDistance?

    /// 控件周围的间距。默认值为 `nil`，表示使用样式的 `defaultPlacement`。
    public var placement: RefreshablePlacement?

    /// 刷新视图的展示方式。
    ///
    /// 默认值为 `.contentInset`。使用 `.overlay` 时，`overlayAnchor` 决定刷新视图
    /// 锚定在可见区域还是内容边界，`locksContentOffset` 决定边界拖动时是否固定内容偏移。
    public var presentation: RefreshablePresentation

    /// 浮层刷新视图的锚定方式。
    ///
    /// 仅在 `presentation` 为 `.overlay` 时生效。默认值为 `.viewport`，保持浮在当前可见区域
    /// 边缘的行为；设置为 `.contentBoundary` 时，刷新视图跟随内容边界，适合只在上拉越界拖拽
    /// 时显示在最后一屏之后。
    public var overlayAnchor: RefreshableOverlayAnchor

    /// 默认控件的状态文本配置。默认值为 `nil`，此时只显示指示器。
    public var textConfiguration: RefreshableTextConfiguration?

    /// 状态变化时在主线程调用的闭包。
    ///
    /// 拖动进度变化也会产生新的 `.pulling` 状态。安装控件时的首次 `.idle` 渲染不会触发此闭包。
    public var onStateChange: (@MainActor @Sendable (RefreshState) -> Void)?

    /// 创建一组刷新行为配置。
    ///
    /// - Parameters:
    ///   - triggerDistance: 触发操作所需的拖动距离，以点为单位。传入 `nil` 时使用样式的 `defaultTriggerDistance`。
    ///   - animationDuration: 展开和恢复 `contentInset` 时使用的动画时长。
    ///   - automaticallyEnds: 刷新动作结束后是否自动收起刷新组件。
    ///   - allowsLoadMoreWhenContentFits: 内容未填满当前滚动轴时是否仍允许触发加载更多。
    ///   - automaticTriggerDistance: 自动触发刷新或加载更多的边缘距离。默认 `.default`，传入 `nil` 时关闭自动触发。
    ///   - placement: 样式视觉视图在组件宿主区域内的位置配置。
    ///   - presentation: 刷新视图的展示方式。
    ///   - overlayAnchor: 浮层刷新视图的锚定方式。
    ///   - textConfiguration: 刷新组件各状态的可选文本配置。
    ///   - onStateChange: 状态变化时在主线程调用的闭包。
    public init(
        triggerDistance: CGFloat? = nil,
        animationDuration: TimeInterval = 0.25,
        automaticallyEnds: Bool = true,
        allowsLoadMoreWhenContentFits: Bool = false,
        automaticTriggerDistance: AutomaticTriggerDistance? = .default,
        placement: RefreshablePlacement? = nil,
        presentation: RefreshablePresentation = .contentInset,
        overlayAnchor: RefreshableOverlayAnchor = .viewport,
        textConfiguration: RefreshableTextConfiguration? = nil,
        onStateChange: (@MainActor @Sendable (RefreshState) -> Void)? = nil
    ) {
        self.triggerDistance = triggerDistance
        self.animationDuration = animationDuration
        self.automaticallyEnds = automaticallyEnds
        self.allowsLoadMoreWhenContentFits = allowsLoadMoreWhenContentFits
        self.automaticTriggerDistance = automaticTriggerDistance
        self.placement = placement
        self.presentation = presentation
        self.overlayAnchor = overlayAnchor
        self.textConfiguration = textConfiguration
        self.onStateChange = onStateChange
    }
}

extension RefreshableOptions.AutomaticTriggerDistance: ExpressibleByIntegerLiteral {
    /// 从表示点数的整数字面量创建边缘触发距离。
    public init(integerLiteral value: Int) {
        self = .distance(CGFloat(value))
    }
}

extension RefreshableOptions.AutomaticTriggerDistance: ExpressibleByFloatLiteral {
    /// 从表示点数的浮点数字面量创建边缘触发距离。
    public init(floatLiteral value: Double) {
        self = .distance(CGFloat(value))
    }
}
