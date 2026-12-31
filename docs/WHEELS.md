# 滚轮与日期时间

`scoop.ui.mobile` 提供五个视图入口。页面拥有绑定的业务值，组件保存滚动位置、输入状态与抽屉草稿。将 `state(...)` 放在组件字段中，避免在 `render()` 里重新创建。

| 入口 | 用途 | 写入时机 |
| --- | --- | --- |
| `wheelPicker` | 单列选项 | 实时写入从 0 开始的 `Long` 下标，停稳后调用 `onValueCommit` |
| `wheelPickerGroup` | 独立或联动的多列选项 | 实时更新各列，全部停稳后一次返回声明顺序的下标数组 |
| `wheelTimePicker` | 每日提醒、营业时间 | 实时写入 `LocalTime`，停稳后返回完整时间 |
| `wheelDateTimePicker` | 页面内编辑预约 | 实时写入 `LocalDateTime`，停稳后返回完整日期时间 |
| `dateTimePicker` | 点击字段打开底部抽屉 | 滚动时只修改草稿，确认后更新绑定并调用 `onConfirm` |

## 单列和组合

以下片段使用 `scoop.ui.*`、`scoop.ui.mobile.*`、`scoop.datetime.*` 和 `scoop.ui.component.TimePickerClock`。应用应在 UI 挂载时提供 `ThemeSource`，也可在 `WheelOptions` 中设置 `theme` 和 `fonts`。

```scoop
private val repeat = state(1L)
private val hours = state(0L)
private val quarters = state(2L)
private val totalMinutes = state(30L)

private fun frequency(): View = wheelPicker(
    WheelColumn("重复", repeat.binding(), ["一次", "每天", "工作日"])
)

private fun duration(): View = wheelPickerGroup(
    [
        WheelColumn("小时", hours.binding(), 13L) { i -> i.toString() + " 小时" },
        WheelColumn("分钟", quarters.binding(), ["00", "15", "30", "45"])
    ],
    WheelOptions(visibleCount = 3L)
) { indices ->
    totalMinutes.value = 60L * indices[0L] + 15L * indices[1L]
}
```

同组列名应唯一且非空，读屏也使用这些名称。每列至少有一项，绑定必须指向有效下标。传入 `count` 和格式化函数时只计算屏幕附近及读屏需要的标签，适合长列表。选项联动时，在同一次状态更新中调整关联列下标，再用新数据渲染。视图会把受影响的列重新对准选中带。

`weight` 是各列分配可用宽度的比例，默认等宽。列按布局方向排列，回调顺序保持不变。在后一列传入 `separator = WheelSeparator.Colon` 或 `WheelSeparator.Slash`，可在选中行显示时分或日期分隔符。默认展示五行，`visibleCount` 可设为大于等于三的奇数。`itemHeight` 默认 44 个逻辑单位，随主题正文字号放大，最小行高为 44。外层可限制整体高度，选中行始终居中。用 `enabled = false` 禁止编辑，`onScrollingChange` 可在滚动和吸附期间暂停提交按钮。

## 预约和每日提醒

```scoop
private val alarm = state(LocalTime(8, 15))
private val booking = state(LocalDateTime(2028, 2, 29, 9, 30))
private val range = WheelDateTimeRange(
    LocalDateTime(2027, 1, 1, 8, 0),
    LocalDateTime(2029, 12, 31, 18, 0),
    minuteStep = 5
)

private fun reminder(): View = wheelTimePicker(
    alarm.binding(), minuteStep = 5, clock = TimePickerClock.Hour12
)

private fun inlineBooking(): View = wheelDateTimePicker(
    booking.binding(), range,
    WheelDateTimeOptions(columns = WheelDateColumns.YearMonthDay)
)

private fun bookingField(): View = dateTimePicker(booking.binding(), range) {
    title = "预约时间"
    confirmLabel = "保存"
    cancelLabel = "取消"
    onConfirm = { value -> println(value) }
}
```

- 默认用一列显示完整日期，按日滚动。跨年跨度较大时，选用 `YearMonthDay` 分列编辑。1 月 31 日切到 2 月会落在当月最后一天，闰日切到平年会落在 2 月 28 日。
- `WheelLabels` 支持替换列名、上午与下午文案和日期格式。字段上的 `format` 可独立控制触发器文案。12 小时制会将午夜和正午分别显示为上午 12 点和下午 12 点，绑定仍使用 24 小时制。
- 两端均包含在允许范围内。日期时间表示本地民用时间，精确到分钟，不隐式换算时区或处理夏令时。每日时间的上下限在同一天内。日期时间的上下限约束完整时间点，中间日期可选择全天。
- 分钟步长为 1 到 59，每小时从 0 重新计步。例如 09:07 到 10:22、步长 15 时，首尾可选值为 09:15 和 10:15。反向范围、整段没有可选分钟、带秒或纳秒的边界、越界或无法精确表示的初值会抛出 `IllegalArgumentException`。可用 `range.accepts(value)` 检查，或显式调用 `range.constrain(value)` 向下取整并限制在 `first` 与 `last` 之间。
- 抽屉的取消按钮、遮罩、Esc 和拖动顶部把手关闭均丢弃草稿，`onCancel` 只触发一次。确认等待所有滚轮吸附完成。如果绑定拒绝新值，抽屉继续显示，可通过 `rejectedLabel` 自定义提示。

## 操作与检查

上下滑动或使用滚轮切换选项，点击可见行可直接选中。Tab 逐列移动焦点，方向键 ↑ 和 ↓ 移动一项，Page Up 和 Page Down 移动一屏，Home 和 End 定位到首尾。每列发布一个可调节的滑块语义节点，提供当前文本、增加、减少和设置数值操作。Apple 平台将当前选项作为文本值供 VoiceOver 朗读。Android 与 HarmonyOS 将当前选项写入可访问名称，用数值范围表达行号。滚动遵循系统减少动态效果的偏好。

[Gallery 示例](../examples/gallery/src/wheels.scoop) 将分列的预约时间和抽屉字段绑定到同一个值，并演示只在多列停稳后更新的专注时长。检查时可在 2028 年 2 月 29 日切换至 2029 年，打开抽屉修改并取消，再对照页面中已保存的值。

设计参考了 [HeroUI Native 公开发布说明](https://heroui.pro/docs/native/releases/beta-4) 中的选中带、日期列及停稳提交方式。滚动、语义树与抽屉使用 Scoop UI 公开接口。
