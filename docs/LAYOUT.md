# 移动布局与导航

[示例应用](../examples/gallery/src/main.scoop) 使用窗口布局、折叠分栏和详情页导航栈。打开“自适应布局”可以直接看到窗口尺寸、方向、两条轴的空间分类以及随宽度换行的标签。“打开收件箱”进一步进入按局部宽度布局的三栏页面。

## 选择容器

| 页面 | 建议组合 | 约束 |
| --- | --- | --- |
| 列表与长表单 | `mobileLayout` → `mobileScaffold` → `scrollArea` | 页头和底栏保留自身高度，正文占余下空间 |
| 横屏播放器、阅读器 | `adaptiveLayout(compact, regular, shortLandscape)` | 同时提供横向较宽、纵向较短的视图时，短横屏优先 |
| 相册、卡片 | `adaptiveGrid(items, minimum, maximumColumns, spacing)` | 根据实际可用宽度算等宽列，各行高度由最高项决定 |
| 筛选条件、标签 | `flowLayout` | 保留每个子项测量宽度，按行对齐 |
| 设置、文件浏览 | `navigationStack`、`navigationSplitView` | 导航对象由页面所有者保存，栏位数可变化 |

使用 `import scoop.ui.*`、`import scoop.ui.style.*`、`import scoop.ui.component.*` 和 `import scoop.ui.mobile.*`。建议把导航和选择状态放在组件实例字段中，避免在每次 render 时重建。

## 可用空间与方向

`MobileMetrics` 以逻辑单位读取窗口尺寸。横、纵两个分类独立计算，取决于扣掉安全区后的宽、高。方向按原窗口宽高得到 Portrait、Landscape 或 Square。尺寸相同的分屏窗和普通窗采用同一规则。以下均为默认断点，应用可替换 `MobileBreakpoints`。

| 维度 | 低于断点 | 达到断点 |
| --- | --- | --- |
| 水平 600 | Compact | Regular |
| 垂直 480 | Compact | Regular |
| 分栏 840 | 单栏 | 两栏，需要满足最小宽度 |
| 第三栏 1200 | 最多两栏 | 有中间栏且满足宽度时三栏 |

水平页边距建议值依次是 12、16、24、32，对应小于 360、360 至 599、600 至 839 和至少 840 的窗口。紧凑和常规行间距建议值为 12 和 16，短屏和普通屏导航栏最小高度建议值为 48 和 56。可通过 `info.margin`、`info.gap`、`info.barHeight` 获取。间距由应用选择使用，系统不会为每个嵌套面板自动添加外边距。

`UiHost` 已应用安全区。根级 `mobileLayout` 监听几何变化和软键盘事件，仅为覆盖底部可用宽度的停靠键盘增加底部留白。浮动键盘和没有遮挡坐标的键盘保留原有布局，应用仍可按焦点滚动字段。键盘遮挡量可读 `keyboardInset` 和 `visibleHeight`。宿主自行调整内容区域时设置 `avoidKeyboard = false`。视图没有固定高度上限时，`adaptiveLayout` 只判断可用宽度，短横屏分支应放在垂直滚动容器外。

```scoop
mobileLayout { info ->
    val body = adaptiveLayout(compactList, regularGrid, Some(landscapeControls))
    mobileScaffold(body, header = Some(navigationBar("资料库", minimumHeight = info.barHeight)))
}
```

## 导航与保留状态

`NavigationPath<T>` 接受任意路由类型。根页不可被 pop。每次 push 返回新标识，同一条路由可多次入栈。用 `popTo(id)` 返回某次访问，用 `replace(route)` 替换栈顶。需要恢复保存的路径或打开深链时用 `reset([root, ..., destination])`。保存业务路由本身，标识只在当前路径实例中有效。

```scoop
private val route = NavigationPath("全部录音")
private val panes = NavigationSplitState()

public override fun render(): View = mobileLayout { info ->
    val folders = button("收藏", {
        route.reset(["收藏"])
        panes.show(NavigationColumn.Detail)
    })
    val stack = navigationStack(route, title = Some { text -> text }, backLabel = "返回") { name ->
        if (name == "录音详情")
            typography("03:24", TypographyRole.Large)
        else
            button("查看录音", { route.push("录音详情"); Unit })
    }
    navigationSplitView(panes, folders, stack)
}
```

