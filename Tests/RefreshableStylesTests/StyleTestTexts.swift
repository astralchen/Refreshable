import Refreshable
import RefreshableStyles

@MainActor
enum StyleTestTexts {
    static let kinetic = KineticRefreshTexts(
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

    static let capsuleTop = TopRefreshTexts(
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

    static let capsuleBottom = BottomLoadMoreTexts(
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
