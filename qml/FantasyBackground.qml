pragma ComponentBehavior: Bound
import QtQuick
import EchoMusic.Theme
import EchoMusic.PluginSdk
import "Palette.js" as Palette

// 主背景：一层纯色兜底 + 一张静态星空底图 + 可选压暗 + 两条侧栏阴影。
//
// 星空/晨曦是打包进 assets/ 的静态图片（深色和浅色都按 preset 各一张），
// 不是 QML 里的逐帧星星动画。这样底景有星空层次，但窗口空闲时依然不重绘。
// 历史教训：早期这里是 3 团呼吸的柔光 + 84 颗闪烁的星 + 6 个漂浮的梦尘
// （约 91 个无限循环动画），在 180 Hz 屏上常驻 0.7 个 CPU 核。
Item {
    id: root

    required property EchoPluginContext plugin
    required property EchoPluginViewContext page
    required property AppearanceConfiguration configuration

    readonly property var s: configuration.values || ({})
    readonly property string preset: Palette.preset(root.s.preset)
    readonly property bool dark: Theme.store.dark
    readonly property real shade: Math.max(0, Math.min(1, Number(root.s.shade !== undefined ? root.s.shade : 24) / 100))
    readonly property string backgroundFile: Palette.backgroundImage(root.preset, root.dark)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? Palette.background(root.preset) : Theme.main
    }

    // 星空底图：静态资源，只在窗口尺寸/主题切换时重新铺设。
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/" + root.backgroundFile)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true
    }

    // 压暗，保证前景文字可读。静态图层，只有拖滑杆时才重绘。
    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#000000" : "#FFFFFF"
        opacity: root.dark ? root.shade * 0.6 : root.shade * 0.12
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
        opacity: root.dark ? 0.3 : 0.25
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
        opacity: root.dark ? 0.32 : 0.25
        z: 10
    }
}