在单栏详情根页提供返回目录操作，可调用 `panes.back()`。完整示例见[目录和详情](../examples/gallery/src/main.scoop)。应用接收系统返回时，先关闭当前输入法或浮层，再尝试栈的 `pop()`，接着调用分栏的 `back(hasContent)`。返回 false 时可交还上层。组件不会在应用外注册系统手势。

`SplitColumns` 默认目录 280、中栏 320、详情最小 320，栏间距 16。根据所在容器的实际宽度判断能否放下。两栏模式下若有中间栏，选中详情时显示列表与详情，返回列表时显示目录与列表。单栏模式使用 `preferred`，在展开后仍保留选择。可用 `visibility` 暂时指定 DetailOnly、DoubleColumn 或 All，最小宽度限制依然有效。见[嵌套收件箱](../examples/gallery/src/inbox.scoop)。

隐藏的页面保留挂载和滚动状态，布局、点击和辅助功能树会跳过它们。页面有定时任务或直播订阅时，应用可以按当前路由暂停。大量历史页面应按业务需要截断路径。导航栏用两侧控件中较宽的一侧对称留白，保证标题中心在容器中线，RTL 会交换前后侧。

## 流式布局

```scoop
flowLayout {
    spacing = 8.0
    lineSpacing = 10.0
    alignment = FlowAlignment.Baseline
    justify = FlowJustification.Start
    padding = LogicalInsets(16.0, 8.0, 16.0, 8.0)
    item(badge("收藏"))
    item(typography("最近访问", TypographyRole.Large))
    item(badge("会议"), breakBefore = true)
}
```

Flow 先按自然尺寸测量子项，只有单项超出整行可用空间时才按扣除内边距后的宽度重新测量。需要固定视口的滚动项应先用 frame 指定尺寸。按源码顺序逐件放置，刚好容纳时留在原行。无宽度上限时仅显式换行。默认填满有界宽度，设置 `fillWidth = false` 可按最长行收紧。使用逻辑起点、终点、居中或 SpaceBetween。末行默认靠起点，设 `distributeLastLine = true` 可让 SpaceBetween 同样作用于末行。基线对齐按每行最大上升和下降距离合计高度，无文字基线的项目以底边参与。RTL 镜像位置并保留源顺序。网格和 Flow 会测量全部项目，超长记录建议使用虚拟列表。

## 验收

运行 `scoop test src/scoop.ui.mobile --release`。macOS 的[窗口回归](../src/scoop.ui.mobile/tests-darwin/layout_window.scoop) 需要图形会话。它在同一窗口内连续提交六帧，断言栏位、标题栏、底栏、滚动视口的实际位置和返回后的滚动偏移。用预览窗口测试 320×710、390×844、844×390、1100×820，再在 599/600、839/840、1199/1200 两侧来回缩放。检查换行临界值、导航标题中心、滚动位置、选择和焦点、返回路径。另在目标平台验证带刘海安全区、浮动键盘、大字体与手势返回。

设计参考包括 [Android 窗口尺寸分类](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes)、[SwiftUI Layout](https://developer.apple.com/documentation/swiftui/layout)、[NavigationStack](https://developer.apple.com/documentation/swiftui/navigationstack) 和 [NavigationSplitView](https://developer.apple.com/documentation/swiftui/navigationsplitview)。断点和空间分类由 Scoop 根据逻辑窗口计算，允许应用覆盖。

## 系统返回的接入

每个窗口各持有一个 `MobileBackDispatcher`。在应用建立 UiHost 的位置用 `handle(Context(back)) { … }` 提供它，在 UI 线程调用 `back.dispatch()`。系统输入法先处理返回。分派器随后按激活顺序从后向前询问处理器，第一个返回 true 的处理器消费事件。若没有处理器消费则返回 false。参见 [Android](../examples/android/src/app.scoop) 和 [HarmonyOS](../examples/hmos/src/app.scoop) 的入口。

```scoop
private val back = MobileBackHandler { path.pop() || split.back() }

public override fun onMount() { back.attach() }
public override fun onUnmount() { back.close() }
```

也可用 `back.attach(Some(dispatcher))` 明确指定窗口。把页面回调放在当前导航容器上，避免隐藏的栈内页面抢占返回。具有草稿的页面可以在处理器中暂缓退出，提示用户先保存。处理期间新注册的回调从下一次请求生效，已移除的处理器不会收到本次回调。
