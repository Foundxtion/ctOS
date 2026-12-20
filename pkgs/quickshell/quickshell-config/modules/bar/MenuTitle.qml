import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// A title of the menu bar. Its menu is drawn by the popup overlay.
BarItem {
    id: root

    required property string name
    required property string screenName
    property string title: ""
    property bool bold: false
    property string icon: ""

    padding: Appearance.menuTitlePadding
    active: Panels.open === name && Panels.screen === screenName
    tracking: Panels.open !== "" && Panels.screen === screenName
    onClicked: Panels.toggle(name, screenName)
    onTrackedOver: Panels.show(name, screenName)
    Component.onCompleted: Panels.register(screenName, name, root, "left")

    Icon {
        visible: root.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: 16
        color: Wallpaper.barForeground
    }

    Label {
        visible: root.title !== ""
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        color: Wallpaper.barForeground
        font.weight: root.bold ? Font.Bold : Font.Medium
        elide: Text.ElideNone
    }
}
