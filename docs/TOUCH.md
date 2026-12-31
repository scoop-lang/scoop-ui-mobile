# 横滑、底部弹层与悬浮操作

[手势与菜单示例](../examples/gallery/src/touch.scoop) 用几条本地录音样例串起标记、归档、撤销、导入和选文件夹。所有修改只保留在当前页面。示例不申请麦克风权限，也不访问设备文件。

在应用中引入 `scoop.ui`、`scoop.ui.component`、`scoop.ui.mobile` 和 `scoop.ui.style`。下面示例里的状态、焦点与控制器都应作为页面 `Component` 的字段保存。布局单位为逻辑像素。

## 侧滑行

一个列表共享一个 `SwipeableRowState`。行键使用业务对象的稳定标识，列表排序后仍指向原来的对象。操作键在一行的两侧合计唯一。

```scoop
private val rows = SwipeableRowState()

private fun clipRow(id: String, name: String, archive: () -> Unit !{Throw<Throwable>}): View {
    val action = MobileAction(ViewKey.Text("archive"), "归档") { archive() }
    return swipeableRow(ViewKey.Text(id), rows, label(name)) {
        end = [action]
        menuLabel = name + "的操作"
    }
}
```

- `start` 和 `end` 表示操作所在的逻辑边。在从左到右的界面里，向左滑出 `end`，从右到左时自动镜像。横拖超过默认的 8 个单位且横向位移占优才接管手势。纵向移动继续交给外层滚动区域。
- `releaseFraction` 默认 0.42。松手时结合 `projectionSeconds` 估计停靠方向。手势取消会回到原来的停靠位置。滑到底也只会露出按钮，执行操作需要点击。
- 每侧按钮默认宽 76，间隔 6。窄屏会保留至少 44 的前景区域，放不下的操作可从“更多”打开底部菜单。菜单名称应包含当前记录名。键盘可用 Tab 和 Enter 激活“更多”，或在行内按 Alt 加左右方向键。Escape 可取消拖动或收起操作。
- `rows.open(key, SwipeEdge.Start)` 展开一行，`rows.close(key)` 只关闭对应行，`rows.close()` 收起当前行。读取 `rows.opened` 可观察共享状态。移出挂载树时按键清理。把 `inline` 设为 `true` 可移除前景卡片圆角和边框，适合相邻的紧凑列表。
- `MobileAction` 的 `label` 同时用作无障碍名称。禁用项不会执行回调。默认先请求关闭再执行 `onPress`。设 `closeOnPress = false` 可连续执行多项操作。

## 横滑页签

```scoop
private val category = state<String?>(Some("recent"))
private val recentScroll = ScrollState()
private val archiveScroll = ScrollState()
private val pager = CarouselHandle()

private fun clips(recent: View, archived: View): View {
    val controller = pager
    val first = recentScroll
    val second = archiveScroll
    return swipeableTabs(category.binding()) {
        handle = Some(controller)
        pageHeight = Some(320.0)
        variant = TabsVariant.Line
        semantics = ComponentSemantics(name = Some("录音分类"))
        item(Choice(ViewKey.Text("recent"), "recent", "最近"), recent, first)
        item(Choice(ViewKey.Text("archived"), "archived", "已归档"), archived, second)
    }
}
```

`Choice` 的键和值都须唯一。点击、键盘选择、拖动和 `pager.scrollTo(index)` 最终写入同一个绑定。页签与页面的索引从零开始。禁用的标题保留在栏中，翻页和控制器索引会跳过禁用项。当绑定为空或值已移除时，默认展示第一个可用页，不会在渲染时改写业务状态。绑定拒绝更新时不会触发 `onValueChange`。

默认使用胶囊指示器。`TabsVariant.Line` 改用下划线。两种指示器都读取轮播的连续位置。标题区过窄时可横向滚动。默认给窗口两侧各预留 20 的返回手势范围，`systemEdge = 0.0` 可关闭预留。设置 `pageHeight` 时每一页拥有独立纵向滚动区域。已有滚动容器的页面应省略该参数，避免嵌套同方向的滚动区域。页签与列表同在一页时，建议在列表上方留出可横滑的标题区域，避免和行内滑动操作争用同一手势。

## 底部弹层与菜单

