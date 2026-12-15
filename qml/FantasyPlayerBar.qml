pragma ComponentBehavior: Bound
import QtQuick
import EchoMusic.Theme
import EchoMusic.PluginSdk
import "Palette.js" as Palette

// 底部播放条：整条大圆角，左右两端各是一道半圆弧，只有右上是直角。
Item {
    id: root

    required property EchoPluginContext plugin
    required property EchoPluginViewContext page
    required property AppearanceConfiguration configuration

    readonly property var s: configuration.values || ({})
    readonly property bool dark: Theme.store.dark
    // 播放条高度约 88，半径取一半，左右两端就是完整半圆。
    readonly property int cornerRadius: 44

    // 左右各向外多探 6px，播放条贴在窗口底边。
    readonly property int barInset: -6
    // 正值向上移动，负值向下。
    readonly property int barOffsetY: 1

    readonly property color barColor: root.dark ? Palette.player(root.s.preset) : Theme.player
    readonly property color panelColor: root.dark ? Palette.sidebar(root.s.preset) : Theme.sidebar

    // 主界面的 PlayerBar.lyricStyle 为 false；播放页底部那条控制条为 true。
    // 播放页不画自己的底栏底色，让控件直接浮在页面背景上（与原版一致）。
    // 宿主没有在 SDK 里暴露这个标记，只能沿 parent 链找 PlayerBar 的属性。
    readonly property bool onPlaybackPage: {
        var node = root.parent;
        for (var depth = 0; depth < 8 && node; ++depth) {
            if (node.lyricStyle !== undefined)
                return node.lyricStyle === true;
            node = node.parent;
        }
        return false;
    }

    // 左下圆角外侧的三角空隙：用侧栏色垫底，圆弧外不再露出主背景。
    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.barInset
        anchors.bottomMargin: root.barInset
        width: root.cornerRadius
        height: root.cornerRadius
        color: root.panelColor
        transform: Translate { y: -root.barOffsetY }
        visible: !root.onPlaybackPage
    }

    Rectangle {
        id: bar

        anchors.fill: parent
        anchors.leftMargin: root.barInset
        anchors.rightMargin: root.barInset
        anchors.bottomMargin: root.barInset
        radius: root.cornerRadius
        color: root.barColor
        transform: Translate { y: -root.barOffsetY }
        visible: !root.onPlaybackPage

        // 右下角保持直角。
        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: root.cornerRadius
            height: root.cornerRadius
            color: root.barColor
        }

        // 侧栏右缘阴影在播放栏上的延续：左移 5px 藏到侧栏下面，高度与底栏一致。
        Image {
            x: -5
            y: -parent.height / 2 - 7
            width: 30
            height: parent.height + 10
            source: Qt.resolvedUrl("../assets/shadow-sidebar-right.png")
            fillMode: Image.Stretch
            smooth: true
            opacity: root.dark ? 0.45 : 0.12
            z: 1
        }

        // 顶部圆角阴影直接画在底栏内部，避免被宿主裁切；两端沿圆角弯。
        BorderImage {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 48
            source: Qt.resolvedUrl("../assets/shadow-bar-top-rounded-light.png")
            border.left: 44
            border.right: 44
            border.top: 0
            border.bottom: 0
            horizontalTileMode: BorderImage.Stretch
            verticalTileMode: BorderImage.Stretch
            smooth: true
            opacity: root.dark ? 0.18 : 0.10
            z: 3
        }

        // 左下圆角内侧的阴影：边界贴合圆弧，向右上渐隐。
        Image {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: 88
            height: 88
            source: Qt.resolvedUrl("../assets/shadow-corner-inside.png")
            fillMode: Image.Stretch
            smooth: true
            opacity: root.dark ? 0.40 : 0.12
            z: 2
        }
    }
}
