# Scoop UI Mobile

[![CI](https://github.com/scoop-lang/scoop-ui-mobile/actions/workflows/ci.yml/badge.svg)](https://github.com/scoop-lang/scoop-ui-mobile/actions/workflows/ci.yml)

面向 iOS、Android 和 HarmonyOS 的 Scoop UI 组件与自适应布局。同一份页面可以在手机、平板、折叠屏和多窗口中运行。布局读取当前窗口或父容器提供的空间，应用可注入断点和主题。

## 在本地试用

`scoop:scoop.ui.mobile` 初始版本为 0.1.0。发布前请在应用的 `Cone.toml` 中用相对路径引用 [库目录](src/scoop.ui.mobile)。下例假定应用目录与本仓库同级。

```toml
[dependencies]
"scoop:scoop.ui.mobile" = { version = "0.1.0", path = "../scoop-ui-mobile/src/scoop.ui.mobile" }
"scoop:scoop.ui" = "0.2.0"
"scoop:scoop.ui.style" = "0.2.0"
"scoop:scoop.ui.component" = "0.2.2"
```

[Scoop Mobile 示例应用](examples) 包含布局、录音列表、预约时间和备份监控四个入口，使用本地示例数据。桌面预览可拖动窗口边缘测试不同尺寸。移动宿主构建方法见[运行指南](examples/README.md)。

```sh
scoop test src/scoop.ui.mobile --release
scoop run examples/preview --release
```

## 模拟器实测

下图依次为 iOS 深色模式、Android 竖屏流式布局和日期时间面板。横屏平板上，列表与详情可以同时显示。

<p>
  <img src="docs/images/ios-dark.png" height="430" alt="iOS 深色模式下的组件入口">
  <img src="docs/images/android-layout.png" height="430" alt="Android 手机上的紧凑网格和自动换行标签">
  <img src="docs/images/android-date.png" height="430" alt="Android 日期时间滚轮和底部操作栏">
</p>

<img src="docs/images/android-tablet.png" width="650" alt="Android 平板窗口上的分栏、四列网格和单行标签">

## 组件

| 使用场景 | 组件与示例 |
| --- | --- |
| [响应式布局](docs/LAYOUT.md) | mobileLayout、mobileScaffold、adaptiveLayout、adaptiveGrid、flowLayout |
| [页面导航](docs/LAYOUT.md#导航与保留状态) | NavigationPath、navigationStack、navigationBar、navigationSplitView |
| [手势和浮层](docs/TOUCH.md) | SwipeableRow、SwipeableTabs、BottomSheet、FAB，另有底部操作菜单、单选及搜索 |
| [日期和时间](docs/WHEELS.md) | WheelPicker、WheelPickerGroup、WheelTimePicker、WheelDateTimePicker、DateTimePicker |
| [输入与监控](docs/CONTROLS.md) | ControlField、NumberPad、SlideButton、StackedMeter、LiveChart |

基础控件、样式、窗口和绘制来自 [scoop-ui](https://github.com/scoop-lang/scoop-ui)。应用负责创建窗口与 ThemeSource，保管导航状态和数据。示例展示了窗口生命周期、中文标题、逻辑方向和滚动内容的组合方式。

## 维护

[CI](.github/workflows/ci.yml) 在 PR 和 main 上检查 arm64 iOS 设备及模拟器、Android、HarmonyOS 的库、测试与 Gallery 入口，另行在 macOS 运行测试、检查格式、构建预览。打包任务在本地模拟存储上验证候选包的索引、重复上传和版本冲突。详见[发布流程](docs/RELEASE.md)。

采用 [MIT](LICENSE-MIT) 或 [Apache-2.0](LICENSE-APACHE) 双重许可。平台示例的宿主代码改编自同一许可下的 [Scoop UI Gallery](https://github.com/scoop-lang/scoop-ui/tree/3502a30b4d390b864fd54e79f2dae06076007c4a950cb8020cc312e69fc0ddfc/src/scoop.ui.component/examples/shadcn)。
