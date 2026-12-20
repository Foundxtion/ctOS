import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// A status item that opens a panel of the popup overlay.
BarItem {
    id: root

    required property string name
    required property string screenName
    property string icon: ""
    property real iconSize: Appearance.statusIconSize

    active: Panels.open === name && Panels.screen === screenName
    tracking: Panels.open !== "" && Panels.screen === screenName
    onClicked: Panels.toggle(name, screenName)
    onTrackedOver: Panels.show(name, screenName)
    Component.onCompleted: Panels.register(screenName, name, root, "right")

    Icon {
        visible: root.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: root.iconSize
        color: Wallpaper.barForeground
    }
}
