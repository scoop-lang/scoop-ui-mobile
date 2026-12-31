# Scoop Mobile Gallery

[共享页面](gallery/src/main.scoop) 和 [三个移动宿主](.) 使用同一套组件。页面展示自适应布局、手势与菜单、日期时间、输入与监控。录音列表、存储、采样和上传均使用本地示例数据。示例不申请录音权限。

在仓库根运行下列命令。工具链版本见 [scoop-version](../.github/scoop-version)。首次构建需要联网获取已发布的 UI 依赖。

## 快速检查

```sh
scoop test src/scoop.ui.mobile --release
scoop run examples/preview --release
```

[桌面预览](preview/src/main.scoop) 初始为 390 × 844 逻辑单位。拖动窗口宽度查看目录如何变为侧栏。选择“自适应布局 → 打开收件箱”，再选择文件夹和录音，可以观察嵌套导航。测试完成后关闭窗口退出。

## iOS

```sh
scoopup target add aarch64-apple-ios-sim
scoopup target add aarch64-apple-ios
scoop check examples/ios --target aarch64-apple-ios-sim --release
scoop check examples/ios --target aarch64-apple-ios --release
```

已包含 [Xcode 工程](ios/App.xcodeproj)，可选择 App scheme 和 arm64 模拟器运行。需要完整 Xcode 和 `scoop-ios`，后者负责构建并嵌入 ScoopApp.framework。若工具分开安装，可在未纳入版本控制的 `examples/ios/Local.xcconfig` 中设置 `SCOOP_TOOLCHAIN_ROOT` 为含 `commands/scoop-ios` 的目录，`SCOOP_SYSROOT` 为 `scoopup show` 显示的 Root，`SCOOP_EXECUTABLE` 为该 Root 下的 `bin/scoop`。真机另需开发团队和可签名的 bundle id。

```sh
xcodebuild -project examples/ios/App.xcodeproj -scheme App -configuration Release \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$PWD/target/iphone" build
```

在已启动的 iPhone 模拟器上安装并运行界面测试。将 `DEVICE` 设为目标模拟器的 UDID，建议使用 iPhone 17。测试会旋转屏幕，检查录音详情、分栏与逐级返回，打开菜单和预约面板，截图保留在测试结果中。

```sh
xcrun simctl list devices booted
xcrun simctl install "$DEVICE" target/iphone/Build/Products/Release-iphonesimulator/App.app
xcodebuild -project examples/ios/Tests/Interaction.xcodeproj -scheme Interaction \
  -destination "platform=iOS Simulator,id=$DEVICE" -derivedDataPath "$PWD/target/ios-tests" \
  -parallel-testing-enabled NO test
```

## Android

```sh
scoopup target add aarch64-linux-android
scoop check examples/android --target aarch64-linux-android --release
```

[打包脚本](android/build.py) 使用 Python 3、JDK 17+、Android SDK 36、Build Tools 36.0.0、NDK 30.0.16248370。设置 `ANDROID_HOME`，将 JDK 的 bin 加入 PATH。脚本从同级 `../scoop-ui/src/scoop.window/native/android` 读取窗口的 Java 视图和 JNI 头文件。也可将 `SCOOP_WINDOW_ANDROID` 指向 [scoop.window 的 Android 目录](https://github.com/scoop-lang/scoop-ui/tree/3502a30b4d390b864fd54e79f2dae06076007c4a950cb8020cc312e69fc0ddfc/src/scoop.window/native/android)。库及共享页面的构建无需这份检出。

```sh
python3 examples/android/build.py
# 在已启动的 ARM64 Android 模拟器上安装并打开
python3 examples/android/build.py --run --serial emulator-5554
```

产物在 `target/android-mobile-gallery/scoop-mobile-gallery.apk`，应用 ID 为 `org.scooplang.mobilegallery`。本地调试签名文件留在被忽略的 target 中。示例最低 API 为 30，使用 OpenGL ES 3。

在解锁的竖屏手机模拟器上，安装示例后可用下列命令重启本示例并验证目录、分栏、浮层返回、横滑、日期取消、整行设置、数字键盘与滑动确认。使用默认显示和字体大小，让数字键盘首行出现在视口内。脚本按 Android 辅助功能树定位控件。

```sh
python3 examples/android/smoke.py --serial emulator-5554
```

## HarmonyOS

```sh
scoopup target add aarch64-unknown-linux-ohos
scoop check examples/hmos --target aarch64-unknown-linux-ohos --release
```

[鸿蒙工程](hmos/hmos) 使用 ArkUI XComponent 和原生窗口桥接。安装 `scoop-hmos` 和 HarmonyOS Command Line Tools，在无中文字符的工程路径中设置 `SCOOP_HMOS_HOME` 为该工具目录。将设备地址替换为当前模拟器的地址。

```sh
scoop hmos run examples/hmos --profile release --no-sign --device 127.0.0.1:5555
```

真机调试使用本地签名配置，去掉 `--no-sign`。交叉检查只验证 Scoop 和依赖，ArkTS、原生窗口桥及安装包需要平台 SDK 才能构建。

## 宿主边界

UiHost 负责窗口、布局和辅助功能。Android 与 HarmonyOS 的示例把系统返回传给当前场景的 `MobileBackDispatcher`。iOS 提供导航栏和底部面板交互，系统导航控制器、边缘返回手势和原生模态视图由宿主决定。硬件辅助功能、系统键盘和边缘手势需要结合目标设备验证。
