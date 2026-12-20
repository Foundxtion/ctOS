import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "root:/config"
import "root:/services"
import "root:/widgets"

// "About This Computer" and the keyboard shortcuts sheet (SPEC.md 6.1, 6.6):
// a centred glass card, dismissed by Escape or a click outside.
PanelWindow {
    id: window

    readonly property bool about: About.sheet === "about"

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
    visible: About.sheet !== ""

    // Hardware facts, read once when the sheet first opens.
    property var facts: ({})
    Process {
        running: window.about && Object.keys(window.facts).length === 0
        command: ["sh", "-c", `
            . /etc/os-release 2>/dev/null
            echo "os=\${PRETTY_NAME:-Linux}"
            echo "kernel=$(uname -r)"
            echo "host=$(cat /proc/sys/kernel/hostname)"
            echo "model=$(cat /sys/class/dmi/id/product_name 2>/dev/null)"
            echo "cpu=$(awk -F': ' '/^model name/ { print $2; exit }' /proc/cpuinfo)"
            echo "memory=$(awk '/^MemTotal/ { printf "%.0f GB", $2 / 1048576 }' /proc/meminfo)"
        `]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const line of this.text.split("\n")) {
                    const at = line.indexOf("=");
                    if (at > 0)
                        found[line.slice(0, at)] = line.slice(at + 1);
                }
                window.facts = found;
            }
        }
    }

    readonly property var shortcuts: [
        ["Windows", [["Close window", "⌘Q"], ["Full screen", "⌘F"], ["Float or tile", "⇧⌘Space"], ["Centre", "⌘Space"],
                     ["Toggle split", "⌘H"], ["Focus", "⌘←→↑↓"], ["Move", "⇧⌘←→↑↓"]]],
        ["Desktops", [["Go to desktop 1–10", "⌘1…0"], ["Move window to desktop", "⇧⌘1…0"]]],
        ["Applications", [["Terminal", "⌘↩"], ["Launcher", "⌘D"], ["Browser", "⌘A"], ["Files", "⌘E"]]],
        ["System", [["Control Center", "⌘C"], ["Notification Center", "⌘N"], ["Lock screen", "⌘L"], ["Log out", "⇧⌘E"],
                    ["Capture screen", "Print"], ["Capture selection", "⇧⌘S"], ["Capture window", "⌘Print"]]]
    ]

    FocusScope {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: About.close()

        MouseArea {
            anchors.fill: parent
            onClicked: About.close()
        }

        GlassSurface {
            anchors.centerIn: parent
            width: window.about ? 320 : 560
            height: (window.about ? aboutColumn.height : shortcutGrid.height) + 48
            radius: 18

            MouseArea {
                anchors.fill: parent
            }

            Column {
                id: aboutColumn
                visible: window.about
                anchors.horizontalCenter: parent.horizontalCenter
                y: 26
                width: parent.width - 48
                spacing: 4

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: Settings.logoIcon
                    size: 64
                }
                Item { width: 1; height: 6 }
                // Model names run long ("Laptop 13 (AMD Ryzen AI 300 Series)").
                Label {
                    width: parent.width
                    text: window.facts.model || window.facts.host || "This Computer"
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    wrapMode: Text.Wrap
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideNone
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: window.facts.host ?? ""
                    color: Appearance.textSecondary
                }
                Item { width: 1; height: 10 }
                Repeater {
                    model: [["Processor", "cpu"], ["Memory", "memory"], ["System", "os"], ["Kernel", "kernel"]]
                    Row {
                        required property var modelData
                        width: aboutColumn.width
                        spacing: 8
                        Label {
                            width: parent.width * 0.34
                            horizontalAlignment: Text.AlignRight
                            text: modelData[0]
                            font.pixelSize: Appearance.fontSizeSmall
                            color: Appearance.textSecondary
                        }
                        Label {
                            width: parent.width * 0.66 - 8
                            text: window.facts[modelData[1]] ?? ""
                            font.pixelSize: Appearance.fontSizeSmall
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                        }
                    }
                }
            }

            Grid {
                id: shortcutGrid
                visible: !window.about
                x: 28
                y: 24
                columns: 2
                columnSpacing: 36
                rowSpacing: 18

                Repeater {
                    model: window.shortcuts
                    Column {
                        required property var modelData
                        width: 234
                        spacing: 5
                        Label {
                            text: modelData[0]
                            font.weight: Font.Bold
                        }
                        Repeater {
                            model: modelData[1]
                            Item {
                                required property var modelData
                                width: 234
                                height: 18
                                Label {
                                    text: modelData[0]
                                    color: Appearance.textSecondary
                                }
                                Label {
                                    anchors.right: parent.right
                                    text: modelData[1]
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
