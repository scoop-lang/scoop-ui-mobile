# 移动端输入与数据控件

[录音备份示例](../examples/gallery/src/controls.scoop) 把五个控件放在同一个可滚动页面中。打开“实时采样”会生成模拟数据，修改“保留原始录音”会改变存储占比。页面不读取录音，也不发起上传。

在挂载期间绑定 Scoop UI 的 `ThemeSource`。在组件实例上保存 `state(...)` 和 `LiveChartState`，保证重绘、横竖屏切换时保留输入与历史。下面的示例使用 `scoop.ui.*`、`scoop.ui.component.*` 和 `scoop.ui.mobile.*`。在列表里按业务对象提供稳定的 `key`，例如 `ViewKey.Text(fileId)`。

## ControlField

`controlField` 把标题、说明、错误提示和末端控件放进同一个操作行。行高至少为 48 个逻辑单位，行内文字可以换行。默认使用开关，复选框适合多选设置。

```scoop
private val keepOriginal = state(true)

public override fun render(): View = controlField(
    "保留原始录音",
    keepOriginal.binding(),
    description = Some("关闭后只保留压缩副本"),
    indicator = ControlIndicator.Checkbox
)
```

点击文字或留白会将焦点交给末端控件并切换一次。直接点开关或复选框时由它自己处理，整行点击区处于它的后方。键盘和读屏共用这个控件的焦点、名称和勾选状态。可传入 `focus`、`enabled = false` 或 `error = Some("…")`。

## NumberPad

`numberPad` 是固定三列的 3×4 键盘。绑定使用字符串，保留前导零，父组件决定如何显示输入。键盘不创建系统文本输入框。按键最小高度为 48 个逻辑单位，行列间距均为 8。

```scoop
private val code = state("")
private val submitted = state("")

public override fun render(): View = numberPad(
    code.binding(),
    maxLength = Some(4L),
    action = NumberPadAction.Clear("清空"),
    onComplete = { value -> submitted.value = value },
    onCancel = Some { code.value = "" }
)
```

- 左下角支持 `Clear("清空")`、`Decimal(".")`、`Decimal(",")`、`Custom("取消", callback)` 和 `Spacer`。更改 `backspaceLabel` 可替换退格键文字。
- 小数点开头自动补零。重复小数点、超过上限的按键不写入绑定。长度包括分隔符。只有新增字符使长度达到上限且绑定接受写入时才调用 `onComplete`。退格后可以再次完成。
- 点击退格删除一个字符，触摸长按退格清空。硬件键盘支持数字、句点、逗号、Backspace 和 Delete。Escape 调用宿主传入的 `onCancel`，是否保留输入由宿主决定。
- Tab 进入按键网格，方向键移动焦点，空格或 Enter 激活当前按键。数字的物理键序在 RTL 页面保持不变。

## SlideButton

`slideButton` 适合需要明确确认的动作。父组件持有完成状态。绑定接受 `true` 后，组件调用一次 `onComplete` 并停止接收确认操作。宿主写入 `false` 可开启下一次操作。

```scoop
private val confirmed = state(false)

public override fun render(): View = slideButton(
    "滑动确认编号", confirmed.binding(),
    labels = SlideButtonLabels(completed = "已确认")
)
```

从起始滑块沿阅读方向拖动，松手时达到行程的 85% 即确认。到达阈值后箭头变成勾号。`threshold` 可设为大于 0 且不超过 1 的比例。RTL 页面从右往左滑动。中途退回、纵向离开轨道、失焦、方向改变、手势取消或按 Escape 都不会提交。减少动态效果开启时取消操作直接归位。

用户也可点击一次，看到确认提示后在 5 秒内再点击一次。键盘空格、Enter 和读屏激活使用同一流程。宽度低于 160 个逻辑单位时保留点按路径，隐藏滑块。可用 `SlideButtonLabels` 替换各状态文案。

## StackedMeter

