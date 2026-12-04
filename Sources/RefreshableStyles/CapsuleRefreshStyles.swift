import Refreshable
import UIKit

/// 带模糊背景的胶囊形顶部刷新样式。
@MainActor
public final class CapsuleTopRefreshStyle: RefreshableStyle {
    /// 控件沿滚动轴占用的尺寸，以点为单位。
    public let extent: CGFloat
    private let texts: TopRefreshTexts

    /// 创建顶部胶囊刷新样式。
    ///
    /// - Parameters:
    ///   - extent: 控件沿滚动轴占用的尺寸，以点为单位。默认值为 44。
    ///   - texts: 控件各状态的可见文本和无障碍描述。
    public init(extent: CGFloat = 44, texts: TopRefreshTexts) {
        self.extent = extent
        self.texts = texts
    }

    /// 为本次安装创建拥有独立视图的渲染器。
    public func makeRenderer() -> any RefreshableStyleRenderer {
        CapsuleTopRefreshRenderer(extent: extent, texts: texts)
    }
}

@MainActor
private final class CapsuleTopRefreshRenderer: RefreshableStyleRenderer {
    let view: UIView
    private let texts: TopRefreshTexts
    private let overlayView: CapsuleTopRefreshView

    init(extent: CGFloat, texts: TopRefreshTexts) {
        self.texts = texts
        self.overlayView = CapsuleTopRefreshView()
        self.view = overlayView
        view.frame.size.height = extent
        view.isAccessibilityElement = true
        view.accessibilityLabel = texts.accessibilityLabel
        render(state: .idle)
    }

    func render(_ context: RefreshableStyleContext) {
        render(state: context.state)
    }

    private func render(state: RefreshState) {
        switch state {
        case .idle:
            overlayView.update(iconSystemName: "arrow.down.circle", text: texts.idle, isActive: false)
            view.accessibilityValue = texts.idleAccessibilityValue
        case .pulling:
            overlayView.update(iconSystemName: "arrow.down.circle", text: texts.pulling, isActive: false)
            view.accessibilityValue = texts.pullingAccessibilityValue
        case .triggered:
            overlayView.update(iconSystemName: "arrow.down.circle.fill", text: texts.triggered, isActive: false)
            view.accessibilityValue = texts.triggeredAccessibilityValue
        case .active:
            overlayView.update(iconSystemName: nil, text: texts.active, isActive: true)
            view.accessibilityValue = texts.activeAccessibilityValue
        case .ending:
            overlayView.update(iconSystemName: "checkmark.circle.fill", text: texts.ending, isActive: false)
            view.accessibilityValue = texts.endingAccessibilityValue
        case .noMoreData:
            overlayView.update(iconSystemName: "checkmark.circle.fill", text: texts.ending, isActive: false)
            view.accessibilityValue = texts.endingAccessibilityValue
        }
    }
}

/// 带模糊背景的胶囊形底部加载更多样式。
@MainActor
public final class CapsuleBottomLoadMoreStyle: RefreshableStyle {
    /// 控件沿滚动轴占用的尺寸，以点为单位。
    public let extent: CGFloat
    private let texts: BottomLoadMoreTexts

    /// 创建底部胶囊加载更多样式。
    ///
    /// - Parameters:
    ///   - extent: 控件沿滚动轴占用的尺寸，以点为单位。默认值为 76。
    ///   - texts: 控件各状态的可见文本和无障碍描述。
    public init(extent: CGFloat = 76, texts: BottomLoadMoreTexts) {
        self.extent = extent
        self.texts = texts
    }

    /// 为本次安装创建拥有独立视图的渲染器。
    public func makeRenderer() -> any RefreshableStyleRenderer {
        CapsuleBottomLoadMoreRenderer(extent: extent, texts: texts)
    }
}

@MainActor
private final class CapsuleBottomLoadMoreRenderer: RefreshableStyleRenderer {
    let view: UIView
    private let texts: BottomLoadMoreTexts
    private let overlayView: CapsuleBottomLoadMoreView

    init(extent: CGFloat, texts: BottomLoadMoreTexts) {
        self.texts = texts
        self.overlayView = CapsuleBottomLoadMoreView()
        self.view = overlayView
        view.frame.size.height = extent
        view.isAccessibilityElement = true
        view.accessibilityLabel = texts.accessibilityLabel
        render(state: .idle)
    }

    func render(_ context: RefreshableStyleContext) {
        render(state: context.state)
    }

    private func render(state: RefreshState) {
        switch state {
        case .idle:
            overlayView.update(iconSystemName: "arrow.up.circle", text: texts.idle, isActive: false)
            view.accessibilityValue = texts.idleAccessibilityValue
        case .pulling:
            overlayView.update(iconSystemName: "arrow.up.circle", text: texts.pulling, isActive: false)
            view.accessibilityValue = texts.pullingAccessibilityValue
        case .triggered:
            overlayView.update(iconSystemName: "arrow.up.circle.fill", text: texts.triggered, isActive: false)
            view.accessibilityValue = texts.triggeredAccessibilityValue
        case .active:
            overlayView.update(iconSystemName: nil, text: texts.active, isActive: true)
            view.accessibilityValue = texts.activeAccessibilityValue
        case .ending:
            overlayView.update(iconSystemName: "checkmark.circle.fill", text: texts.ending, isActive: false)
            view.accessibilityValue = texts.endingAccessibilityValue
        case .noMoreData:
            overlayView.update(iconSystemName: "checkmark.circle.fill", text: texts.noMoreData, isActive: false)
            view.accessibilityValue = texts.noMoreDataAccessibilityValue
        }
    }
}

