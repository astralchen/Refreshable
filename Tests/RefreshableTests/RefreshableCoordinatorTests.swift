import Testing
import UIKit
@testable import Refreshable

@Suite("RefreshableCoordinator")
@MainActor
struct RefreshableCoordinatorTests {
    @Test("UIScrollView returns one stable coordinator")
    func stableAssociatedCoordinator() {
        let scrollView = UIScrollView()
        #expect(scrollView.refreshableCoordinator === scrollView.refreshableCoordinator)
    }

    @Test("未配置时查询和控制边缘不会创建协调器")
    func unconfiguredEdgesDoNotAllocateCoordinator() {
        let scrollView = UIScrollView()
        #expect(scrollView.refreshState(for: .top) == .idle)
        scrollView.beginRefreshing(for: .top)
        scrollView.endRefreshing(for: .top)
        scrollView.setRefreshableEnabled(false, for: .top)
        scrollView.markNoMoreData(for: .bottom)
        scrollView.resetNoMoreData(for: .bottom)
        scrollView.removeRefreshable(for: .top)
        #expect(scrollView.installedRefreshableCoordinator == nil)

        scrollView.setRefreshOperation(.refresh, for: .top) {}
        #expect(scrollView.installedRefreshableCoordinator != nil)
    }

    @Test("four edge sessions share one observation set")
    func fourEdgesShareObservationSet() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        let coordinator = scrollView.refreshableCoordinator

        for edge in RefreshableEdge.allCases {
            coordinator.setOperation(.refresh, for: edge, style: MockStyle()) {}
        }

        #expect(coordinator.installedSessionCount == 4)
        #expect(coordinator.observationStartCount == 1)
    }

    @Test("replacing an active edge restores its inset before installing the replacement")
    func replacementRestoresInset() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scrollView.contentInset.top = 20
        let firstStyle = MockStyle()
        let coordinator = scrollView.refreshableCoordinator
        let options = RefreshableOptions(animationDuration: 0, automaticallyEnds: false)

        coordinator.setOperation(
            .refresh,
            for: .top,
            style: firstStyle,
            options: options
        ) {}
        coordinator.beginOperation(for: .top)
        #expect(scrollView.contentInset.top == 74)

        coordinator.setOperation(
            .refresh,
            for: .top,
            style: MockStyle(),
            options: options
        ) {}

        #expect(scrollView.contentInset.top == 20)
        #expect(firstStyle.view.superview == nil)
        #expect(coordinator.state(for: .top) == .idle)
    }

    @Test("no-more-data is ignored by refresh operations")
    func refreshIgnoresNoMoreData() {
        let scrollView = UIScrollView()
        let coordinator = scrollView.refreshableCoordinator
        coordinator.setOperation(.refresh, for: .leading, style: MockStyle()) {}

        coordinator.markNoMoreData(for: .leading)

        #expect(coordinator.state(for: .leading) == .idle)
    }

    @Test("removing one edge leaves the other edge active")
    func removalIsEdgeIsolated() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        let coordinator = scrollView.refreshableCoordinator
        let options = RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        coordinator.setOperation(.refresh, for: .top, style: MockStyle(), options: options) {}
        coordinator.setOperation(.loadMore, for: .bottom, style: MockStyle(), options: options) {}

        coordinator.beginOperation(for: .top)
        coordinator.removeOperation(for: .bottom)

        #expect(coordinator.state(for: .top) == .active)
        #expect(coordinator.state(for: .bottom) == .idle)
        #expect(coordinator.installedSessionCount == 1)
    }

    @Test("UIScrollView API controls an operation by edge")
    func publicOperationControls() {
        let scrollView = UIScrollView()
        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}

        scrollView.setRefreshableEnabled(false, for: .top)
        scrollView.beginRefreshing(for: .top)
        #expect(scrollView.refreshState(for: .top) == .idle)

        scrollView.setRefreshableEnabled(true, for: .top)
        scrollView.beginRefreshing(for: .top)
        #expect(scrollView.refreshState(for: .top) == .active)

        scrollView.endRefreshing(for: .top)
    }

    @Test("顶部刷新与底部加载共存时同步 KVO 不会递归恢复 offset")
    func sharedObservationsDoNotRecursivelyRestoreOffset() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentSize = CGSize(width: 390, height: 1_688)
        let coordinator = scrollView.refreshableCoordinator
        let options = RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        coordinator.setOperation(.refresh, for: .top, style: MockStyle(extent: 44), options: options) {}
        coordinator.setOperation(.loadMore, for: .bottom, style: MockStyle(extent: 44), options: options) {}

        coordinator.beginOperation(for: .top)

        #expect(coordinator.state(for: .top) == .active)
        #expect(scrollView.contentInset.top == 44)
        #expect(scrollView.contentOffset.y == -44)

        // 普通滚动只应触发滚动输入；内容尺寸真正变化时才恢复 active 刷新边界。
        scrollView.contentOffset.y = 120
        #expect(scrollView.contentOffset.y == 120)
        scrollView.contentSize.height = 1_900
        #expect(scrollView.contentOffset.y == -44)

        coordinator.endOperation(for: .top)
        #expect(coordinator.state(for: .top) == .idle)
        #expect(scrollView.contentInset.top == 0)
        #expect(scrollView.contentOffset.y == 0)
    }
}
