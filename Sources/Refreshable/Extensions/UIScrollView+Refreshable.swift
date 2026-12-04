import ObjectiveC
import UIKit

private enum AssociatedKeys {
    nonisolated(unsafe) static let coordinator = malloc(1)!
}

/// 在滚动视图的各个边缘配置和控制刷新或加载更多操作。
///
/// 调用 `setRefreshOperation(_:for:style:options:action:)` 为边缘设置操作。
/// 对尚未配置的边缘调用控制方法不会安装控件，查询其状态时返回 `.idle`。
extension UIScrollView {
    @MainActor
    var installedRefreshableCoordinator: RefreshableCoordinator? {
        objc_getAssociatedObject(self, AssociatedKeys.coordinator) as? RefreshableCoordinator
    }

    @MainActor
    var refreshableCoordinator: RefreshableCoordinator {
        if let coordinator = installedRefreshableCoordinator {
            return coordinator
        }

        let coordinator = RefreshableCoordinator(scrollView: self)
        objc_setAssociatedObject(
            self,
            AssociatedKeys.coordinator,
            coordinator,
            .OBJC_ASSOCIATION_RETAIN_NONATOMIC
        )
        return coordinator
    }

    /// 为滚动视图的一个边缘设置刷新或加载更多操作。
    ///
    /// 每个边缘可以独立配置一个操作。在同一边缘再次调用此方法会取消旧任务，
    /// 移除旧控件，再安装新控件。配置完成后，用户可以通过滚动触发操作，
    /// 也可以调用 `beginRefreshing(for:)` 主动触发。
    ///
    /// - Parameters:
    ///   - operation: 刷新或加载更多操作。
    ///   - edge: 操作所在的语义边缘。
    ///   - style: 控件的样式。传入 `nil` 时，根据操作类型和边缘选择默认样式。
    ///   - options: 触发距离、展示方式和生命周期配置。
    ///   - action: 操作触发后执行的异步闭包。默认在闭包返回后收起控件。
    @MainActor
    public func setRefreshOperation(
        _ operation: RefreshableOperation,
        for edge: RefreshableEdge,
        style: (any RefreshableStyle)? = nil,
        options: RefreshableOptions = .init(),
        action: @escaping @Sendable () async -> Void
    ) {
        refreshableCoordinator.setOperation(
            operation,
            for: edge,
            style: style,
            options: options,
            action: action
        )
    }

    /// 返回指定边缘的当前状态。
    ///
    /// - Parameter edge: 要查询的边缘。
    /// - Returns: 已配置操作的状态。该边缘未配置操作时，返回 `.idle`。
    @MainActor
    public func refreshState(for edge: RefreshableEdge) -> RefreshState {
        installedRefreshableCoordinator?.state(for: edge) ?? .idle
    }

    /// 主动开始指定边缘的刷新或加载更多操作。
    ///
    /// 在操作正在执行、正在收起、已禁用或已标记为没有更多数据时，重复调用无效。
    ///
    /// - Parameter edge: 已配置操作的边缘。
    @MainActor
    public func beginRefreshing(for edge: RefreshableEdge) {
        installedRefreshableCoordinator?.beginOperation(for: edge)
    }

    /// 收起指定边缘的控件，结束本次刷新状态。
    ///
    /// 将 `automaticallyEnds` 设为 `false` 时，在内容更新完成后调用此方法。
    /// 已经运行的异步闭包可以继续执行。
    ///
    /// - Parameter edge: 要结束刷新的边缘。
    @MainActor
    public func endRefreshing(for edge: RefreshableEdge) {
        installedRefreshableCoordinator?.endOperation(for: edge)
    }

    /// 设置指定边缘的操作是否可以触发。
    ///
    /// 禁用正在执行的操作会取消其任务并收起控件。
    ///
    /// - Parameters:
    ///   - enabled: 传入 `true` 允许触发操作，传入 `false` 暂停触发。
    ///   - edge: 要设置的边缘。
    @MainActor
    public func setRefreshableEnabled(_ enabled: Bool, for edge: RefreshableEdge) {
        installedRefreshableCoordinator?.setEnabled(enabled, for: edge)
    }

    /// 将指定边缘的加载更多操作标记为没有更多数据。
    ///
    /// 确认没有更多内容可加载时调用此方法。该边缘进入 `.noMoreData` 状态，
    /// 直到调用 `resetNoMoreData(for:)` 或替换操作。此方法仅适用于 `.loadMore`。
    ///
    /// - Parameter edge: 已配置加载更多操作的边缘。
    @MainActor
    public func markNoMoreData(for edge: RefreshableEdge) {
        installedRefreshableCoordinator?.markNoMoreData(for: edge)
    }

    /// 让指定边缘的加载更多操作从 `.noMoreData` 返回 `.idle`。
    ///
    /// 数据源重新提供内容时调用此方法，以允许下一次加载。
    ///
    /// - Parameter edge: 要恢复加载的边缘。
    @MainActor
    public func resetNoMoreData(for edge: RefreshableEdge) {
        installedRefreshableCoordinator?.resetNoMoreData(for: edge)
    }

    /// 移除指定边缘的控件，取消关联任务，并恢复该控件占用的内容边距。
    ///
    /// - Parameter edge: 要移除操作的边缘。
    @MainActor
    public func removeRefreshable(for edge: RefreshableEdge) {
        installedRefreshableCoordinator?.removeOperation(for: edge)
    }
}
