import QtQuick
import Quickshell
import Quickshell.Wayland

import "root:/config"
import "root:/services"
import "root:/widgets"

// Notification banners (SPEC.md section 8.2): top right of the focused
// screen, newest on top.
Scope {
    Variants {
        model: Settings.notificationsOnAllScreens
               ? Quickshell.screens
               : Quickshell.screens.filter(s => s.name === Panels.focusedScreen())

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            readonly property int margin: Appearance.shadowMargin
            // OSD-2: make room for the key feedback capsule.
            readonly property int push: Feedback.active && Settings.osdStyle !== "classic" ? Appearance.osdHeight + Appearance.bannerGap : 0

            WlrLayershell.namespace: "ctos-shell:notifications"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors {
                top: true
                right: true
            }
            margins {
                top: Appearance.barHeight + Appearance.bannerGap - margin
                right: Appearance.screenMargin - margin
            }
            implicitWidth: Appearance.bannerWidth + margin * 2
            implicitHeight: Math.max(1, stack.height + push + margin * 2)
            color: "transparent"
            // Mapped only while there is something to show. Banners wait while
            // a menu or a panel is open in the same corner, Notification
            // Center included, and their clocks wait with them.
            visible: Notifications.banners.length > 0 && Panels.open === ""
            mask: Region {
                item: stack
            }

            Item {
                id: shadows
                x: stack.x
                y: stack.y
            }

            Column {
                id: stack
                x: window.margin
                y: window.margin + window.push
                width: Appearance.bannerWidth
                spacing: Appearance.bannerGap
                Behavior on y {
                    NumberAnimation { duration: Appearance.animOsdIn }
                }

                add: Transition {
                    NumberAnimation { property: "x"; from: Appearance.bannerWidth + 40; to: 0; duration: Appearance.animBannerIn; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 160 }
                }
                // Several notifications can arrive within one animation: a
                // banner that is pushed down also finishes its own entrance.
                move: Transition {
                    NumberAnimation { properties: "y"; duration: 220; easing.type: Easing.OutCubic }
                    NumberAnimation { property: "x"; to: 0; duration: 200; easing.type: Easing.OutCubic }
                    NumberAnimation { property: "opacity"; to: 1; duration: 120 }
                }

                Repeater {
                    model: ScriptModel {
                        values: Notifications.banners
                    }

                    NotificationCard {
                        id: card
                        required property var modelData
                        entry: modelData
                        width: stack.width
                        shadowLayer: shadows

                        // Slide out to the right, then do what was asked.
                        property var afterLeaving: null
                        function leave(then: var): void {
                            if (exit.running)
                                return;
                            afterLeaving = then;
                            exit.start();
                        }
                        SequentialAnimation {
                            id: exit
                            ParallelAnimation {
                                NumberAnimation { target: card; property: "x"; to: Appearance.bannerWidth + 40; duration: Appearance.animBannerOut; easing.type: Easing.InCubic }
                                NumberAnimation { target: card; property: "opacity"; to: 0; duration: Appearance.animBannerOut }
                            }
                            ScriptAction {
                                script: card.afterLeaving()
                            }
                        }

                        onActivated: {
                            entry.banner = false;
                            entry.activate();
                        }
                        onClosed: leave(() => entry.dismiss())

                        // NOT-13: the sender's timeout, else five seconds;
                        // sticky ones stay. The clock stops under the pointer
                        // and starts again when the sender replaces the
                        // notification.
                        Timer {
                            id: life
                            interval: card.entry.notification.expireTimeout > 0 ? card.entry.notification.expireTimeout * 1000 : 5000
                            running: window.visible && !card.entry.sticky && !card.hovered && !card.dragging && !exit.running
                            onTriggered: card.leave(() => card.entry.retire())
                        }
                        Connections {
                            target: card.entry
                            function onRevisionChanged(): void { life.restart(); }
                        }

                        // NOT-15: pulled right, it goes to Notification Center.
                        draggable: true
                        onDropped: {
                            if (card.x > 80)
                                card.leave(() => card.entry.retire());
                            else
                                settle.start();
                        }
                        NumberAnimation {
                            id: settle
                            target: card
                            property: "x"
                            to: 0
                            duration: 180
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }
}
