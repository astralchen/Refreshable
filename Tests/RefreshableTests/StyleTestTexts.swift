import Refreshable

@MainActor
enum StyleTestTexts {
    static let top = TopRefreshTexts(
        idle: "idle",
        pulling: "pulling",
        triggered: "triggered",
        active: "active",
        ending: "ending",
        accessibilityLabel: "accessibilityLabel",
        idleAccessibilityValue: "idleAccessibilityValue",
        pullingAccessibilityValue: "pullingAccessibilityValue",
        triggeredAccessibilityValue: "triggeredAccessibilityValue",
        activeAccessibilityValue: "activeAccessibilityValue",
        endingAccessibilityValue: "endingAccessibilityValue"
    )

    static let bottom = BottomLoadMoreTexts(
        idle: "idle",
        pulling: "pulling",
        triggered: "triggered",
        active: "active",
        ending: "ending",
        noMoreData: "noMoreData",
        accessibilityLabel: "accessibilityLabel",
        idleAccessibilityValue: "idleAccessibilityValue",
        pullingAccessibilityValue: "pullingAccessibilityValue",
        triggeredAccessibilityValue: "triggeredAccessibilityValue",
        activeAccessibilityValue: "activeAccessibilityValue",
        endingAccessibilityValue: "endingAccessibilityValue",
        noMoreDataAccessibilityValue: "noMoreDataAccessibilityValue"
    )
}
