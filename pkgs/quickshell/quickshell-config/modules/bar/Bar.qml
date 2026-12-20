import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

import "root:/config"
import "root:/services"
import "root:/widgets"
import "root:/modules/menus"

// The menu bar (SPEC.md section 5): one per screen.
Scope {
    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen
            required property var modelData

            PopupOverlay {
                screen: perScreen.modelData
                screenName: perScreen.modelData.name
            }

        PanelWindow {
            id: bar
            screen: perScreen.modelData

            readonly property string screenName: perScreen.modelData.name

            WlrLayershell.namespace: "ctos-shell:bar"
            // Fields inside panels (the Wi-Fi password) need the keyboard;
            // OnDemand takes it only while something asks for it.
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: Appearance.barHeight
            exclusiveZone: Appearance.barHeight
            color: "transparent"

            // BAR-2: translucent style only. The transparent style has no
            // backdrop at all.
            Rectangle {
                anchors.fill: parent
                visible: Settings.barStyle === "translucent"
                color: Appearance.barTint
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Appearance.glassOuterEdge
                }
            }

            WallpaperProbe {
                visible: perScreen.modelData === Quickshell.screens[0]
            }

            // A click on the empty part of the bar closes whatever is open.
            MouseArea {
                anchors.fill: parent
                onPressed: Panels.close()
            }

            Item {
                id: barContent
                anchors.fill: parent
                anchors.leftMargin: Appearance.barSidePadding
                anchors.rightMargin: Appearance.barSidePadding

                // BAR-4: over bare wallpaper the content carries a soft shadow.
                layer.enabled: Settings.barStyle === "transparent"
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: Wallpaper.lightForeground ? 0.30 : 0.0
                    shadowBlur: 0.35
                    shadowVerticalOffset: 0.5
                    autoPaddingEnabled: true
                }

                // ── Left: logo, application, menus ────────────────
                Row {
                    id: leftSide
                    anchors.left: parent.left

                    MenuTitle {
                        name: "system"
                        screenName: bar.screenName
                        icon: Settings.logoIcon
                    }
                    MenuTitle {
                        id: appTitle
                        name: "app"
                        screenName: bar.screenName
                        title: Hypr.appName
                        bold: true
                    }
                    Repeater {
                        model: Menus.names
                        MenuTitle {
                            required property string modelData
                            // BAR-13: titles that would run into the status
                            // items are dropped from the right.
                            visible: x + implicitWidth <= barContent.width - rightSide.width - 24
                            name: modelData
                            screenName: bar.screenName
                            title: Menus.titles[modelData]
                        }
                    }
                }

                // ── Right: status items ───────────────────────────
                Row {
                    id: rightSide
                    anchors.right: parent.right

                    Tray {
                        window: bar
                    }

                    StatusItem {
                        id: nowPlayingItem
                        name: "nowplaying"
                        screenName: bar.screenName
                        visible: Settings.showNowPlaying && Media.playing
                        icon: "play"
                        iconSize: 14
                    }

                    BarItem {
                        visible: Notifications.dnd
                        onClicked: Notifications.toggleDnd()
                        Icon {
                            name: "moon"
                            size: Appearance.statusIconSize - 2
                            color: Wallpaper.barForeground
                        }
                    }

                    StatusItem {
                        id: airdropItem
                        name: "airdrop"
                        screenName: bar.screenName
                        visible: AirDrop.visibleInBar
                        Icon {
                            name: "airdrop"
                            size: Appearance.statusIconSize
                            color: Wallpaper.barForeground
                            SequentialAnimation on opacity {
                                running: AirDrop.busy
                                loops: Animation.Infinite
                                alwaysRunToEnd: true
                                NumberAnimation { to: 0.35; duration: 600 }
                                NumberAnimation { to: 1; duration: 600 }
                            }
                        }
                    }

                    Item {
                        width: spaces.visible ? spaces.width + 12 : 0
                        height: Appearance.barHeight
                        Spaces {
                            id: spaces
                            anchors.centerIn: parent
                        }
                    }

                    StatusItem {
                        id: bluetoothItem
                        name: "bluetooth"
                        screenName: bar.screenName
                        visible: Settings.showBluetooth && Bluetooth.available
                        icon: !Bluetooth.powered ? "bluetooth-off" : (Bluetooth.anyConnected ? "bluetooth-connected" : "bluetooth")
                    }

                    StatusItem {
                        id: soundItem
                        name: "sound"
                        screenName: bar.screenName
                        visible: Settings.showSound
                        icon: Audio.muted || Audio.volumePercent === 0 ? "speaker-mute" : Audio.volumePercent < 34 ? "speaker-1" : Audio.volumePercent < 67 ? "speaker-2" : "speaker-3"
                        onScrolled: steps => {
                            Feedback.quiet(0);
                            Audio.step(steps);
                        }
                    }

                    StatusItem {
                        id: batteryItem
                        name: "battery"
                        screenName: bar.screenName
                        visible: Battery.isLaptop
                        spacing: 5
                        Label {
                            visible: Settings.showBatteryPercent
                            anchors.verticalCenter: parent.verticalCenter
                            text: Battery.percentInt + "%"
                            color: Wallpaper.barForeground
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            font.features: { "tnum": 1 }
                        }
                        BatteryGlyph {
                            anchors.verticalCenter: parent.verticalCenter
                            level: Battery.percent / 100
                            charging: Battery.charging
                            low: Battery.percentInt <= 10 && !Battery.charging
                            color: Wallpaper.barForeground
                        }
                    }

                    StatusItem {
                        id: wifiItem
                        name: "wifi"
                        screenName: bar.screenName
                        icon: Network.onEthernet && Network.connectedSsid === "" ? "ethernet" : !Network.wifiEnabled ? "wifi-off" : Network.connectedSsid === "" ? "wifi-0" : "wifi-" + Math.max(1, Network.signalLevel(Network.connectedSignal))
                    }

                    BarItem {
                        visible: Settings.showSpotlight
                        onClicked: {
                            Panels.close();
                            Session.openSpotlight();
                        }
                        Icon {
                            name: "search"
                            size: Appearance.statusIconSize - 2
                            color: Wallpaper.barForeground
                        }
                    }

                    StatusItem {
                        id: controlCenterItem
                        name: "controlcenter"
                        screenName: bar.screenName
                        icon: "control-center"
                    }

                    StatusItem {
                        name: "notifications"
                        screenName: bar.screenName
                        padding: 8
                        Clock {
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
        }
    }
}
