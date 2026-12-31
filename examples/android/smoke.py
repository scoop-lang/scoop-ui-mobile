"""Exercise the installed Mobile Gallery on an unlocked, portrait phone emulator."""

import argparse
import re
import subprocess
import time
import xml.etree.ElementTree as ET

APP = "org.scooplang.mobilegallery"


def bounds(node):
    left, top, right, bottom = map(int, re.findall(r"-?\d+", node.get("bounds")))
    return left, top, right, bottom


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial", required=True, help="Serial from adb devices")
    options = parser.parse_args()

    def adb(*args):
        return subprocess.check_output(
            ["adb", "-s", options.serial, *map(str, args)], timeout=25
        )

    def locate(label):
        # Android appends a status line after the XML printed to /dev/tty.
        end = b"</hierarchy>"
        seen = []
        for _ in range(3):
            time.sleep(0.35)
            data, sep, _ = adb("exec-out", "uiautomator", "dump", "/dev/tty").partition(end)
            if not sep:
                continue
            seen = []
            for node in ET.fromstring(data + end).iter("node"):
                if node.get("package") != APP:
                    continue
                name = node.get("text") or node.get("content-desc") or ""
                if name:
                    seen.append(name)
                if name == label or name.startswith((label + " ", label + ",")):
                    return node
        raise RuntimeError(f"Could not find {label!r} in {seen!r}")

    def tap(label):
        left, top, right, bottom = bounds(locate(label))
        adb("shell", "input", "tap", (left + right) // 2, (top + bottom) // 2)

    def back():
        adb("shell", "input", "keyevent", 4)

    def drag(node, reverse=False):
        left, top, right, bottom = bounds(node)
        pad = (right - left) // 12
        start, end = left + pad, right - pad
        if reverse:
            # Start inside the tab content, clear of the floating action button.
            start, end = left + (right - left) * 3 // 4, start
        y = (top + bottom) // 2
        adb("shell", "input", "swipe", start, y, end, y, 450)

    adb("shell", "am", "start", "-S", "-W", "-n", APP + "/.MainActivity")
    tap("自适应布局")
    tap("打开收件箱")
    tap("所有录音")
    tap("春日街景")
    locate("录音详情")
    back()
    locate("周五例会")
    back()
    locate("个人收藏")
    back()
    locate("当前窗口")
    back()
    print("PASS navigation and split columns", flush=True)

    tap("手势与菜单")
    tap("添加录音")
    locate("导入一条示例")
    back()
    locate("添加录音")
    tap("设计评审的操作")
    locate("取消标记")
    back()
    locate("添加录音")
    drag(locate("Slide 1 of 3"), reverse=True)
    locate("1 条已标记录音")
    back()
    print("PASS overlay back order and swipeable tabs", flush=True)

    tap("日期与时间")
    tap("调整预约时间")
    locate("保存")
    back()
    locate("调整预约时间 2028-03-15")
    back()
    print("PASS date sheet cancellation", flush=True)

    tap("输入与监控")
    sampling = locate("实时采样")
    left, top, right, bottom = bounds(sampling)
    # Tap the label area instead of the switch itself. Expect one toggle.
    adb("shell", "input", "tap", left // 3, (top + bottom) // 2)
    if locate("实时采样").get("checked") != "false":
        raise RuntimeError("Sampling did not turn off")
    # Move within the viewport, away from the Android home gesture inset.
    x = (left + right) // 2
    _, _, _, anchor = bounds(locate("保留原始录音"))
    adb("shell", "input", "swipe", x, anchor, x, top, 500)
    tap("退格")
    tap("5")
    locate("0125")
    drag(locate("滑动确认编号"))
    locate("滑动确认编号, 已确认 0125")
    print("PASS field, keypad and slide confirmation", flush=True)


if __name__ == "__main__":
    main()
