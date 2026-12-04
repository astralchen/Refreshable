import Testing
@testable import Refreshable
import UIKit

@Suite("DefaultRefreshControlStyle renderer", .tags(.ui))
@MainActor
struct DefaultRefreshControlStyleTests {
    @Test("无文案时指示器在四个方向居中，顶部刷新使用系统高度", arguments: RefreshableEdge.allCases)
    func hiddenDefaultUI(edge: RefreshableEdge) throws {
        let style = DefaultRefreshControlStyle(
            edge: edge,
            role: .refresh,
            textConfiguration: nil
        )
        let renderer = style.makeRenderer()
        let label = try #require(renderer.view.firstDefaultSubview(of: UILabel.self))
        let spinner = try #require(
            renderer.view.firstDefaultSubview(of: SegmentedRefreshSpinnerView.self)
        )

        renderer.view.frame = edge.axis == .vertical
            ? CGRect(x: 0, y: 0, width: 320, height: style.extent)
            : CGRect(x: 0, y: 0, width: style.extent, height: 320)
        renderer.view.layoutIfNeeded()
        let spinnerFrame = spinner.convert(spinner.bounds, to: renderer.view)

        #expect(style.extent == (edge == .top ? 60 : 54))
        #expect(spinnerFrame.size == CGSize(width: 30, height: 30))
        #expect(label.isHidden)
        #expect(renderer.view.firstDefaultSubview(of: UIImageView.self) == nil)
        #expect(abs(spinnerFrame.midX - renderer.view.bounds.midX) < 0.5)
        #expect(abs(spinnerFrame.midY - renderer.view.bounds.midY) < 0.5)
        #expect(renderer.view.accessibilityIdentifier == "Refreshable.DefaultIndicator")
        #expect(renderer.view.isAccessibilityElement == false)
    }

    @Test("横向样式保留 54 触发距离和外侧间距")
    func horizontalDefaults() {
        let style = DefaultRefreshControlStyle(
            edge: .leading,
            role: .refresh,
            textConfiguration: RefreshableTextConfiguration(idle: "Pull")
        )

        #expect(style.extent == 72)
        #expect(style.defaultTriggerDistance == 54)
        #expect(style.defaultPlacement == RefreshablePlacement(outerSpacing: 8))

        let verticalStyle = DefaultRefreshControlStyle(
            edge: .top,
            role: .refresh,
            textConfiguration: RefreshableTextConfiguration()
        )
        #expect(verticalStyle.defaultPlacement == RefreshablePlacement())
    }

    @Test("空配置在所有方向、角色和状态下均无文案",
          arguments: RefreshableEdge.allCases, [RefreshableOperation.refresh, .loadMore])
    func emptyConfiguration(edge: RefreshableEdge, role: RefreshableOperation) throws {
        let style = DefaultRefreshControlStyle(edge: edge, role: role, textConfiguration: .init())
        let renderer = style.makeRenderer()
        let label = try #require(renderer.view.firstDefaultSubview(of: UILabel.self))
        for state: RefreshState in [.idle, .pulling(0.5), .triggered, .active, .ending, .noMoreData] {
            renderer.render(defaultContext(state))
            #expect(label.text == nil)
            #expect(label.isHidden)
            #expect(renderer.view.accessibilityValue == nil)
            #expect(renderer.view.isAccessibilityElement == false)
        }
        #expect(style.reservesInsetForNoMoreData == false)
    }

    @Test("仅可见的终态文案占用边距")
    func noMoreDataInset() {
        for value: String? in [nil, "", "End"] {
            let style = DefaultRefreshControlStyle(
                edge: .bottom,
                role: .loadMore,
                textConfiguration: .init(noMoreData: value, noMoreDataAccessibilityValue: "Last page")
            )
            #expect(style.reservesInsetForNoMoreData == (value == "End"))
        }
    }

    @Test("renderer 保留状态文案、spinner 和 accessibility")
    func rendererStateRendering() throws {
        let renderer = DefaultRefreshControlStyle(
            edge: .bottom,
            role: .loadMore,
            textConfiguration: .init(triggered: "释放加载", active: "正在加载..."),
            accessibilityEnvironment: RefreshStyleAccessibilityEnvironment(
                isReduceMotionEnabled: false,
                isReduceTransparencyEnabled: false
            )
        ).makeRenderer()
        let label = try #require(renderer.view.firstDefaultSubview(of: UILabel.self))
        let spinner = try #require(renderer.view.firstDefaultSubview(of: SegmentedRefreshSpinnerView.self))

        renderer.render(defaultContext(.triggered, progress: 1))
        #expect(label.text == "释放加载")
        #expect(renderer.view.accessibilityValue == "释放加载")

        renderer.render(defaultContext(.active))
        #expect(label.text == "正在加载...")
        #expect(spinner.isSpinAnimationActive)
    }

    @Test("spinner 映射全部状态并遵守 Reduce Motion")
    func spinnerStateMapping() throws {
        let renderer = DefaultRefreshControlStyle(
            edge: .top,
            role: .refresh,
            textConfiguration: nil,
            accessibilityEnvironment: RefreshStyleAccessibilityEnvironment(
                isReduceMotionEnabled: false,
                isReduceTransparencyEnabled: false
            )
        ).makeRenderer()
        let spinner = try #require(
            renderer.view.firstDefaultSubview(of: SegmentedRefreshSpinnerView.self)
        )

        renderer.render(defaultContext(.idle))
        #expect(spinner.currentProgress == 0)
        #expect(spinner.isSpinAnimationActive == false)

        renderer.render(defaultContext(.pulling(0.25), progress: 0.6))
        #expect(spinner.currentProgress == 0.6)
        #expect(spinner.isSpinAnimationActive == false)

        renderer.render(defaultContext(.triggered, progress: 1.8))
        #expect(spinner.currentProgress == 1)
        #expect(spinner.isSpinAnimationActive == false)

        renderer.render(defaultContext(.active, progress: 1))
        #expect(spinner.currentProgress == 1)
        #expect(spinner.isSpinAnimationActive)

        renderer.render(defaultContext(.ending, progress: 1))
        #expect(spinner.currentProgress == 1)
        #expect(spinner.isSpinAnimationActive == false)

        renderer.render(defaultContext(.noMoreData))
        #expect(spinner.currentProgress == 0)
        #expect(spinner.isSpinAnimationActive == false)

        let reducedRenderer = DefaultRefreshControlStyle(
            edge: .top,
            role: .refresh,
            textConfiguration: nil,
            accessibilityEnvironment: RefreshStyleAccessibilityEnvironment(
                isReduceMotionEnabled: true,
                isReduceTransparencyEnabled: false
            )
        ).makeRenderer()
        let reducedSpinner = try #require(
            reducedRenderer.view.firstDefaultSubview(of: SegmentedRefreshSpinnerView.self)
        )
        reducedRenderer.render(defaultContext(.active, progress: 1))
        #expect(reducedSpinner.currentProgress == 1)
        #expect(reducedSpinner.isSpinAnimationActive == false)
    }

    @Test("Reduce Motion 实时变化会更新正在刷新的 spinner")
    func liveReduceMotionChanges() throws {
        let environment = DefaultAccessibilityEnvironmentBox(
            RefreshStyleAccessibilityEnvironment(
                isReduceMotionEnabled: false,
                isReduceTransparencyEnabled: false
            )
        )
        let notificationCenter = NotificationCenter()
        let renderer = DefaultRefreshControlStyle(
            edge: .top,
            role: .refresh,
            textConfiguration: nil,
            accessibilityEnvironmentProvider: { environment.value },
            accessibilityNotificationCenter: notificationCenter
        ).makeRenderer()
        let spinner = try #require(
            renderer.view.firstDefaultSubview(of: SegmentedRefreshSpinnerView.self)
        )

        renderer.render(defaultContext(.active, progress: 1))
        #expect(spinner.isSpinAnimationActive)

        environment.value.isReduceMotionEnabled = true
        notificationCenter.post(
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
        #expect(spinner.isSpinAnimationActive == false)

        environment.value.isReduceMotionEnabled = false
        notificationCenter.post(
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
        #expect(spinner.isSpinAnimationActive)
    }

    @Test("未配置和空字符串都隐藏该状态的文案")
    func textOverrideResolution() throws {
        let renderer = DefaultRefreshControlStyle(
            edge: .bottom,
            role: .loadMore,
            textConfiguration: RefreshableTextConfiguration(
                pulling: "继续拖动",
                triggered: "",
                active: "载入中"
            )
        ).makeRenderer()
        let label = try #require(renderer.view.firstDefaultSubview(of: UILabel.self))

        renderer.render(defaultContext(.idle))
        #expect(label.text == nil)
        #expect(label.isHidden)

        renderer.render(defaultContext(.pulling(0.4), progress: 0.4))
        #expect(label.text == "继续拖动")
        #expect(renderer.view.accessibilityValue == "继续拖动")

        renderer.render(defaultContext(.triggered, progress: 1))
        #expect(label.text == "")
        #expect(label.isHidden)
        #expect(renderer.view.accessibilityValue == nil)

        renderer.render(defaultContext(.active, progress: 1))
        #expect(label.text == "载入中")
        #expect(label.isHidden == false)
        #expect(renderer.view.accessibilityValue == "载入中")
    }

    @Test("无可见文案时仍保留 VoiceOver，且支持自定义标签和值")
    func accessibilityValues() throws {
        let hiddenRenderer = DefaultRefreshControlStyle(
            edge: .leading,
            role: .refresh,
            textConfiguration: .init(accessibilityLabel: "刷新", activeAccessibilityValue: "正在刷新")
        ).makeRenderer()
        hiddenRenderer.render(defaultContext(.active, progress: 1))

        #expect(hiddenRenderer.view.accessibilityLabel == "刷新")
        #expect(hiddenRenderer.view.accessibilityValue == "正在刷新")
        #expect(
            try #require(hiddenRenderer.view.firstDefaultSubview(of: UILabel.self)).isHidden
        )

        let configuredRenderer = DefaultRefreshControlStyle(
            edge: .trailing,
            role: .loadMore,
            textConfiguration: RefreshableTextConfiguration(
                ending: "完成",
                accessibilityLabel: "下一页"
            )
        ).makeRenderer()
        configuredRenderer.render(defaultContext(.ending, progress: 1))

        #expect(configuredRenderer.view.accessibilityLabel == "下一页")
        #expect(configuredRenderer.view.accessibilityValue == "完成")
    }

    @Test("默认文字和 spinner 使用可随明暗模式解析的动态颜色")
    func dynamicSystemColors() throws {
        let renderer = DefaultRefreshControlStyle(
            edge: .top,
            role: .refresh,
            textConfiguration: RefreshableTextConfiguration()
        ).makeRenderer()
        let label = try #require(renderer.view.firstDefaultSubview(of: UILabel.self))
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)

        let spinner = try #require(renderer.view.firstDefaultSubview(of: SegmentedRefreshSpinnerView.self))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.addSubview(renderer.view)
        renderer.render(defaultContext(.active))
        let segments = try #require(spinner.layer.sublayers as? [CAShapeLayer])
        #expect(segments.count == 8)
        for traits in [light, dark] {
            window.overrideUserInterfaceStyle = traits.userInterfaceStyle
            window.layoutIfNeeded()
            if #available(iOS 17, *) {
                spinner.updateTraitsIfNeeded()
            }
            let expected = UIColor.secondaryLabel.resolvedColor(with: traits).cgColor
            #expect(segments.allSatisfy { $0.fillColor == expected })
        }

        #expect(
            label.textColor.resolvedColor(with: light)
                == UIColor.secondaryLabel.resolvedColor(with: light)
        )
        #expect(
            label.textColor.resolvedColor(with: dark)
                == UIColor.secondaryLabel.resolvedColor(with: dark)
        )
        #expect(
            label.textColor.resolvedColor(with: light)
                != label.textColor.resolvedColor(with: dark)
        )
    }

    @Test("两个 renderer 不共享视图或状态")
    func renderersAreIndependent() {
        let style = DefaultRefreshControlStyle(edge: .top, role: .refresh, textConfiguration: .init(idle: "下拉刷新", active: "正在刷新"))
        let first = style.makeRenderer()
        let second = style.makeRenderer()

        first.render(defaultContext(.active))

        #expect(first !== second)
        #expect(first.view !== second.view)
        #expect(first.view.accessibilityValue == "正在刷新")
        #expect(second.view.accessibilityValue == "下拉刷新")
    }
}

@MainActor
private final class DefaultAccessibilityEnvironmentBox {
    var value: RefreshStyleAccessibilityEnvironment

    init(_ value: RefreshStyleAccessibilityEnvironment) {
        self.value = value
    }
}

private func defaultContext(_ state: RefreshState, progress: CGFloat = 0) -> RefreshableStyleContext {
    RefreshableStyleContext(state: state, pullProgress: progress)
}

private extension UIView {
    func firstDefaultSubview<T: UIView>(of type: T.Type) -> T? {
        if let typed = self as? T { return typed }
        for subview in subviews {
            if let found = subview.firstDefaultSubview(of: type) { return found }
        }
        return nil
    }
}
