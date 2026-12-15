pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import EchoMusic.Theme
import EchoMusic.Controls
import EchoMusic.PluginSdk
import "Palette.js" as Palette

ColumnLayout {
    id: root

    required property EchoPluginContext plugin
    required property EchoPluginViewContext page
    required property AppearanceConfiguration configuration

    readonly property var s: configuration.values || ({})
    readonly property string preset: Palette.preset(root.s.preset)
    spacing: 14

    readonly property var fallback: ({ shade: 24 })

    function value(key) {
        const v = root.s[key];
        return (typeof v === "number" && isFinite(v)) ? v : (root.fallback[key] || 0);
    }

    function setValue(key, value) {
        if (!root.configuration.busy)
            root.configuration.patch({ [key]: value });
    }

    Label {
        Layout.fillWidth: true
        text: qsTr("三套底景配色，浅色会沿用同一套颜色并转浅。底景是星空，零常驻开销。")
        wrapMode: Text.WordWrap
        font: Theme.font(12, Theme.regularWeight)
        color: Theme.floatingSecondaryText
    }

    Label {
        Layout.topMargin: 2
        text: qsTr("夜色底景")
        font: Theme.font(13, Theme.semiboldWeight)
        color: Theme.floatingText
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        Repeater {
            model: Palette.PRESETS

            Column {
                id: card
                required property string modelData
                spacing: 6

                Rectangle {
                    width: 68
                    height: 46
                    radius: 10
                    border.width: root.preset === card.modelData ? 2 : 1
                    border.color: root.preset === card.modelData
                                  ? "#DCE8FF"
                                  : (Theme.store.dark ? "#2EFFFFFF" : "#2420304A")

                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Palette.cardTop(card.modelData) }
                        GradientStop { position: 1.0; color: Palette.cardBottom(card.modelData) }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 5
                        width: 16
                        height: 16
                        radius: 8
                        visible: root.preset === card.modelData
                        color: Palette.cardDot(card.modelData)

                        Text {
                            anchors.centerIn: parent
                            text: "✓"
                            font.pixelSize: 10
                            font.bold: true
                            color: "#0B1324"
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.setValue("preset", card.modelData)
                    }
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: card.modelData === "violet" ? qsTr("紫雾")
                          : card.modelData === "ocean" ? qsTr("深海") : qsTr("午夜")
                    font: Theme.font(11, Theme.regularWeight)
                    color: root.preset === card.modelData ? Theme.floatingText : Theme.floatingSecondaryText
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.topMargin: 2
        implicitHeight: 1
        color: Theme.floatingBorder
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 16

        Label {
            Layout.fillWidth: true
            text: qsTr("夜色浓度")
            font: Theme.font(13, Theme.regularWeight)
            color: Theme.floatingText
        }

        EchoSlider {
            Layout.preferredWidth: 190
            colors: Theme.floating
            from: 0
            to: 60
            stepSize: 1
            value: root.value("shade")
            enabled: !root.configuration.busy
            onPressedChanged: if (!pressed) root.setValue("shade", Math.round(value))
        }

        Label {
            Layout.preferredWidth: 38
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.value("shade")) + "%"
            font: Theme.font(12, Theme.regularWeight)
            color: Theme.floatingSecondaryText
        }
    }

    Label {
        Layout.fillWidth: true
        Layout.topMargin: 4
        text: qsTr("浅色时午夜转浅蓝、紫雾转浅紫、深海转浅青，底栏比侧栏再深一档；播放条始终为纯色、上方圆角，位置随主题固定。")
        wrapMode: Text.WordWrap
        font: Theme.font(11, Theme.regularWeight)
        color: Theme.floatingSecondaryText
        opacity: 0.8
    }
}
