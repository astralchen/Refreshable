import UIKit

/// 更新刷新控件外观时使用的状态和拖动进度。
public struct RefreshableStyleContext: Sendable, Equatable {
    /// 控件本次更新所处的状态。
    public let state: RefreshState

    /// 拖动距离与触发距离的比值。
    ///
    /// 框架传入的值在到达触发距离时为 1，继续拖动时最大为 2。
    /// 在 `.active` 和 `.ending` 状态下为 1，在 `.idle` 和 `.noMoreData` 状态下为 0。
    public let pullProgress: CGFloat

    /// 创建指定状态和进度的渲染上下文，供样式预览或测试使用。
    ///
    /// - Parameters:
    ///   - state: 要呈现的操作状态。
    ///   - pullProgress: 要呈现的拖动进度，1 表示已达到触发距离。
    public init(state: RefreshState, pullProgress: CGFloat) {
        self.state = state
        self.pullProgress = pullProgress
    }
}

/// 管理单个刷新控件的视图，并根据状态更新其外观。
///
/// 框架在主线程调用渲染器。每次安装控件都使用一个独立的渲染器，
/// 其根视图和动画状态归该次安装所有。
@MainActor
public protocol RefreshableStyleRenderer: AnyObject {
    /// 框架安装和布局的根视图。在渲染器的生命周期内返回同一实例。
    var view: UIView { get }

    /// 使用指定的状态和进度更新视图。
    ///
    /// 拖动期间，同一状态可能随进度变化多次传入。
    ///
    /// - Parameter context: 当前状态及用于绘制指示器的拖动进度。
    func render(_ context: RefreshableStyleContext)
}

/// 描述刷新控件的尺寸和布局，并为每次安装创建渲染器。
@MainActor
public protocol RefreshableStyle {
    /// 刷新视图沿滚动轴占用的尺寸，以点为单位。
    var extent: CGFloat { get }

    /// 触发操作所需的默认拖动距离，以点为单位。默认实现返回 `extent`。
    var defaultTriggerDistance: CGFloat { get }

    /// 未指定间距时使用的布局配置。默认实现返回各项间距均为零的配置。
    var defaultPlacement: RefreshablePlacement { get }

    /// 为一次安装创建渲染器。
    ///
    /// - Returns: 一个拥有独立根视图的新渲染器。相同样式可同时用于多个边缘。
    func makeRenderer() -> any RefreshableStyleRenderer
}

public extension RefreshableStyle {
    /// 使用控件沿滚动轴的尺寸作为默认触发距离。
    var defaultTriggerDistance: CGFloat { extent }

    /// 使用各项间距均为零的默认布局。
    var defaultPlacement: RefreshablePlacement { RefreshablePlacement() }
}

/// 内部样式能力：声明无更多数据终态是否需要继续占用 content inset。
///
/// 未实现此能力的公开/自定义样式保持原有行为，默认继续展示终态区域。
@MainActor
protocol RefreshableNoMoreDataInsetProviding {
    var reservesInsetForNoMoreData: Bool { get }
}