`stackedMeter` 使用主题图表色，可通过 `MeterSegment` 的第三个参数覆盖某一段的颜色。图例与轨道颜色一致，RTL 时从右侧起排。读屏可获得包含各项文字和值的摘要。

```scoop
val meter = stackedMeter(
    "本地存储  ·  32 GB",
    [MeterSegment("录音", 18.0), MeterSegment("缓存", 4.0)],
    capacity = Some(32.0),
    format = Some { value, _ -> value.toLong().toString() + " GB" }
)
```

未传入 `capacity` 时按总量分配。指定正的有限容量时，分母取总量与容量中的较大值，剩余容量留空。负值与非有限值按零计算，零值条目仍可在图例中显示。默认按百分比显示，`format` 依次接收清理后的原值和 0 到 1 的占比。`height` 仅调整轨道高度，`showLegend = false` 可隐藏图例。

## LiveChart

`liveChart` 绘制单条时间序列，时间始终向右增长。图表按样本时间戳平移，新样本抵达时更新。应用负责采样和资源生命周期。以下示例在 UI 线程收到样本后调用 `receive`。

```scoop
private val data = LiveChartState(capacity = 240L, windowMillis = 30000L)

fun receive(elapsedMillis: Long, speed: Double): Boolean =
    data.append(elapsedMillis, speed)

public override fun render(): View = liveChart(
    "上传速度",
    data,
    domain = ChartDomain.Fixed(0.0, 8.0),
    formatValue = { value -> value.toString() + " MB/s" },
    formatTime = { time -> (time / 1000L).toString() + " s" }
)
```

- `capacity` 是环形缓存最多保留的样本数，默认 1000。按最高采样频率和历史回看时长设置容量。覆盖最旧样本时，指向被覆盖样本的游标会清除。
- `windowMillis` 是可见时间跨度，默认 30000 毫秒。时间戳必须非负且单调不减。同时间戳替换最后一个样本。倒序、负时间或非有限值返回 `false`，原数据保持不变。
- `window()` 返回包含两端样本的快照。开始采样时，时间窗左端可能小于零。默认纵轴适配可见数据，常量序列居中。也可用 `ChartDomain.Fixed` 设定上下限，超出范围的点显示在边缘，读数仍为原值。
- 在曲线上点按或横拖，会锁定时间窗，按实际时间寻找最近样本。等距时取较早者。十字线和标题显示选中读数。横拖下方时间轴或使用“较早”“较晚”浏览历史。竖滑交给外层滚动页面。
- 左右方向键逐点查看，Home 跳到最早保留的样本，Page Up 和 Page Down 平移一整窗。End、Escape 或“回到实时”恢复跟随。读屏可使用增减动作逐点查看。按钮与空状态可通过 `LiveChartLabels` 本地化。
- 代码可调用 `pause()`、`resume()`、`panBy(deltaMillis)`、`inspect(fraction)`、`select(index)` 和 `clear()`。暂停浏览时仍能追加样本。`latest` 始终表示最新样本，`window().selected` 表示锁定的读数。
- 后台采样回调应通过 `scope.dispatch` 切回 UI 线程再追加。示例使用组件作用域的定时器，在窗口不可见或被遮挡时暂停，卸载时由作用域回收。

## 验证与参考

[单元测试](../src/scoop.ui.mobile/tests/controls.scoop) 覆盖绑定写入、键盘编辑、滑动阈值与方向、比例归一化、流式缓存、时间轴和读数。设备验收还应在 iOS、Android、HarmonyOS 上分别检查滚动冲突、系统手势取消、字体放大、横竖屏、浅深主题及平台读屏操作。

公开交互参考包括 [ControlField](https://heroui.com/en/docs/native/components/control-field)、[NumberPad](https://heroui.pro/docs/native/components/number-pad)、[SlideButton](https://heroui.pro/docs/native/components/slide-button)、[StackedMeter](https://heroui.pro/docs/native/components/stacked-meter) 和 [LiveChart](https://heroui.pro/docs/native/components/live-chart)。控件使用 Scoop UI 的公开绑定、输入、语义和绘图接口实现。
