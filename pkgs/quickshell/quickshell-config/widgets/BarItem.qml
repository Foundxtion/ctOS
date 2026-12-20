import QtQuick

import "root:/config"
import "root:/services"

// One item of the menu bar: a menu title or a status item. The hit target is
// the full height of the bar; the highlight is a capsule (BAR-5).
Item {
    id: root

    default property alias content: row.data
    property bool active: false          // its menu or panel is open
    property bool tracking: false        // some menu of this bar is open (BAR-6)
    property int padding: Appearance.statusItemPadding
    property alias spacing: row.spacing

    signal clicked
    signal secondaryClicked
    signal trackedOver
    signal scrolled(int steps)

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Appearance.barHeight

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: Appearance.barItemHeight
        radius: Appearance.barItemRadius
        color: Wallpaper.barHighlight
        opacity: root.active || mouse.pressed ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: Appearance.animFast }
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 5
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? root.secondaryClicked() : root.clicked()
        onEntered: {
            if (root.tracking && !root.active)
                root.trackedOver();
        }
        onWheel: event => {
            const steps = event.angleDelta.y > 0 ? 1 : (event.angleDelta.y < 0 ? -1 : 0);
            if (steps !== 0)
                root.scrolled(steps);
        }
    }
}
