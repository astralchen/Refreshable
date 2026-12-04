import UIKit

/// 刷新组件在交互和执行过程中的状态。
public enum RefreshState: Sendable, Equatable {
    /// 组件处于空闲状态，未显示任何刷新进度。
    case idle

    /// 用户正在拖动滚动视图，但尚未达到触发距离。
    ///
    /// 框架传入的关联值为拖动距离与触发距离的比值，大于 0 且小于 1。
    case pulling(CGFloat)

    /// 用户已经达到触发距离，松手后会开始刷新或加载更多。
    case triggered

    /// 刷新或加载更多操作已开始。
    ///
    /// 关闭自动结束时，控件会保持此状态，直到调用方结束操作或改变其状态。
    case active

    /// 组件正在收起。收起完成后进入 `.idle` 状态。
    case ending

    /// 加载更多操作已到达最后一页，暂停后续触发。
    case noMoreData

    /// 一个布尔值，指示状态是否为 `active`。
    public var isActive: Bool {
        self == .active
    }
}