private final class CapsuleTopRefreshView: UIView {
    private let shadowView = UIView()
    private let backgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThickMaterialDark))
    private let dimmingView = UIView()
    private let iconView = UIImageView()
    private let indicator = UIActivityIndicatorView(style: .medium)
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false

        shadowView.backgroundColor = UIColor.black.withAlphaComponent(0.72)
        shadowView.layer.cornerRadius = 24
        shadowView.layer.shadowColor = UIColor.black.cgColor
        shadowView.layer.shadowOpacity = 0.42
        shadowView.layer.shadowRadius = 14
        shadowView.layer.shadowOffset = CGSize(width: 0, height: 6)
        shadowView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(shadowView)

        backgroundView.layer.cornerRadius = 22
        backgroundView.layer.masksToBounds = true
        backgroundView.layer.borderWidth = 1
        backgroundView.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(backgroundView)

        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.52)
        dimmingView.translatesAutoresizingMaskIntoConstraints = false
        backgroundView.contentView.addSubview(dimmingView)

        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        iconView.layer.shadowColor = UIColor.black.cgColor
        iconView.layer.shadowOpacity = 0.55
        iconView.layer.shadowRadius = 4
        iconView.layer.shadowOffset = CGSize(width: 0, height: 1)
        iconView.translatesAutoresizingMaskIntoConstraints = false

        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false

        label.font = .systemFont(ofSize: 14, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOpacity = 0.75
        label.layer.shadowRadius = 5
        label.layer.shadowOffset = CGSize(width: 0, height: 1)
        label.translatesAutoresizingMaskIntoConstraints = false

        backgroundView.contentView.addSubview(iconView)
        backgroundView.contentView.addSubview(indicator)
        backgroundView.contentView.addSubview(label)

        NSLayoutConstraint.activate([
            shadowView.centerXAnchor.constraint(equalTo: centerXAnchor),
            shadowView.centerYAnchor.constraint(equalTo: centerYAnchor),
            shadowView.widthAnchor.constraint(equalToConstant: 222),
            shadowView.heightAnchor.constraint(equalToConstant: 48),

            backgroundView.centerXAnchor.constraint(equalTo: centerXAnchor),
            backgroundView.centerYAnchor.constraint(equalTo: centerYAnchor),
            backgroundView.widthAnchor.constraint(equalToConstant: 222),
            backgroundView.heightAnchor.constraint(equalToConstant: 48),

            dimmingView.topAnchor.constraint(equalTo: backgroundView.contentView.topAnchor),
            dimmingView.leadingAnchor.constraint(equalTo: backgroundView.contentView.leadingAnchor),
            dimmingView.trailingAnchor.constraint(equalTo: backgroundView.contentView.trailingAnchor),
            dimmingView.bottomAnchor.constraint(equalTo: backgroundView.contentView.bottomAnchor),

            iconView.leadingAnchor.constraint(equalTo: backgroundView.contentView.leadingAnchor, constant: 18),
            iconView.centerYAnchor.constraint(equalTo: backgroundView.contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),

            indicator.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),

            label.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 8),
            label.trailingAnchor.constraint(equalTo: backgroundView.contentView.trailingAnchor, constant: -18),
            label.centerYAnchor.constraint(equalTo: backgroundView.contentView.centerYAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(iconSystemName: String?, text: String, isActive: Bool) {
        if isActive {
            iconView.isHidden = true
            indicator.startAnimating()
        } else {
            iconView.isHidden = false
            iconView.image = iconSystemName.map { UIImage(systemName: $0) } ?? nil
            indicator.stopAnimating()
        }
        label.text = text
    }
}

private final class CapsuleBottomLoadMoreView: UIView {
    private let backgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let iconView = UIImageView()
    private let indicator = UIActivityIndicatorView(style: .medium)
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false

        backgroundView.layer.cornerRadius = 22
        backgroundView.layer.masksToBounds = true
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(backgroundView)

        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false

        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        backgroundView.contentView.addSubview(iconView)
        backgroundView.contentView.addSubview(indicator)
        backgroundView.contentView.addSubview(label)

        NSLayoutConstraint.activate([
            backgroundView.centerXAnchor.constraint(equalTo: centerXAnchor),
            backgroundView.centerYAnchor.constraint(equalTo: centerYAnchor),
            backgroundView.widthAnchor.constraint(equalToConstant: 190),
            backgroundView.heightAnchor.constraint(equalToConstant: 44),

            iconView.leadingAnchor.constraint(equalTo: backgroundView.contentView.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: backgroundView.contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),

            indicator.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),

            label.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 8),
            label.trailingAnchor.constraint(equalTo: backgroundView.contentView.trailingAnchor, constant: -16),
            label.centerYAnchor.constraint(equalTo: backgroundView.contentView.centerYAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(iconSystemName: String?, text: String, isActive: Bool) {
        if isActive {
            iconView.isHidden = true
            indicator.startAnimating()
        } else {
            iconView.isHidden = false
            iconView.image = iconSystemName.map { UIImage(systemName: $0) } ?? nil
            indicator.stopAnimating()
        }
        label.text = text
    }
}
