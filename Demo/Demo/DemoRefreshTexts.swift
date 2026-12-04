import Refreshable
import RefreshableStyles

enum DemoRefreshTexts {
    static let top = TopRefreshTexts(
        idle: "下拉刷新",
        pulling: "下拉刷新",
        triggered: "释放刷新",
        active: "正在刷新...",
        ending: "刷新完成",
        accessibilityLabel: "刷新",
        idleAccessibilityValue: "未刷新",
        pullingAccessibilityValue: "下拉中",
        triggeredAccessibilityValue: "释放刷新",
        activeAccessibilityValue: "正在刷新",
        endingAccessibilityValue: "刷新完成"
    )

    static let kinetic = KineticRefreshTexts(
        idle: "下拉刷新",
        pulling: "继续下拉",
        triggered: "松手刷新",
        active: "正在更新",
        ending: "刷新完成",
        noMoreData: "没有更多数据",
        accessibilityLabel: "刷新",
        idleAccessibilityValue: "未刷新",
        pullingAccessibilityValue: "下拉中",
        triggeredAccessibilityValue: "释放刷新",
        activeAccessibilityValue: "正在更新",
        endingAccessibilityValue: "刷新完成",
        noMoreDataAccessibilityValue: "没有更多数据"
    )

    static let videoTop = TopRefreshTexts(
        idle: "继续下拉刷新视频",
        pulling: "继续下拉刷新视频",
        triggered: "释放刷新视频",
        active: "正在刷新视频",
        ending: "视频已刷新",
        accessibilityLabel: "视频刷新",
        idleAccessibilityValue: "未刷新",
        pullingAccessibilityValue: "下拉中",
        triggeredAccessibilityValue: "释放刷新",
        activeAccessibilityValue: "正在刷新",
        endingAccessibilityValue: "刷新完成"
    )

    static let videoBottom = BottomLoadMoreTexts(
        idle: "继续上拉加载视频",
        pulling: "继续上拉加载视频",
        triggered: "释放加载视频",
        active: "正在加载视频",
        ending: "加载完成",
        noMoreData: "没有更多视频",
        accessibilityLabel: "视频加载更多",
        idleAccessibilityValue: "未加载",
        pullingAccessibilityValue: "上拉中",
        triggeredAccessibilityValue: "释放加载",
        activeAccessibilityValue: "正在加载",
        endingAccessibilityValue: "加载完成",
        noMoreDataAccessibilityValue: "没有更多视频"
    )

    static func indicator(
        _ operation: RefreshableOperation,
        at edge: RefreshableEdge,
        showsText: Bool = false
    ) -> RefreshableTextConfiguration {
        let idle: String
        switch (operation, edge) {
        case (.refresh, .top): idle = "下拉刷新"
        case (.refresh, .bottom): idle = "上拉刷新"
        case (.refresh, .leading), (.refresh, .trailing): idle = "拖动刷新"
        case (.loadMore, .top): idle = "下拉加载"
        case (.loadMore, .bottom): idle = "上拉加载更多"
        case (.loadMore, .leading), (.loadMore, .trailing): idle = "拖动加载"
        }
        let refresh = operation == .refresh
        let triggered = refresh ? "释放刷新" : "释放加载"
        let active = refresh ? "正在刷新" : "正在加载"
        let ending = refresh ? "刷新完成" : "加载完成"
        let noMoreData = refresh ? ending : "没有更多数据"
        return RefreshableTextConfiguration(
            idle: showsText ? idle : nil,
            pulling: showsText ? idle : nil,
            triggered: showsText ? triggered : nil,
            active: showsText ? active + "..." : nil,
            ending: showsText ? ending : nil,
            noMoreData: showsText ? noMoreData : nil,
            accessibilityLabel: refresh ? "刷新" : "加载更多",
            idleAccessibilityValue: idle,
            pullingAccessibilityValue: idle,
            triggeredAccessibilityValue: triggered,
            activeAccessibilityValue: active,
            endingAccessibilityValue: ending,
            noMoreDataAccessibilityValue: noMoreData
        )
    }
}
