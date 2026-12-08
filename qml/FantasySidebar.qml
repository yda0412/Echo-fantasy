pragma ComponentBehavior: Bound
import QtQuick
import EchoMusic.Theme
import EchoMusic.PluginSdk
import "Palette.js" as Palette

// 左侧栏：不透明、比主区略浅，只有右上角圆角。
//
// 关于 shell 的垂直分隔线（objectName: sidebarBoundary）：
// 梦幻主题在侧栏右缘画了扩散阴影，那条 1px 的 Theme.subtleBorder 分隔线压在
// 阴影上会显出一条生硬的竖线，所以这里把它藏掉。
//
// 做法：向上找到承载分隔线的父容器（它是 Sidebar 的兄弟，不在侧栏内部，也没法
// 从被裁剪的侧栏里盖住），把 visible 置 false；本组件销毁（切回别的主题）时
// 还原。只在创建时执行一次，没有定时器、没有轮询。
//
// 为什么不用早先的 ui.parts 贡献项 + 500ms 轮询：实测只要 shell 布局里多一个
// 贡献 item，即使 0×0、visible=false、内部什么都不做，整窗空闲时也会持续重绘
// （约 2~5 fps）；删掉贡献项后空闲帧数回到 0。这里借宿主题本来就会挂载的
// 组件做一次赋值，不新增任何常驻 item。
Item {
    id: root

    required property EchoPluginContext plugin
    required property EchoPluginViewContext page
    required property AppearanceConfiguration configuration

    property var boundary: null

    function hideBoundary() {
        var node = root;
        for (var depth = 0; depth < 8 && node; ++depth) {
            node = node.parent;
            if (!node)
                break;
            for (var i = 0; i < node.children.length; ++i) {
                var child = node.children[i];
                if (child && child.objectName === "sidebarBoundary") {
                    root.boundary = child;
                    child.visible = false;
                    return;
                }
            }
        }
    }

    // 分隔线在 Sidebar 之后创建，onCompleted 时还不存在，推迟一轮事件循环。
    Component.onCompleted: Qt.callLater(root.hideBoundary)
    Component.onDestruction: if (root.boundary) root.boundary.visible = true

    readonly property var s: configuration.values || ({})
    readonly property int cornerRadius: 40
    readonly property color panelColor: Theme.store.dark ? Palette.sidebar(root.s.preset) : Theme.sidebar

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: root.panelColor
    }

    // 补掉圆角矩形留下的三个直角缺口，右上是唯一的圆角。
    Rectangle {
        width: root.cornerRadius
        height: root.cornerRadius
        anchors.left: parent.left
        anchors.top: parent.top
        color: root.panelColor
    }
    Rectangle {
        width: root.cornerRadius
        height: root.cornerRadius
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        color: root.panelColor
    }
    Rectangle {
        width: root.cornerRadius
        height: root.cornerRadius
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        color: root.panelColor
    }
}