```scoop
private val open = state(false)
private val panel = OverlayHandle()
private val snap = DrawerHandle()

private fun details(content: View): View {
    val overlay = panel
    val drawer = snap
    return bottomSheet(open.binding(), content) {
        title("录音详情")
        trigger("查看详情")
        handle = Some(overlay)
        controller = Some(drawer)
        snapPoints = [DrawerSnapPoint.Length(260.0), DrawerSnapPoint.Fraction(1.0)]
    }
}
```

`bottomSheet` 使用 `drawer` 的滚动、拖动、关闭与焦点策略，固定从底部出现。默认显示手柄并让正文滚动。正文滚到顶部后，下拉才会拖动弹层。用 `snap.snapTo(1L)` 切换档位。停靠式软键盘覆盖窗口时，弹层为键盘预留空间，带高度或吸附档位的弹层会暂时展开。键盘收起后恢复原配置。悬浮键盘及未报告遮挡矩形的键盘不会额外改变弹层高度。

`bottomSheetMenu(open.binding(), "操作", actions) { trigger("更多") }` 接受与侧滑行相同的 `Array<MobileAction>`。用方向键在操作间移动焦点。关闭按钮、Escape 和外部点击会请求关闭，焦点按 `OverlayFocusOptions` 的设置恢复。

## 搜索选择器

```scoop
private val folder = state<String?>(None)
private val chooseFolder = state(false)

private fun destination(): View {
    val visible = chooseFolder.binding()
    val choices = [
        Choice(ViewKey.Text("team"), "team", "团队资料"),
        Choice(ViewKey.Text("local"), "local", "本地草稿")
    ]
    return bottomSheetSelect("导入位置", folder.binding(), choices) {
        open = Some(visible)
        searchable = true
        searchPlaceholder = "搜索文件夹"
        autoFocusSearch = true
    }
}
```

默认直接列出选项。启用搜索后，查询框和当前选择固定在标题区。默认对已提交文本做 Unicode 大小写折叠和子串匹配，`matches` 可换成应用自己的搜索规则。搜索只剩一个可用结果时可回车确认。选择成功后关闭，重开时清空搜索并回到列表顶部。只读绑定、禁用项与已经移除的键不会写回。

## 悬浮操作组

```scoop
private val expanded = state(false)

private fun withActions(body: View, create: () -> Unit !{Throw<Throwable>}): View {
    val visible = expanded.binding()
    val items = [MobileAction(ViewKey.Text("new"), "新建草稿") { create() }]
    return fab(body, items) {
        open = Some(visible)
        label = "新建"
        closeLabel = "收起新建菜单"
    }
}
```

把 `fab` 放在 `mobileLayout` 内的 `mobileScaffold` 正文区域，包住滚动容器即可浮在视口底部。若放在长列表里，按钮会随列表内容一起移动。外层布局已为安全区和键盘留白。默认直径 56，边距 16。可用 `atStart` 切换逻辑边，用 `bottomOffset` 避开额外工具栏。菜单以实际触发器为锚点，空间不足时自动翻转，超长列表可以滚动。

## 宿主返回键与验证

接入 [MobileBackDispatcher](LAYOUT.md#系统返回的接入) 后，BottomSheet、行菜单、搜索选择器、日期时间面板和 FAB 在打开时自动注册，系统返回会先请求关闭最上层弹层。未提供分派器时，应用可以手动决定关闭顺序。底部弹层、底部菜单和悬浮操作组可以持有独立的 `OverlayHandle`。当 `handle.isOpen` 为真时，可在系统返回回调中调用 `handle.requestClose()`。选择器可写入其外部 `open` 绑定。侧滑行用 `rows.close()`。宿主若已把返回事件映射成 Escape，应避免再次触发页面返回。

这些弹层由 Scoop UI 的窗口叠层绘制，范围限于当前窗口。原生系统模态界面的层级、平台边缘返回仲裁、输入法遮挡矩形和读屏行为需在目标设备验证。可在 [单元测试](../src/scoop.ui.mobile/tests/touch.scoop) 查看边界条件。公开交互参考包括 [SwipeableRow](https://heroui.pro/docs/native/components/swipeable-row)、[SwipeableTabs](https://heroui.pro/docs/native/components/swipeable-tabs)、[BottomSheet](https://heroui.com/en/docs/native/components/bottom-sheet)、[Select](https://heroui.com/en/docs/native/components/select) 与 [FAB](https://heroui.pro/docs/native/components/fab)。
