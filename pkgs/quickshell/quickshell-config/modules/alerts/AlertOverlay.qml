import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import "root:/config"
import "root:/services"
import "root:/widgets"

// Confirmation alerts (SPEC.md section 6.7) on the focused screen.
Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            readonly property bool here: Panels.focusedScreen() === modelData.name
            readonly property var spec: Alerts.current

            WlrLayershell.namespace: "ctos-shell:alert"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: Appearance.scrim
            visible: Alerts.active && here

            FocusScope {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: Alerts.dismiss()
                Keys.onReturnPressed: Alerts.confirm()
                Keys.onEnterPressed: Alerts.confirm()

                MouseArea {
                    anchors.fill: parent
                }

                GlassSurface {
                    anchors.centerIn: parent
                    width: 260
                    height: column.height + 32
                    radius: 16

                    Column {
                        id: column
                        x: 16
                        y: 20
                        width: parent.width - 32
                        spacing: 8

                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: window.spec?.icon ?? "info"
                            size: 44
                        }
                        Item { width: 1; height: 2 }
                        Label {
                            width: parent.width
                            text: window.spec?.title ?? ""
                            font.weight: Font.Bold
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideNone
                        }
                        Label {
                            width: parent.width
                            visible: text !== ""
                            text: (window.spec?.message ?? "").replace("%1", Alerts.remaining)
                            font.pixelSize: Appearance.fontSizeSmall
                            color: Appearance.textSecondary
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideNone
                        }
                        Item { width: 1; height: 6 }
                        Row {
                            width: parent.width
                            spacing: 8
                            PushButton {
                                width: (parent.width - 8) / 2
                                text: window.spec?.cancel ?? "Cancel"
                                onClicked: Alerts.dismiss()
                            }
                            PushButton {
                                width: (parent.width - 8) / 2
                                text: window.spec?.confirm ?? "OK"
                                prominent: true
                                onClicked: Alerts.confirm()
                            }
                        }
                    }
                }
            }
        }
    }
}
