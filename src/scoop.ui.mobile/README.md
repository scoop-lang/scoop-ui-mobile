# scoop.ui.mobile

用 Scoop UI 在 iOS、Android 和 HarmonyOS 上构建触摸优先的响应式页面。库依赖 `scoop.ui.component` 0.2.2 及其窗口、样式和绘制栈。由应用创建 UiHost、ThemeSource 和平台窗口。移动库本身不请求系统权限。

```scoop
import scoop.ui.*
import scoop.ui.mobile.*
import scoop.ui.component.*

private class Files(scope: ComponentScope) : Component(scope) {
    private val path = NavigationPath("资料库")
    public override fun render(): View = mobileLayout { info ->
        navigationStack(path, title = Some { name -> name }, backLabel = "返回") { name ->
            if (name == "资料库")
                button("打开收藏", { path.push("收藏"); Unit })
            else
                flowLayout {
                    spacing = info.gap
                    item(badge("播客"))
                    item(badge("会议纪要"))
                }
        }
    }
}
```

将 `mobileLayout` 放在窗口根部一次。窄屏可用 `navigationStack` 逐层进入，平板可用 `navigationSplitView` 同时呈现目录、列表和详情。自动布局使用逻辑尺寸和当前窗口的安全区。默认宽度小于 600 为 Compact，高度小于 480 为 Compact。组件所在的局部容器有更小的可用宽度时，使用 `adaptiveLayout`、`adaptiveGrid` 或 `flowLayout`。

- [布局、断点和导航](https://github.com/scoop-lang/scoop-ui-mobile/blob/main/docs/LAYOUT.md)
- [侧滑行、滑动页签、底部操作面板、筛选和悬浮按钮](https://github.com/scoop-lang/scoop-ui-mobile/blob/main/docs/TOUCH.md)
- [滚轮及日期时间](https://github.com/scoop-lang/scoop-ui-mobile/blob/main/docs/WHEELS.md)
- [设置行、数字键盘、滑动确认、比例计和实时图](https://github.com/scoop-lang/scoop-ui-mobile/blob/main/docs/CONTROLS.md)
- [可运行示例](https://github.com/scoop-lang/scoop-ui-mobile/tree/main/examples)

采用 MIT 或 Apache-2.0 双重许可。
