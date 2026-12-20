import QtQuick

import "root:/config"

// A macOS menu (SPEC.md section 6). `items` is a list of
//   { text, shortcut, enabled, checked, action }   a row
//   { separator: true }                            a line
//   { text, note: true }                           a secondary, inert row
Column {
    id: root

    property var items: []
    signal activated(var action)

    readonly property bool checkable: items.some(i => i.checked !== undefined)
    readonly property int gutter: checkable ? 18 : 0

    spacing: 0
    width: Math.max(200, implicitWidth)

    Repeater {
        model: root.items

        Item {
            id: row
            required property var modelData
            readonly property bool separator: modelData.separator === true
            readonly property bool note: modelData.note === true
            readonly property bool usable: !separator && !note && modelData.enabled !== false
            readonly property bool hot: usable && area.containsMouse

            width: root.width
            implicitWidth: separator ? 0 : root.gutter + label.implicitWidth + (shortcut.visible ? shortcut.implicitWidth + 28 : 0) + 20
            implicitHeight: separator ? 11 : (note ? 20 : Appearance.menuItemHeight)

            Rectangle {
                visible: row.separator
                anchors.verticalCenter: parent.verticalCenter
                x: 8
                width: parent.width - 16
                height: 1
                color: Appearance.separator
            }

            Rectangle {
                anchors.fill: parent
                visible: row.hot
                radius: Appearance.menuItemRadius
                color: Appearance.accent
            }

            Icon {
                visible: !row.separator && row.modelData.checked === true
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                name: "check"
                size: 12
                color: row.hot ? Appearance.textOnAccent : Appearance.textPrimary
            }

            Label {
                id: label
                visible: !row.separator
                x: 10 + root.gutter
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.text ?? ""
                font.pixelSize: row.note ? Appearance.fontSizeSmall : Appearance.fontSizeMenu
                color: row.hot ? Appearance.textOnAccent
                     : row.note ? Appearance.textSecondary
                     : row.usable ? Appearance.textPrimary : Appearance.textTertiary
                elide: Text.ElideNone
            }

            Label {
                id: shortcut
                visible: !row.separator && (row.modelData.shortcut ?? "") !== ""
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.shortcut ?? ""
                font.pixelSize: Appearance.fontSizeMenu
                color: row.hot ? Qt.rgba(1, 1, 1, 0.8)
                     : row.usable ? Appearance.textSecondary : Appearance.textTertiary
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                enabled: row.usable
                onClicked: root.activated(row.modelData.action)
            }
        }
    }
}
