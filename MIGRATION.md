# v1 → v2 迁移指南

v2 将刷新与加载更多统一成一组 UIKit 风格的 `UIScrollView` 方法。内部 coordinator 不作为公开 API 暴露；v1 convenience API 已直接移除，不提供 deprecated 或 forwarding 适配层。

## 安装 session

已有 `refreshable(_:for:style:options:action:)` 调用只需将方法名改为 `setRefreshOperation`。参数标签和尾随闭包的写法相同。

```swift
scrollView.setRefreshOperation(
    .refresh,
    for: .top,
    style: headerStyle,
    options: refreshOptions
) {
    await viewModel.fetchLatest()
}

scrollView.setRefreshOperation(
    .loadMore,
    for: .bottom,
    style: footerStyle,
    options: loadMoreOptions
) {
    await viewModel.fetchNextPage()
}
```

`style` 可以省略。此时内部 coordinator 会根据 `operation + edge` 选择默认控件，并继续应用 `RefreshableOptions.textConfiguration`。

## 胶囊样式重命名

| 原类型 | 新类型 |
|---|---|
| `VideoTopRefreshStyle` | `RefreshableStyles.CapsuleTopRefreshStyle` |
| `VideoBottomLoadMoreStyle` | `RefreshableStyles.CapsuleBottomLoadMoreStyle` |
| `VideoTopRefreshTexts` | `Refreshable.TopRefreshTexts` |
| `VideoBottomLoadMoreTexts` | `Refreshable.BottomLoadMoreTexts` |

显式构造文案时引入 `Refreshable`。状态字段和初始化参数标签沿用原写法。

## 将状态文案迁移到应用

- 使用 Classic、SystemNative、Kinetic 或 Capsule 样式时，在原构造调用中传入 `texts:`，并为对应的文本类型提供各状态的可见文案和 VoiceOver 文案。SystemNative 的副标题参数由 `lastUpdatedText:` 更名为 `subtitleText:`，省略时隐藏副标题。
- 使用默认 spinner 时，把需要显示的状态文本传入 `RefreshableOptions.textConfiguration`。原先用 `RefreshableTextConfiguration()` 开启中文文案的调用需要填入具体文本。
- 纯指示器界面需要 VoiceOver 时，可只传 `accessibilityLabel` 和各状态的 `…AccessibilityValue`。示例见 [Demo 文案配置](Demo/Demo/DemoRefreshTexts.swift)。

## API 映射

| v1 职责 | v2 写法 |
|---|---|
| 安装刷新 | `scrollView.setRefreshOperation(.refresh, for: ...)` |
| 安装加载更多 | `scrollView.setRefreshOperation(.loadMore, for: ...)` |
| 手动开始 | `scrollView.beginRefreshing(for:)` |
| 手动结束 | `scrollView.endRefreshing(for:)` |
| 查询状态 | `scrollView.refreshState(for:)` |
| 启用或禁用 | `scrollView.setRefreshableEnabled(_:for:)` |
| 标记无更多数据 | `scrollView.markNoMoreData(for:)` |
| 重置无更多数据 | `scrollView.resetNoMoreData(for:)` |
| 移除 session | `scrollView.removeRefreshable(for:)` |

## 语义变化

- 每个语义 edge 同时只有一个 session。相同 edge 再次安装会取消旧任务、恢复旧 inset，再替换为新 session。
- 状态和控制都按 edge 寻址，不再按刷新/加载更多维护两套 API。
- `markNoMoreData(for:)` 只对 `.loadMore` session 生效；刷新 session 会忽略该操作。
- 每个 scroll view 只建立一套 KVO 与 pan gesture 观察，并把快照分发给全部 edge session。
