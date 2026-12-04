import Testing
@testable import Refreshable
import UIKit

@Suite("EdgeRefreshComponent")
@MainActor
struct EdgeRefreshComponentTests {

    @Test("在 LTR 下为 leading 设置刷新操作会将控件安装到左侧")
    func leadingRefreshInstallsOnLeftInLTR() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1000, height: 480)
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: style,
            options: RefreshableOptions(animationDuration: 0)
        ) {}

        let component = scrollView.refreshableCoordinator.component(for: .leading)
        let hostView = try #require(style.view.superview)
        #expect(component?.edge == .leading)
        #expect(component?.role == .refresh)
        #expect(hostView !== scrollView)
        #expect(hostView.superview === scrollView)
        #expect(hostView.frame == CGRect(x: -44, y: 0, width: 320, height: 480))
        #expect(hostView.autoresizingMask == [.flexibleWidth, .flexibleHeight])
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 44, height: 480))
    }

    @Test("beginRefreshing(edge: .leading) 只调整 left inset 和 x offset")
    func beginLeadingRefreshUsesHorizontalAxis() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentInset = UIEdgeInsets(top: 20, left: 6, bottom: 12, right: 8)
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: style,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}
        scrollView.beginRefreshing(for: .leading)

        #expect(scrollView.refreshState(for: .leading) == .active)
        #expect(scrollView.contentInset.top == 20)
        #expect(scrollView.contentInset.left == 50)
        #expect(scrollView.contentInset.bottom == 12)
        #expect(scrollView.contentInset.right == 8)
        #expect(scrollView.contentOffset.x == -50)
    }

    @Test("onLoadMore(edge: .trailing) 使用 right inset 并支持 noMoreData")
    func trailingLoadMoreUsesRightInsetAndNoMoreData() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1000, height: 480)
        scrollView.contentInset.right = 10
        scrollView.contentOffset.x = 1000 - 320 + 10
        let style = MockStyle(extent: 48)
        let expectedOffsetX = CGFloat(1000 - 320 + 10 + 48)

        scrollView.setRefreshOperation(
            .loadMore,
            for: .trailing,
            style: style,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}
        scrollView.beginRefreshing(for: .trailing)

        #expect(scrollView.refreshState(for: .trailing) == .active)
        #expect(scrollView.contentInset.right == 58)
        #expect(scrollView.contentOffset.x == expectedOffsetX)

        scrollView.markNoMoreData(for: .trailing)

        #expect(scrollView.contentInset.right == 58)
        #expect(scrollView.refreshState(for: .trailing) == .noMoreData)

        scrollView.resetNoMoreData(for: .trailing)

        #expect(scrollView.contentInset.right == 10)
        #expect(scrollView.refreshState(for: .trailing) == .idle)
    }

    @Test("bottom loadMore 露出位置避开自动安全区 inset")
    func bottomLoadMoreRevealOffsetIncludesAdjustedInset() {
        let scrollView = AdjustedInsetScrollView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scrollView.contentSize = CGSize(width: 375, height: 2000)
        scrollView.contentInset.bottom = 12
        scrollView.automaticInsetAdjustment.bottom = 83
        scrollView.contentOffset.y = 2000 - 667 + 12 + 83
        let style = MockStyle(extent: 54)
        let expectedOffsetY = CGFloat(2000 - 667 + 12 + 83 + 54)

        scrollView.setRefreshOperation(
            .loadMore,
            for: .bottom,
            style: style,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}

        scrollView.beginRefreshing(for: .bottom)

        #expect(scrollView.contentInset.bottom == 66)
        #expect(scrollView.contentOffset.y == expectedOffsetY)
    }

    @Test("停在 adjusted bottom 边界时不误判为上拉加载")
    func adjustedBottomBoundaryDoesNotStartPulling() {
        let scrollView = AdjustedInsetScrollView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scrollView.contentSize = CGSize(width: 375, height: 2000)
        scrollView.contentInset.bottom = 12
        scrollView.automaticInsetAdjustment.bottom = 83
        scrollView.contentOffset.y = 2000 - 667 + 12 + 83
        scrollView.isDraggingOverride = true

        scrollView.setRefreshOperation(
            .loadMore,
            for: .bottom,
            style: MockStyle(extent: 54),
            options: RefreshableOptions(
                animationDuration: 0,
                automaticallyEnds: false,
                automaticTriggerDistance: nil
            )
        ) {}

        scrollView.refreshableCoordinator.component(for: .bottom)?.scrollViewDidScroll(contentOffset: scrollView.contentOffset)

        #expect(scrollView.refreshState(for: .bottom) == .idle)
    }

    @Test("横向 edge 控件使用完整可见宽度以支持横屏布局")
    func horizontalEdgeFrameUsesViewportWidth() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        let leadingStyle = MockStyle(extent: 54)
        let trailingStyle = MockStyle(extent: 54)

        scrollView.setRefreshOperation(.refresh, for: .leading, style: leadingStyle) {}
        scrollView.setRefreshOperation(.loadMore, for: .trailing, style: trailingStyle) {}

        let leadingHost = try #require(leadingStyle.view.superview)
        let trailingHost = try #require(trailingStyle.view.superview)

        #expect(leadingHost.frame == CGRect(x: -54, y: 0, width: 844, height: 390))
        #expect(trailingHost.frame == CGRect(x: 810, y: 0, width: 844, height: 390))
        #expect(leadingStyle.view.frame == CGRect(x: 0, y: 0, width: 54, height: 390))
        #expect(trailingStyle.view.frame == CGRect(x: 790, y: 0, width: 54, height: 390))
    }

    @Test(
        "左右刷新控件在纵向滚动后仍居中于可见区域",
        arguments: [RefreshableEdge.leading, .trailing]
    )
    func horizontalIndicatorFollowsVerticalViewport(edge: RefreshableEdge) throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 900, height: 1_200)
        let style = MockStyle(extent: 72)

        scrollView.setRefreshOperation(.refresh, for: edge, style: style) {}
        scrollView.contentOffset = CGPoint(x: 0, y: 360)
        scrollView.refreshableCoordinator.component(for: edge)?.scrollViewDidScroll(contentOffset: scrollView.contentOffset)

        let hostView = try #require(style.view.superview)
        let indicatorCenter = style.view.convert(
            CGPoint(x: style.view.bounds.midX, y: style.view.bounds.midY),
            to: scrollView
        )

        #expect(hostView.frame.minY == scrollView.bounds.minY)
        #expect(abs(indicatorCenter.y - scrollView.bounds.midY) < 0.5)
    }

    @Test("横向 edge 在关闭自动 inset 调整时仍避开 safe area")
    func horizontalEdgeFrameUsesSafeAreaInsetsWhenAdjustmentIsDisabled() throws {
        let scrollView = SafeAreaInsetScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        scrollView.safeAreaInsetOverride = UIEdgeInsets(top: 0, left: 47, bottom: 0, right: 47)
        let leadingStyle = MockStyle(extent: 54)
        let trailingStyle = MockStyle(extent: 54)
        let preservedMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        leadingStyle.rendererLayoutMargins = preservedMargins
        trailingStyle.rendererLayoutMargins = preservedMargins

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: leadingStyle,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}
        scrollView.setRefreshOperation(
            .loadMore,
            for: .trailing,
            style: trailingStyle,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}

        let leadingHost = try #require(leadingStyle.view.superview)
        let trailingHost = try #require(trailingStyle.view.superview)

        #expect(leadingHost.frame == CGRect(x: -54, y: 0, width: 750, height: 390))
        #expect(trailingHost.frame == CGRect(x: 904, y: 0, width: 750, height: 390))
        #expect(leadingStyle.view.frame == CGRect(x: 0, y: 0, width: 54, height: 390))
        #expect(trailingStyle.view.frame == CGRect(x: 696, y: 0, width: 54, height: 390))
        #expect(leadingStyle.view.layoutMargins == preservedMargins)
        #expect(trailingStyle.view.layoutMargins == preservedMargins)

        scrollView.beginRefreshing(for: .leading)
        #expect(scrollView.contentInset.left == 54)
        #expect(scrollView.contentOffset.x == -101)

        scrollView.endRefreshing(for: .leading)
        scrollView.contentOffset.x = 1600 - 844 + 47
        scrollView.beginRefreshing(for: .trailing)
        #expect(scrollView.contentInset.right == 54)
        #expect(scrollView.contentOffset.x == 857)
    }

    @Test("宽横向 edge 在关闭自动 inset 调整时仍将视觉区域限制在 safe area")
    func wideHorizontalEdgeFrameUsesSafeAreaInsetsWhenAdjustmentIsDisabled() throws {
        let scrollView = SafeAreaInsetScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        scrollView.safeAreaInsetOverride = UIEdgeInsets(top: 0, left: 47, bottom: 0, right: 47)
        let leadingStyle = MockStyle(extent: 130)
        let trailingStyle = MockStyle(extent: 130)
        let preservedMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        leadingStyle.rendererLayoutMargins = preservedMargins
        trailingStyle.rendererLayoutMargins = preservedMargins

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: leadingStyle,
            options: RefreshableOptions(triggerDistance: 54, animationDuration: 0, automaticallyEnds: false)
        ) {}
        scrollView.setRefreshOperation(
            .loadMore,
            for: .trailing,
            style: trailingStyle,
            options: RefreshableOptions(triggerDistance: 54, animationDuration: 0, automaticallyEnds: false)
        ) {}

        let leadingHost = try #require(leadingStyle.view.superview)
        let trailingHost = try #require(trailingStyle.view.superview)

        #expect(leadingHost.frame == CGRect(x: -130, y: 0, width: 750, height: 390))
        #expect(trailingHost.frame == CGRect(x: 980, y: 0, width: 750, height: 390))
        #expect(leadingStyle.view.frame == CGRect(x: 0, y: 0, width: 130, height: 390))
        #expect(trailingStyle.view.frame == CGRect(x: 620, y: 0, width: 130, height: 390))
        #expect(leadingStyle.view.layoutMargins == preservedMargins)
        #expect(trailingStyle.view.layoutMargins == preservedMargins)

        scrollView.beginRefreshing(for: .leading)
        #expect(scrollView.contentInset.left == 130)
        #expect(scrollView.contentOffset.x == -177)

        scrollView.endRefreshing(for: .leading)
        scrollView.contentOffset.x = 1600 - 844 + 47
        scrollView.beginRefreshing(for: .trailing)
        #expect(scrollView.contentInset.right == 130)
        #expect(scrollView.contentOffset.x == 933)
    }

    @Test("leading refresh 使用 host view 且不改写 style margins")
    func leadingRefreshUsesHostViewAndPreservesStyleMargins() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        let style = MockStyle(extent: 54)
        let preservedMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
        style.rendererLayoutMargins = preservedMargins

        scrollView.setRefreshOperation(.refresh, for: .leading, style: style) {}

        let hostView = try #require(style.view.superview)
        #expect(hostView !== scrollView)
        #expect(hostView.superview === scrollView)
        #expect(hostView.frame == CGRect(x: -54, y: 0, width: 844, height: 390))
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 54, height: 390))
        #expect(style.view.layoutMargins == preservedMargins)
    }

    @Test("leading placement contentSpacing 在内容前保留间距")
    func leadingPlacementContentSpacingReservesGapBeforeContent() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        let style = MockStyle(extent: 54)
        let options = RefreshableOptions(
            animationDuration: 0,
            automaticallyEnds: false,
            placement: RefreshablePlacement(contentSpacing: 12)
        )

        scrollView.setRefreshOperation(.refresh, for: .leading, style: style, options: options) {}
        let hostView = try #require(style.view.superview)

        #expect(hostView.frame == CGRect(x: -66, y: 0, width: 844, height: 390))
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 54, height: 390))

        scrollView.beginRefreshing(for: .leading)

        #expect(scrollView.contentInset.left == 66)
        #expect(scrollView.contentOffset.x == -66)
    }

    @Test("leading placement outerSpacing 在外侧边缘保留间距")
    func leadingPlacementOuterSpacingOffsetsVisualFromVisibleEdge() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        let style = MockStyle(extent: 54)
        let options = RefreshableOptions(
            animationDuration: 0,
            automaticallyEnds: false,
            placement: RefreshablePlacement(outerSpacing: 12)
        )

        scrollView.setRefreshOperation(.refresh, for: .leading, style: style, options: options) {}
        let hostView = try #require(style.view.superview)

        #expect(hostView.frame == CGRect(x: -66, y: 0, width: 844, height: 390))
        #expect(style.view.frame == CGRect(x: 12, y: 0, width: 54, height: 390))

        scrollView.beginRefreshing(for: .leading)

        #expect(scrollView.contentInset.left == 66)
        #expect(scrollView.contentOffset.x == -66)
    }

    @Test("trailing placement 同时保留内容间距和外侧边缘间距")
    func trailingPlacementSeparatesContentSpacingFromOuterSpacing() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        let style = MockStyle(extent: 54)
        let options = RefreshableOptions(
            animationDuration: 0,
            automaticallyEnds: false,
            placement: RefreshablePlacement(contentSpacing: 8, outerSpacing: 12)
        )

        scrollView.setRefreshOperation(.loadMore, for: .trailing, style: style, options: options) {}
        let hostView = try #require(style.view.superview)

        #expect(hostView.frame == CGRect(x: 830, y: 0, width: 844, height: 390))
        #expect(style.view.frame == CGRect(x: 778, y: 0, width: 54, height: 390))

        scrollView.contentOffset.x = 1600 - 844
        scrollView.beginRefreshing(for: .trailing)

        #expect(scrollView.contentInset.right == 74)
        #expect(scrollView.contentOffset.x == 830)
    }

    @Test("top placement crossAxisInset 只收缩视觉宽度")
    func topPlacementCrossAxisInsetShrinksVisualWidthOnly() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 320, height: 1200)
        let style = MockStyle(extent: 44)
        let options = RefreshableOptions(
            animationDuration: 0,
            automaticallyEnds: false,
            placement: RefreshablePlacement(contentSpacing: 12, crossAxisInset: 20)
        )

        scrollView.setRefreshOperation(.refresh, for: .top, style: style, options: options) {}
        let hostView = try #require(style.view.superview)

        #expect(hostView.frame == CGRect(x: 0, y: -56, width: 320, height: 56))
        #expect(style.view.frame == CGRect(x: 20, y: 0, width: 280, height: 44))

        scrollView.beginRefreshing(for: .top)

        #expect(scrollView.contentInset.top == 56)
        #expect(scrollView.contentOffset.y == -56)
    }

    @Test("顶部和底部控件在左右不对称的安全区内居中", arguments: [RefreshableEdge.top, .bottom])
    func verticalControlCentersInHorizontalSafeArea(edge: RefreshableEdge) {
        let scrollView = SafeAreaInsetScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 640, height: 1200)
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentOffset.x = 80
        let style = MockStyle(extent: 44)
        let presentations: [(RefreshablePresentation, RefreshableOverlayAnchor)] = [
            (.contentInset, .viewport), (.overlay(), .viewport), (.overlay(), .contentBoundary),
        ]

        for (presentation, anchor) in presentations {
            scrollView.safeAreaInsetOverride = UIEdgeInsets(top: 0, left: 44, bottom: 0, right: 0)
            let options = RefreshableOptions(
                placement: RefreshablePlacement(crossAxisInset: 8),
                presentation: presentation,
                overlayAnchor: anchor
            )
            scrollView.setRefreshOperation(edge == .top ? .refresh : .loadMore, for: edge, style: style, options: options) {}

            let frame = style.view.convert(style.view.bounds, to: scrollView)
            #expect(frame.minX == scrollView.bounds.minX + 52)
            #expect(frame.maxX == scrollView.bounds.maxX - 8)

            scrollView.safeAreaInsetOverride = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 44)
            style.view.superview?.setNeedsLayout()
            style.view.superview?.layoutIfNeeded()
            let mirroredFrame = style.view.convert(style.view.bounds, to: scrollView)
            #expect(mirroredFrame.minX == scrollView.bounds.minX + 8)
            #expect(mirroredFrame.maxX == scrollView.bounds.maxX - 52)
        }
    }

    @Test("横向 edge 可以分离触发距离和刷新占位")
    func horizontalEdgeSeparatesTriggerDistanceFromDisplayExtent() {
        let scrollView = EdgeDraggingScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        scrollView.isDraggingOverride = true
        let style = MockStyle(extent: 130)

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: style,
            options: RefreshableOptions(triggerDistance: 54, animationDuration: 0, automaticallyEnds: false)
        ) {}

        scrollView.refreshableCoordinator.component(for: .leading)?.scrollViewDidScroll(contentOffset: CGPoint(x: -53, y: 0))
        #expect(scrollView.refreshState(for: .leading) == .pulling(53.0 / 54.0))

        scrollView.refreshableCoordinator.component(for: .leading)?.scrollViewDidScroll(contentOffset: CGPoint(x: -54, y: 0))
        #expect(scrollView.refreshState(for: .leading) == .triggered)

        scrollView.beginRefreshing(for: .leading)
        #expect(scrollView.contentInset.left == 130)
        #expect(scrollView.contentOffset.x == -130)
    }

    @Test("设置 automaticTriggerDistance 后 leading refresh 可自动触发")
    func leadingRefreshAutomaticallyTriggersAtEdge() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1000, height: 480)
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: style,
            options: RefreshableOptions(
                automaticallyEnds: false,
                automaticTriggerDistance: 0
            )
        ) {}

        scrollView.refreshableCoordinator.component(for: .leading)?.scrollViewDidScroll(contentOffset: .zero)

        #expect(scrollView.refreshState(for: .leading) == .active)
        #expect(style.records.contains { $0.state == .active })
    }

    @Test("横向小幅触发后松手会完整露出刷新控件")
    func horizontalSmallTriggeredDragRevealsFullRefreshExtentOnRelease() {
        let scrollView = EdgeDraggingScrollView(frame: CGRect(x: 0, y: 0, width: 844, height: 390))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1600, height: 390)
        scrollView.isDraggingOverride = true
        let style = MockStyle(extent: 130)

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: style,
            options: RefreshableOptions(
                triggerDistance: 54,
                animationDuration: 0,
                automaticallyEnds: false,
                placement: RefreshablePlacement(outerSpacing: 8)
            )
        ) {}

        scrollView.contentOffset.x = -54
        scrollView.refreshableCoordinator.component(for: .leading)?.scrollViewDidScroll(contentOffset: scrollView.contentOffset)
        #expect(scrollView.refreshState(for: .leading) == .triggered)

        scrollView.isDraggingOverride = false
        scrollView.refreshableCoordinator.component(for: .leading)?.scrollViewDidEndDragging()

        #expect(scrollView.refreshState(for: .leading) == .active)
        #expect(scrollView.contentInset.left == 138)
        #expect(scrollView.contentOffset.x == -138)
    }

    @Test("overlay loadMore 在 action 执行期间保持可见但不占位")
    func overlayLoadMoreStaysVisibleWithoutPersistentInsetWhileActionRuns() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 320, height: 1200)
        scrollView.contentInset.bottom = 12
        scrollView.contentOffset.y = 732
        let style = MockStyle(extent: 76)

        scrollView.setRefreshOperation(
            .loadMore,
            for: .bottom,
            style: style,
            options: RefreshableOptions(
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 12)
            )
        ) {}
        scrollView.beginRefreshing(for: .bottom)

        #expect(scrollView.refreshState(for: .bottom) == .active)
        #expect(scrollView.contentInset.bottom == 12)
        #expect(scrollView.contentOffset.y == 732)
        #expect(style.view.alpha == 1)
        #expect(style.lastState == .active)
    }

    @Test("overlay 展示模式将刷新视图固定在可见区域边缘且不调整 inset")
    func overlayPresentationPinsViewInVisibleViewportWithoutInset() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 320, height: 1200)
        scrollView.contentOffset = CGPoint(x: 0, y: 120)
        scrollView.contentInset.top = 8
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: style,
            options: RefreshableOptions(
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 12)
            )
        ) {}

        let hostView = try #require(style.view.superview)
        #expect(hostView.frame == CGRect(x: 0, y: 132, width: 320, height: 44))
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 320, height: 44))

        scrollView.beginRefreshing(for: .top)

        #expect(scrollView.refreshState(for: .top) == .active)
        #expect(scrollView.contentInset.top == 8)
        #expect(style.view.alpha == 1)
        #expect(hostView.frame == CGRect(x: 0, y: 132, width: 320, height: 44))
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 320, height: 44))
    }

    @Test("overlay 可跟随内容边界显示在最后一屏之后且不调整 inset")
    func overlayPresentationCanAnchorBelowContentBoundaryWithoutInset() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentSize = CGSize(width: 390, height: 1688)
        scrollView.contentOffset = CGPoint(x: 0, y: 844)
        let style = MockStyle(extent: 76)

        scrollView.setRefreshOperation(
            .loadMore,
            for: .bottom,
            style: style,
            options: RefreshableOptions(
                triggerDistance: 76,
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 24),
                overlayAnchor: .contentBoundary
            )
        ) {}

        let hostView = try #require(style.view.superview)
        #expect(hostView.frame == CGRect(x: 0, y: 1712, width: 390, height: 76))
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 390, height: 76))
        #expect(scrollView.contentInset.bottom == 0)

        scrollView.contentOffset = CGPoint(x: 0, y: 920)
        scrollView.refreshableCoordinator.component(for: .bottom)?.scrollViewDidScroll(contentOffset: scrollView.contentOffset)

        #expect(hostView.frame == CGRect(x: 0, y: 1712, width: 390, height: 76))
        #expect(scrollView.contentInset.bottom == 0)
    }

    @Test("overlay 展示模式默认保留系统弹性位移")
    func overlayPresentationAllowsContentOffsetMovementByDefault() {
        let scrollView = EdgeDraggingScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 320, height: 1200)
        scrollView.contentInset.top = 8
        scrollView.contentOffset = CGPoint(x: 0, y: -8)
        scrollView.isDraggingOverride = true
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: style,
            options: RefreshableOptions(
                triggerDistance: 60,
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 12)
            )
        ) {}

        scrollView.contentOffset = CGPoint(x: 0, y: -68)
        scrollView.refreshableCoordinator.component(for: .top)?.scrollViewDidScroll(contentOffset: CGPoint(x: 0, y: -68))

        #expect(scrollView.refreshState(for: .top) == .triggered)
        #expect(scrollView.contentOffset.y == -68)
    }

    @Test("overlay 锁定内容位移时下拉仍触发但 contentOffset 保持顶部边界")
    func overlayPresentationCanLockTopContentOffsetWhilePulling() throws {
        let scrollView = EdgeDraggingScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 320, height: 1200)
        scrollView.contentInset.top = 8
        scrollView.contentOffset = CGPoint(x: 0, y: -8)
        scrollView.isDraggingOverride = true
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: style,
            options: RefreshableOptions(
                triggerDistance: 60,
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 12, locksContentOffset: true)
            )
        ) {}

        scrollView.contentOffset = CGPoint(x: 0, y: -68)
        scrollView.refreshableCoordinator.component(for: .top)?.scrollViewDidScroll(contentOffset: CGPoint(x: 0, y: -68))

        #expect(scrollView.refreshState(for: .top) == .triggered)
        #expect(scrollView.contentOffset.y == -8)
        let hostView = try #require(style.view.superview)
        #expect(hostView.frame == CGRect(x: 0, y: 4, width: 320, height: 44))
        #expect(style.view.frame == CGRect(x: 0, y: 0, width: 320, height: 44))
    }

    @Test("锁定 overlay 刷新在内容布局变化后仍保持 adjusted 顶部边界")
    func lockedOverlayRefreshPreservesAdjustedTopBoundaryAcrossContentLayoutChanges() {
        let scrollView = AdjustedInsetScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentSize = CGSize(width: 600, height: 1_688)
        scrollView.contentInset.top = 8
        scrollView.automaticInsetAdjustment.top = 96
        scrollView.contentOffset = CGPoint(x: 17, y: -104)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: MockStyle(extent: 44),
            options: RefreshableOptions(
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 12, locksContentOffset: true)
            )
        ) {}

        scrollView.beginRefreshing(for: .top)
        #expect(scrollView.refreshState(for: .top) == .active)

        scrollView.contentOffset = CGPoint(x: 17, y: 132)
        scrollView.contentSize.height = 1_900
        scrollView.refreshableCoordinator.component(for: .top)?
            .scrollViewContentSizeDidChange(contentSize: scrollView.contentSize)

        #expect(scrollView.contentOffset == CGPoint(x: 17, y: -104))
    }

    @Test("默认 contentInset 顶部刷新在布局重载后结束仍恢复 adjusted 顶部边界")
    func contentInsetTopRefreshRestoresAdjustedBoundaryAfterContentLayoutReload() {
        let scrollView = AdjustedInsetScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentSize = CGSize(width: 600, height: 1_688)
        scrollView.contentInset.top = 8
        scrollView.automaticInsetAdjustment.top = 96
        scrollView.contentOffset = CGPoint(x: 17, y: -104)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: MockStyle(extent: 44),
            options: RefreshableOptions(
                animationDuration: 0,
                automaticallyEnds: false
            )
        ) {}

        scrollView.beginRefreshing(for: .top)
        #expect(scrollView.contentInset.top == 52)
        #expect(scrollView.contentOffset == CGPoint(x: 17, y: -148))

        scrollView.contentOffset = CGPoint(x: 17, y: 214)
        scrollView.contentSize.height = 1_900
        scrollView.refreshableCoordinator.component(for: .top)?
            .scrollViewContentSizeDidChange(contentSize: scrollView.contentSize)
        #expect(scrollView.contentOffset == CGPoint(x: 17, y: -148))

        scrollView.endRefreshing(for: .top)
        #expect(scrollView.refreshState(for: .top) == .idle)
        #expect(scrollView.contentInset.top == 8)
        #expect(scrollView.contentOffset == CGPoint(x: 17, y: -104))
    }

    @Test("锁定 overlay 刷新结束后不再恢复旧边界")
    func endedLockedOverlayRefreshStopsMaintainingItsBoundary() {
        let scrollView = AdjustedInsetScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentSize = CGSize(width: 600, height: 1_688)
        scrollView.contentInset.top = 8
        scrollView.automaticInsetAdjustment.top = 96
        scrollView.contentOffset = CGPoint(x: 17, y: -104)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: MockStyle(extent: 44),
            options: RefreshableOptions(
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 12, locksContentOffset: true)
            )
        ) {}

        scrollView.beginRefreshing(for: .top)
        scrollView.endRefreshing(for: .top)
        #expect(scrollView.refreshState(for: .top) == .idle)

        scrollView.contentOffset = CGPoint(x: 17, y: 132)
        scrollView.contentSize.height = 1_900
        scrollView.refreshableCoordinator.component(for: .top)?
            .scrollViewContentSizeDidChange(contentSize: scrollView.contentSize)

        #expect(scrollView.contentOffset == CGPoint(x: 17, y: 132))
    }

    @Test("overlay 锁定全屏内容下拉时不把内容推到 safe area 下方")
    func overlayLockDoesNotMoveFullscreenTopContentBelowSafeArea() throws {
        let scrollView = SafeAreaInsetScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentSize = CGSize(width: 390, height: 2532)
        scrollView.safeAreaInsetOverride = UIEdgeInsets(top: 47, left: 0, bottom: 34, right: 0)
        scrollView.contentOffset = .zero
        scrollView.isDraggingOverride = true
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: style,
            options: RefreshableOptions(
                triggerDistance: 76,
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 14, locksContentOffset: true)
            )
        ) {}

        scrollView.contentOffset = CGPoint(x: 0, y: -76)
        scrollView.refreshableCoordinator.component(for: .top)?.scrollViewDidScroll(contentOffset: CGPoint(x: 0, y: -76))

        #expect(scrollView.refreshState(for: .top) == .triggered)
        #expect(scrollView.contentOffset.y == 0)
        let hostView = try #require(style.view.superview)
        #expect(hostView.frame == CGRect(x: 0, y: 61, width: 390, height: 44))
    }

    @Test("overlay 锁定后继续拖动可通过手势位移触发刷新")
    func overlayLockUsesPanTranslationAfterContentOffsetIsPinned() {
        let scrollView = PanTranslationScrollView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentSize = CGSize(width: 390, height: 2532)
        scrollView.contentOffset = .zero
        scrollView.isDraggingOverride = true
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: style,
            options: RefreshableOptions(
                triggerDistance: 76,
                animationDuration: 0,
                automaticallyEnds: false,
                presentation: .overlay(spacing: 14, locksContentOffset: true)
            )
        ) {}

        scrollView.panTranslationOverride = CGPoint(x: 0, y: 88)
        scrollView.refreshableCoordinator.component(for: .top)?.scrollViewDidScroll(contentOffset: .zero)

        #expect(scrollView.refreshState(for: .top) == .triggered)
        #expect(scrollView.contentOffset.y == 0)
    }

    @Test("markNoMoreData(edge:) 对 refresh 组件无副作用")
    func noMoreDataIsNoOpForRefreshComponent() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let style = MockStyle()

        scrollView.setRefreshOperation(.refresh, for: .leading, style: style) {}
        scrollView.markNoMoreData(for: .leading)

        #expect(scrollView.refreshState(for: .leading) == .idle)
        #expect(style.lastState == .idle)
    }

    @Test("leading 和 trailing 在 RTL 下映射到相反物理边")
    func leadingAndTrailingResolveWithRTLLayoutDirection() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceRightToLeft
        scrollView.contentSize = CGSize(width: 1000, height: 480)
        let leadingStyle = MockStyle(extent: 40)
        let trailingStyle = MockStyle(extent: 50)

        scrollView.setRefreshOperation(.refresh, for: .leading, style: leadingStyle) {}
        scrollView.setRefreshOperation(.loadMore, for: .trailing, style: trailingStyle) {}

        let leadingHost = try #require(leadingStyle.view.superview)
        let trailingHost = try #require(trailingStyle.view.superview)

        #expect(leadingHost.frame == CGRect(x: 720, y: 0, width: 320, height: 480))
        #expect(leadingStyle.view.frame == CGRect(x: 280, y: 0, width: 40, height: 480))
        #expect(trailingHost.frame == CGRect(x: -50, y: 0, width: 320, height: 480))
        #expect(trailingStyle.view.frame == CGRect(x: 0, y: 0, width: 50, height: 480))
    }

    @Test("移除 leading refresh 会同时移除 host 和 style view")
    func removingLeadingRefreshDetachesStyleAndHostViews() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.contentSize = CGSize(width: 800, height: 480)
        let style = MockStyle(extent: 54)

        scrollView.setRefreshOperation(.refresh, for: .leading, style: style) {}
        let hostView = try #require(style.view.superview)

        scrollView.removeRefreshable(for: .leading)

        #expect(style.view.superview == nil)
        #expect(hostView.superview == nil)
    }

    @Test("刷新中切换布局方向后仍恢复原本占用的物理 inset")
    func changingLayoutDirectionWhileActiveRestoresOriginalPhysicalInset() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentInset = UIEdgeInsets(top: 20, left: 6, bottom: 12, right: 8)
        let style = MockStyle(extent: 44)

        scrollView.setRefreshOperation(
            .refresh,
            for: .leading,
            style: style,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}
        scrollView.beginRefreshing(for: .leading)
        #expect(scrollView.contentInset.left == 50)
        #expect(scrollView.contentInset.right == 8)

        scrollView.semanticContentAttribute = .forceRightToLeft
        #expect(scrollView.contentInset.left == 6)
        #expect(scrollView.contentInset.right == 52)

        scrollView.endRefreshing(for: .leading)

        #expect(scrollView.contentInset.left == 6)
        #expect(scrollView.contentInset.right == 8)
    }

    @Test("移除一个 edge 不污染其他 edge 的 inset")
    func removingOneEdgePreservesOtherEdgeInset() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 1000, height: 1000)
        scrollView.contentInset = UIEdgeInsets(top: 20, left: 6, bottom: 12, right: 8)
        let topStyle = MockStyle()
        let trailingStyle = MockStyle()

        scrollView.setRefreshOperation(
            .refresh,
            for: .top,
            style: topStyle,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}
        scrollView.setRefreshOperation(
            .loadMore,
            for: .trailing,
            style: trailingStyle,
            options: RefreshableOptions(animationDuration: 0, automaticallyEnds: false)
        ) {}

        scrollView.beginRefreshing(for: .top)
        scrollView.beginRefreshing(for: .trailing)
        #expect(scrollView.contentInset.top == 74)
        #expect(scrollView.contentInset.right == 62)

        scrollView.removeRefreshable(for: .trailing)

        #expect(scrollView.refreshableCoordinator.component(for: .trailing) == nil)
        #expect(scrollView.contentInset.top == 74)
        #expect(scrollView.contentInset.right == 8)

        scrollView.removeRefreshable(for: .top)

        #expect(scrollView.refreshableCoordinator.component(for: .top) == nil)
        #expect(scrollView.contentInset.top == 20)
    }

    @Test("trailing loadMore 按水平内容是否填满判断触发")
    func trailingLoadMoreUsesHorizontalContentFit() {
        let scrollView = EdgeDraggingScrollView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        scrollView.semanticContentAttribute = .forceLeftToRight
        scrollView.contentSize = CGSize(width: 100, height: 480)
        scrollView.isDraggingOverride = true

        scrollView.setRefreshOperation(
            .loadMore,
            for: .trailing,
            style: MockStyle(),
            options: RefreshableOptions(animationDuration: 0)
        ) {}
        scrollView.refreshableCoordinator.component(for: .trailing)?.scrollViewDidScroll(contentOffset: CGPoint(x: 200, y: 0))
        #expect(scrollView.refreshState(for: .trailing) == .idle)

        scrollView.setRefreshOperation(
            .loadMore,
            for: .trailing,
            style: MockStyle(),
            options: RefreshableOptions(
                animationDuration: 0,
                allowsLoadMoreWhenContentFits: true,
                automaticTriggerDistance: nil
            )
        ) {}
        scrollView.refreshableCoordinator.component(for: .trailing)?.scrollViewDidScroll(contentOffset: CGPoint(x: 200, y: 0))
        #expect(scrollView.refreshState(for: .trailing) == .triggered)
    }
}

