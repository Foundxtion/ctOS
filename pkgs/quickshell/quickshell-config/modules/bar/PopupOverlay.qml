import QtQuick
import Quickshell
import Quickshell.Wayland

import "root:/config"
import "root:/services"
import "root:/widgets"
import "root:/modules/menus"

// Where the menus and panels of one screen's bar are drawn: a transparent
// surface over the whole screen, mapped only while something is open.
//
// One surface rather than a popup per item, because it can be opened from a
// key binding (a grabbing popup needs a pointer event to exist), it can hold
// the keyboard for Escape and for text fields, and a click anywhere outside
// dismisses it on any compositor. Its input region leaves the bar out, so the
// bar keeps receiving the pointer and menus can be tracked (BAR-6).
PanelWindow {
    id: root

    required property string screenName

    readonly property bool wanted: Panels.open !== "" && Panels.screen === screenName
    // What is drawn; outlives `wanted` by the fade-out.
    property string current: ""
    readonly property bool isMenu: Panels.isMenu(current)
    readonly property bool isCenter: current === "notifications"

    readonly property var widths: ({ controlcenter: 320, wifi: 300, bluetooth: 300, sound: 300, battery: 270, nowplaying: 300, airdrop: 300 })
    readonly property var sources: ({
        controlcenter: "ControlCenter", wifi: "WifiPanel", bluetooth: "BluetoothPanel", sound: "SoundPanel",
        battery: "BatteryPanel", nowplaying: "NowPlayingPanel", airdrop: "AirDropPanel"
    })

    WlrLayershell.namespace: "ctos-shell:popup"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: wanted ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    visible: false
    mask: Region {
        item: below
    }

    onWantedChanged: {
        if (wanted) {
            hide.stop();
            current = Panels.open;
            visible = true;
        } else {
            hide.restart();
        }
    }
    Connections {
        target: Panels
        function onOpenChanged(): void {
            if (root.wanted)
                root.current = Panels.open;
        }
    }
    Timer {
        id: hide
        interval: Appearance.animMenu + 20
        onTriggered: {
            root.visible = false;
            root.current = "";
        }
    }

    // Everything under the bar: the part of the surface that takes input.
    FocusScope {
        id: below
        anchors.fill: parent
        anchors.topMargin: Appearance.barHeight
        focus: true
        Keys.onEscapePressed: Panels.close()

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: Panels.close()
        }

        // ── Menus and panels ──────────────────────────────────────
        GlassSurface {
            id: glass

            readonly property var anchor: Panels.anchorOf(root.screenName, root.current)
            readonly property int pad: root.isMenu ? Appearance.menuPadding : Appearance.panelPadding
            readonly property real anchorX: {
                if (anchor === null)
                    return root.width - width - Appearance.screenMargin;
                // Depend on the layout, which mapToItem alone would not.
                anchor.item.x; anchor.item.width; anchor.item.parent.x; anchor.item.parent.width;
                const left = anchor.item.mapToItem(null, 0, 0).x;
                return anchor.alignment === "left" ? left : left + anchor.item.width - width;
            }

            visible: !root.isCenter && root.current !== ""
            x: Math.max(Appearance.screenMargin, Math.min(root.width - width - Appearance.screenMargin, anchorX))
            y: root.isMenu ? Appearance.menuGap : Appearance.panelGap
            width: (root.isMenu ? menu.width : (root.widths[root.current] ?? 300)) + (root.isMenu ? pad * 2 : 0)
            height: (root.isMenu ? menu.height : panel.height) + pad * 2
            radius: root.isMenu ? Appearance.menuRadius : Appearance.panelRadius

            // Menus appear at once and fade out, as on macOS; panels also
            // grow from the corner they hang from.
            opacity: root.wanted ? 1 : 0
            scale: root.wanted || root.isMenu ? 1 : 0.96
            transformOrigin: anchor !== null && anchor.alignment === "left" ? Item.TopLeft : Item.TopRight
            Behavior on opacity {
                NumberAnimation { duration: root.wanted && root.isMenu ? 0 : (root.wanted ? Appearance.animPanel : Appearance.animMenu) }
            }
            Behavior on scale {
                NumberAnimation { duration: Appearance.animPanel; easing.type: Easing.OutCubic }
            }

            // Swallow clicks on the glass itself.
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
            }

            Menu {
                id: menu
                visible: root.isMenu
                x: glass.pad
                y: glass.pad
                // Built when the menu opens, so that it describes the window
                // focused at that moment.
                items: root.isMenu ? Menus.items(root.current) : []
                onActivated: action => {
                    Panels.close();
                    // MEN-5: give the keyboard back before acting.
                    if (action)
                        Qt.callLater(action);
                }
            }

            // A panel exists only while it is open, so that nothing in it
            // scans or polls behind the user's back.
            Loader {
                id: panel
                x: glass.pad
                y: glass.pad
                width: glass.width - glass.pad * 2
                active: !root.isMenu && !root.isCenter && root.current !== ""
                source: active && root.sources[root.current] !== undefined
                        ? "root:/modules/panels/" + root.sources[root.current] + ".qml" : ""
            }
        }

        // ── Notification Center (NOT-30) ──────────────────────────
        Loader {
            anchors.fill: parent
            active: root.isCenter
            source: "root:/modules/notifications/NotificationCenter.qml"
            onLoaded: item.shown = Qt.binding(() => root.wanted && root.isCenter)
        }
    }
}
