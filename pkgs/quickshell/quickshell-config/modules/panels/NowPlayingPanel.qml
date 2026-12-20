import QtQuick
import Quickshell.Widgets

import "root:/config"
import "root:/services"
import "root:/widgets"

// Now Playing (PAN-5).
Column {
    id: root

    width: parent ? parent.width : 276
    spacing: Appearance.panelSpacing

    readonly property var player: Media.player
    readonly property real length: player !== null && player.lengthSupported ? player.length : 0

    PanelTitle {
        width: root.width
        text: "Now Playing"
    }

    Row {
        width: root.width
        spacing: 12

        ClippingRectangle {
            width: 72
            height: 72
            radius: 10
            color: Appearance.toggleIdle
            Image {
                anchors.fill: parent
                visible: Media.artUrl !== ""
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(144, 144)
                asynchronous: true
            }
            Icon {
                anchors.centerIn: parent
                visible: Media.artUrl === ""
                name: "play"
                size: 24
                color: Appearance.textTertiary
            }
        }
        Column {
            width: parent.width - 84
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Label {
                width: parent.width
                text: Media.available && Media.title !== "" ? Media.title : "Not Playing"
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: Media.artist
                color: Appearance.textSecondary
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: root.player?.identity ?? ""
                font.pixelSize: Appearance.fontSizeSmall
                color: Appearance.textTertiary
            }
        }
    }

    // Position, when the player reports one.
    Rectangle {
        visible: root.length > 0
        width: root.width
        height: 4
        radius: 2
        color: Appearance.sliderTrack
        Rectangle {
            height: parent.height
            radius: parent.radius
            width: root.length > 0 ? parent.width * Math.max(0, Math.min(1, position.value / root.length)) : 0
            color: Appearance.sliderFill
        }
        // The position is not signalled; sample it while the panel is open.
        Timer {
            id: position
            property real value: root.player?.position ?? 0
            interval: 1000
            running: Media.playing
            repeat: true
            triggeredOnStart: true
            onTriggered: value = root.player?.position ?? 0
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 26
        opacity: Media.available ? 1 : 0.35

        component Control: Item {
            id: control
            property string icon: ""
            property real size: 20
            signal clicked
            width: 30
            height: 30
            Icon {
                anchors.centerIn: parent
                name: control.icon
                size: control.size
                opacity: controlArea.pressed ? 0.6 : 1
            }
            MouseArea {
                id: controlArea
                anchors.fill: parent
                enabled: Media.available
                onClicked: control.clicked()
            }
        }
        Control { icon: "backward"; onClicked: Media.previous() }
        Control { icon: Media.playing ? "pause" : "play"; size: 24; onClicked: Media.playPause() }
        Control { icon: "forward"; onClicked: Media.next() }
    }
}