private class EdgeDraggingScrollView: UIScrollView {
    var isDraggingOverride = false

    override var isDragging: Bool {
        isDraggingOverride
    }
}

private final class PanTranslationScrollView: EdgeDraggingScrollView {
    private let panGestureRecognizerOverride = PanTranslationGestureRecognizer()

    var panTranslationOverride: CGPoint {
        get { panGestureRecognizerOverride.translationOverride }
        set { panGestureRecognizerOverride.translationOverride = newValue }
    }

    override var panGestureRecognizer: UIPanGestureRecognizer {
        panGestureRecognizerOverride
    }
}

private final class PanTranslationGestureRecognizer: UIPanGestureRecognizer {
    var translationOverride: CGPoint = .zero

    override func translation(in view: UIView?) -> CGPoint {
        translationOverride
    }
}

private final class AdjustedInsetScrollView: EdgeDraggingScrollView {
    var automaticInsetAdjustment: UIEdgeInsets = .zero

    override var adjustedContentInset: UIEdgeInsets {
        UIEdgeInsets(
            top: contentInset.top + automaticInsetAdjustment.top,
            left: contentInset.left + automaticInsetAdjustment.left,
            bottom: contentInset.bottom + automaticInsetAdjustment.bottom,
            right: contentInset.right + automaticInsetAdjustment.right
        )
    }
}

private final class SafeAreaInsetScrollView: EdgeDraggingScrollView {
    var safeAreaInsetOverride: UIEdgeInsets = .zero

    override var safeAreaInsets: UIEdgeInsets {
        safeAreaInsetOverride
    }

    override var adjustedContentInset: UIEdgeInsets {
        contentInset
    }
}
