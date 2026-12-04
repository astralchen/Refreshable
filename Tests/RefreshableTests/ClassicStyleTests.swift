import Testing
@testable import Refreshable
import UIKit

@Suite("Classic style renderers", .tags(.ui))
@MainActor
struct ClassicStyleTests {
    @Test("top renderer 保留状态文案和 VoiceOver 值")
    func topRendererStateText() throws {
        let renderer = ClassicTopRefreshStyle(texts: StyleTestTexts.top).makeRenderer()
        let label = try #require(renderer.view.firstSubview(of: UILabel.self))

        renderer.render(context(.idle))
        #expect(label.text == "idle")
        renderer.render(context(.triggered, progress: 1))
        #expect(label.text == "triggered")
        renderer.render(context(.active))
        #expect(label.text == "active")
        #expect(renderer.view.accessibilityValue == "activeAccessibilityValue")
    }

    @Test("bottom renderer 保留状态文案和 VoiceOver 值")
    func bottomRendererStateText() throws {
        let renderer = ClassicBottomLoadMoreStyle(texts: StyleTestTexts.bottom).makeRenderer()
        let label = try #require(renderer.view.firstSubview(of: UILabel.self))

        renderer.render(context(.pulling(0.4), progress: 0.4))
        #expect(label.text == "pulling")
        renderer.render(context(.noMoreData))
        #expect(label.text == "noMoreData")
        #expect(renderer.view.accessibilityValue == "noMoreDataAccessibilityValue")
    }

    @Test("factory 每次创建独立 top renderer 和 view")
    func topRenderersAreIndependent() {
        let style = ClassicTopRefreshStyle(texts: StyleTestTexts.top)
        let first = style.makeRenderer()
        let second = style.makeRenderer()

        first.render(context(.active, progress: 1))

        #expect(first !== second)
        #expect(first.view !== second.view)
        #expect(first.view.accessibilityValue == "activeAccessibilityValue")
        #expect(second.view.accessibilityValue == nil)
    }

    @Test("top renderer 保持 Dynamic Type 与 Reduce Motion 配置")
    func topRendererAccessibilityConfiguration() throws {
        let style = ClassicTopRefreshStyle(
            texts: StyleTestTexts.top,
            configuration: RefreshLabelStyleConfiguration(
                font: .systemFont(ofSize: 17, weight: .semibold),
                fontTextStyle: .headline,
                adjustsFontForContentSizeCategory: true
            ),
            accessibilityEnvironment: RefreshStyleAccessibilityEnvironment(
                isReduceMotionEnabled: true,
                isReduceTransparencyEnabled: false
            )
        )
        let renderer = style.makeRenderer()
        let label = try #require(renderer.view.firstSubview(of: UILabel.self))
        let arrow = try #require(renderer.view.firstSubview(of: UIImageView.self))

        renderer.render(context(.pulling(0.5), progress: 0.5))

        #expect(label.adjustsFontForContentSizeCategory)
        #expect(arrow.transform == .identity)
    }
}

private func context(_ state: RefreshState, progress: CGFloat = 0) -> RefreshableStyleContext {
    RefreshableStyleContext(state: state, pullProgress: progress)
}

extension Tag {
    @Tag static var ui: Self
}

private extension UIView {
    func firstSubview<T: UIView>(of type: T.Type) -> T? {
        if let view = self as? T { return view }
        for subview in subviews {
            if let found = subview.firstSubview(of: type) { return found }
        }
        return nil
    }
}
