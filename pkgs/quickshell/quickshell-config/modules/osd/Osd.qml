import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import "root:/config"
import "root:/services"
import "root:/widgets"

// Key feedback (SPEC.md section 9): a capsule under the bar's right end, or
// the classic bezel at the bottom of the screen (OSD-4).
Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            readonly property bool classic: Settings.osdStyle === "classic"
            readonly property bool here: {
                const focused = Hyprland.focusedMonitor?.name ?? "";
                return focused === "" || focused === modelData.name || Quickshell.screens.length === 1;
            }
            readonly property bool wanted: Feedback.active && here
            readonly property int margin: Appearance.shadowMargin

            WlrLayershell.namespace: "ctos-shell:osd"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors {
                top: !classic
                right: !classic
                bottom: classic
            }
            margins {
                top: Appearance.barHeight + Appearance.bannerGap - margin
                right: Appearance.screenMargin - margin
                bottom: Settings.osdBottomMargin - margin
            }
            implicitWidth: (classic ? Settings.osdSize : Appearance.osdWidth) + margin * 2
            implicitHeight: (classic ? Settings.osdSize : Appearance.osdHeight) + margin * 2
            color: "transparent"
            visible: wanted || surface.opacity > 0.01
            // Never takes input (OSD-1).
            mask: Region {}

            GlassSurface {
                id: surface
                anchors.fill: parent
                anchors.margins: window.margin
                radius: window.classic ? 20 : height / 2
                opacity: window.wanted ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: window.wanted ? Appearance.animOsdIn : Appearance.animOsdOut
                        easing.type: Easing.OutCubic
                    }
                }

                // ── Capsule ───────────────────────────────────────
                Item {
                    anchors.fill: parent
                    visible: !window.classic

                    Icon {
                        id: glyph
                        x: 15
                        anchors.verticalCenter: parent.verticalCenter
                        name: Feedback.icon
                        size: 20
                    }
                    Rectangle {
                        id: track
                        visible: Feedback.caption === ""
                        anchors.left: glyph.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        height: 6
                        radius: 3
                        color: Appearance.sliderTrack

                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            width: Feedback.muted ? 0 : Math.max(0, Math.min(1, Feedback.level)) * parent.width
                            color: Appearance.sliderFill
                            Behavior on width {
                                NumberAnimation { duration: 80 }
                            }
                        }
                    }
                    Label {
                        visible: Feedback.caption !== ""
                        anchors.left: glyph.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: Feedback.caption
                        font.weight: Font.Medium
                    }
                }

                // ── Classic bezel ─────────────────────────────────
                Item {
                    anchors.fill: parent
                    visible: window.classic

                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height * 0.17
                        name: Feedback.icon
                        size: parent.height * 0.42
                    }
                    Row {
                        id: segments
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.round(parent.height * 0.15)
                        spacing: 2
                        readonly property int lit: Feedback.muted ? 0 : Math.round(Math.max(0, Math.min(1, Feedback.level)) * Settings.osdSegments)
                        Repeater {
                            model: Settings.osdSegments
                            Rectangle {
                                required property int index
                                width: (surface.width * 0.76 - (Settings.osdSegments - 1) * segments.spacing) / Settings.osdSegments
                                height: 8
                                radius: 1.5
                                color: index < segments.lit ? Appearance.sliderFill : Appearance.sliderTrack
                            }
                        }
                    }
                }
            }
        }
    }
}
