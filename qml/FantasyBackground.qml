pragma ComponentBehavior: Bound
import QtQuick
import EchoMusic.Theme
import EchoMusic.PluginSdk
import "Palette.js" as Palette

// 主背景：一层纯色 + 一层可选压暗 + 两条侧栏阴影。
//
// 历史教训：早期这里是 3 团呼吸的柔光 + 84 颗闪烁的星 + 6 个漂浮的梦尘
// （约 91 个无限循环动画）。Qt Quick 每帧都要重新求值动画、重建整窗场景图
// 并提交约 100 次半透明 draw call，在 180 Hz 屏上常驻 0.7 个 CPU 核。
// 改成纯色后整窗只在内容变化时重绘，空闲 CPU 约 3%。
Item {
    id: root

    required property EchoPluginContext plugin
    required property EchoPluginViewContext page
    required property AppearanceConfiguration configuration

    readonly property var s: configuration.values || ({})
    readonly property string preset: Palette.preset(root.s.preset)
    readonly property real shade: Math.max(0, Math.min(1, Number(root.s.shade !== undefined ? root.s.shade : 24) / 100))

    Rectangle {
        anchors.fill: parent
        color: Theme.store.dark ? Palette.background(root.preset) : "#EDE8F7"
    }

    // 压暗，保证前景文字可读。静态图层，只有拖滑杆时才重绘。
    Rectangle {
        anchors.fill: parent
        color: Theme.store.dark ? "#000000" : "#FFFFFF"
        opacity: Theme.store.dark ? root.shade * 0.6 : root.shade * 0.12
    }

    // 侧栏右缘的扩散阴影：从分隔线向右渐隐。
    Image {
        x: 230
        y: 40
        width: 30
        height: parent.height - 40
        source: Qt.resolvedUrl("../assets/shadow-sidebar-right.png")
        fillMode: Image.Stretch
        smooth: true
        opacity: Theme.store.dark ? 0.3 : 0.25
        z: 10
    }

    // 右上角圆角外侧的弧形阴影。
    Image {
        x: 150
        y: 0
        width: 96
        height: 96
        source: Qt.resolvedUrl("../assets/shadow-sidebar-corner.png")
        fillMode: Image.Stretch
        smooth: true
        opacity: Theme.store.dark ? 0.32 : 0.25
        z: 10
    }
}
