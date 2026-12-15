pragma ComponentBehavior: Bound
import QtQuick
import EchoMusic.Theme
import EchoMusic.PluginSdk

// 播放键的悬停光晕。
//
// entry.mjs 通过 ui.parts 把这个组件以 background 层插进播放条里的
// 播放键（EchoIconButton，key = playerbar-action-play-toggle）。宿主按钮
// 自身的悬停逻辑、点击和缩放都不受影响，这里只在其背后加一团柔光。
// 鼠标悬停状态从 part.state.hovered 读取，由宿主公开状态快照驱动；
// 不悬停时整张图 visible=false，不产生绘制开销。
Item {
    id: root

    required property EchoPluginContext plugin
    required property EchoUiPartRef part

    // 只有当前启用的主题是本插件时才显示；切到内建主题或其他插件主题时不发光。
    readonly property string ownThemeKey: plugin.installationId + ":theme:echo-fantasy-theme"
    readonly property bool ownTheme: {
        const extensions = Theme.store.extensions;
        if (!extensions)
            return true;
        if (String(extensions.selectedTheme) === root.ownThemeKey)
            return true;
        const entry = extensions.theme;
        return entry !== null && entry !== undefined && String(entry.key) === root.ownThemeKey;
    }
    readonly property bool hovered: part && part.state ? part.state.hovered === true : false
    readonly property bool lit: root.ownTheme && root.hovered

    Image {
        id: glow
        anchors.centerIn: parent
        // 按钮约 38px；光晕直径约 2.25 倍，向四周柔化到透明。
        width: Math.max(parent.width, parent.height) * 2.25
        height: width
        source: Theme.store.dark ? "../assets/play-glow-dark.png" : "../assets/play-glow-light.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        opacity: root.lit ? 1 : 0
        visible: opacity > 0.001
        scale: root.lit ? 1 : 0.88
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.normalDuration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.normalDuration
                easing.type: Easing.OutCubic
            }
        }
    }
}
