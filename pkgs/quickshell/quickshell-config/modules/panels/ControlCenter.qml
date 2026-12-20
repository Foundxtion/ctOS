import QtQuick
import Quickshell.Widgets

import "root:/config"
import "root:/services"
import "root:/widgets"

// Control Center (SPEC.md section 7.1).
Column {
    id: root

    width: parent ? parent.width : 296
    spacing: Appearance.tileGap

    readonly property real half: (width - Appearance.tileGap) / 2

    component Tile: Rectangle {
        radius: Appearance.tileRadius
        color: Appearance.tile
    }

    // One row of the connectivity tile: a round toggle, then a name and a
    // status that open the module's own panel (CC-1).
    component Link: Item {
        id: link
        property string title: ""
        property string status: ""
        property string icon: ""
        property bool on: false
        property bool usable: true
        property string panel: ""
        signal toggled

        width: parent.width
        height: 38

        RoundToggle {
            id: knob
            anchors.verticalCenter: parent.verticalCenter
            on: link.on
            icon: link.icon
            enabled: link.usable
            onClicked: link.toggled()
        }
        Column {
            anchors.left: knob.right
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            Label {
                width: parent.width
                text: link.title
                font.weight: Font.DemiBold
            }
            Label {
                width: parent.width
                text: link.status
                font.pixelSize: Appearance.fontSizeSmall
                color: Appearance.textSecondary
            }
        }
        MouseArea {
            anchors.left: knob.right
            anchors.right: parent.right
            height: parent.height
            enabled: link.panel !== ""
            onClicked: Panels.show(link.panel, Panels.screen)
        }
    }

    Row {
        spacing: Appearance.tileGap

        // ── CC-1 ──────────────────────────────────────────────────
        Tile {
            width: root.half
            height: links.height + 20

            Column {
                id: links
                x: 11
                y: 10
                width: parent.width - 22
                spacing: 2

                Link {
                    title: "Wi-Fi"
                    icon: Network.wifiEnabled ? "wifi-3" : "wifi-off"
                    on: Network.wifiEnabled
                    status: !Network.wifiEnabled ? "Off" : (Network.connectedSsid !== "" ? Network.connectedSsid : "Not Connected")
                    panel: "wifi"
                    onToggled: Network.toggleWifi()
                }
                Link {
                    title: "Bluetooth"
                    icon: Bluetooth.powered ? "bluetooth" : "bluetooth-off"
                    on: Bluetooth.powered
                    usable: Bluetooth.available
                    status: !Bluetooth.available ? "Not Available"
                          : !Bluetooth.powered ? "Off"
                          : Bluetooth.anyConnected ? Bluetooth.connectedDevices[0].name : "On"
                    panel: Bluetooth.available ? "bluetooth" : ""
                    onToggled: Bluetooth.togglePower()
                }
                Link {
                    title: "AirDrop"
                    icon: "airdrop"
                    on: AirDrop.on
                    usable: AirDrop.available
                    status: AirDrop.statusText
                    panel: "airdrop"
                    onToggled: AirDrop.toggle()
                }
            }
        }

        Column {
            spacing: Appearance.tileGap

            // ── CC-2 ──────────────────────────────────────────────
            Tile {
                width: root.half
                height: 58

                RoundToggle {
                    id: focusKnob
                    x: 11
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "moon"
                    on: Notifications.dnd
                    onColor: "#5E5CE6"
                    onClicked: Notifications.toggleDnd()
                }
                Column {
                    anchors.left: focusKnob.right
                    anchors.leftMargin: 9
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    Label {
                        width: parent.width
                        text: "Do Not Disturb"
                        font.weight: Font.DemiBold
                    }
                    Label {
                        text: Notifications.dnd ? "On" : "Off"
                        font.pixelSize: Appearance.fontSizeSmall
                        color: Appearance.textSecondary
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    z: -1
                    onClicked: Notifications.toggleDnd()
                }
            }

            // ── CC-3 ──────────────────────────────────────────────
            Row {
                spacing: Appearance.tileGap

                component Small: Tile {
                    id: small
                    property string icon: ""
                    property string caption: ""
                    signal clicked
                    width: (root.half - Appearance.tileGap) / 2
                    height: links.height + 20 - 58 - Appearance.tileGap
                    color: smallArea.pressed ? Appearance.pressFill : Appearance.tile

                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: small.icon
                            size: 20
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: small.caption
                            font.pixelSize: 10
                            color: Appearance.textSecondary
                        }
                    }
                    MouseArea {
                        id: smallArea
                        anchors.fill: parent
                        onClicked: small.clicked()
                    }
                }

                Small {
                    icon: "appearance"
                    caption: Appearance.dark ? "Dark" : "Light"
                    onClicked: Settings.appearance = Appearance.dark ? "light" : "dark"
                }
                Small {
                    icon: "camera"
                    caption: "Capture"
                    onClicked: Screenshot.capture("region")
                }
            }
        }
    }

    // ── CC-4 ──────────────────────────────────────────────────────
    Tile {
        visible: Brightness.available
        width: root.width
        height: 66

        Label {
            x: 13
            y: 10
            text: "Display"
            font.weight: Font.DemiBold
        }
        StyledSlider {
            id: brightnessSlider
            x: 12
            y: 33
            width: parent.width - 24
            from: 1
            to: 100
            value: Brightness.percent
            onMoved: v => {
                Feedback.quiet(700);
                Brightness.setPercent(Math.round(v));
            }
            Icon {
                anchors.centerIn: parent
                name: "sun"
                size: parent.height
                color: brightnessSlider.iconOverFill ? Qt.rgba(0, 0, 0, 0.6) : Appearance.textSecondary
            }
        }
    }

    // ── CC-5 ──────────────────────────────────────────────────────
    Tile {
        width: root.width
        height: 66

        Label {
            x: 13
            y: 10
            text: "Sound"
            font.weight: Font.DemiBold
        }
        StyledSlider {
            id: volumeSlider
            x: 12
            y: 33
            width: parent.width - 24 - 30
            from: 0
            to: 100
            value: Audio.muted ? 0 : Audio.volumePercent
            onMoved: v => {
                Feedback.quiet(700);
                Audio.setVolumePercent(Math.round(v));
            }
            Icon {
                anchors.centerIn: parent
                name: Audio.muted || Audio.volumePercent === 0 ? "speaker-mute" : "speaker-2"
                size: parent.height
                color: volumeSlider.iconOverFill ? Qt.rgba(0, 0, 0, 0.6) : Appearance.textSecondary
            }
        }
        RoundToggle {
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 33 - 1
            diameter: 24
            icon: "headphones"
            onClicked: Panels.show("sound", Panels.screen)
        }
    }

    // ── CC-6 ──────────────────────────────────────────────────────
    Tile {
        width: root.width
        height: 68

        ClippingRectangle {
            id: art
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            height: 44
            radius: 8
            color: Appearance.toggleIdle
            Image {
                anchors.fill: parent
                visible: Media.artUrl !== ""
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(88, 88)
                asynchronous: true
            }
            Icon {
                anchors.centerIn: parent
                visible: Media.artUrl === ""
                name: "play"
                size: 16
                color: Appearance.textTertiary
            }
        }
        Column {
            anchors.left: art.right
            anchors.leftMargin: 10
            anchors.right: transport.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Label {
                width: parent.width
                text: Media.available && Media.title !== "" ? Media.title : "Not Playing"
                font.weight: Font.DemiBold
                color: Media.available ? Appearance.textPrimary : Appearance.textSecondary
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: Media.artist
                font.pixelSize: Appearance.fontSizeSmall
                color: Appearance.textSecondary
            }
        }
        Row {
            id: transport
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            opacity: Media.available ? 1 : 0.35

            component Control: Item {
                id: control
                property string icon: ""
                property real size: 16
                signal clicked
                width: 22
                height: 22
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
            Control { icon: Media.playing ? "pause" : "play"; size: 18; onClicked: Media.playPause() }
            Control { icon: "forward"; onClicked: Media.next() }
        }
    }
}
