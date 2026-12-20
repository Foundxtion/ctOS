import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// The AirDrop panel (AIR-4).
Column {
    id: root

    width: parent ? parent.width : 276
    spacing: Appearance.panelSpacing

    Component.onCompleted: AirDrop.watch()
    Component.onDestruction: AirDrop.unwatch()

    Item {
        width: root.width
        height: 26
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "AirDrop"
            font.weight: Font.DemiBold
        }
        ToggleSwitch {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            enabled: AirDrop.available && !AirDrop.busy
            opacity: enabled ? 1 : 0.5
            checked: AirDrop.on || AirDrop.starting
            onToggled: AirDrop.toggle()
        }
    }

    Label {
        visible: !AirDrop.available
        width: root.width
        wrapMode: Text.Wrap
        text: "AirDrop is not installed on this computer. Enable fndx.packages.airdrop to add it."
        font.pixelSize: Appearance.fontSizeSmall
        color: Appearance.textSecondary
    }

    Column {
        visible: AirDrop.available
        width: root.width
        spacing: 2

        Label {
            text: "Allow me to be discovered by"
            font.pixelSize: Appearance.fontSizeSmall
            font.weight: Font.DemiBold
            color: Appearance.textSecondary
            bottomPadding: 4
        }
        Repeater {
            model: [
                { mode: "contacts", title: "Contacts Only", icon: "person" },
                { mode: "everyone", title: "Everyone for 10 Minutes", icon: "airdrop" }
            ]
            ListRow {
                id: row
                required property var modelData
                readonly property bool current: AirDrop.on && AirDrop.visibility === modelData.mode
                width: root.width
                title: modelData.title
                subtitle: current ? AirDrop.remainingText : ""
                selected: current
                interactive: !AirDrop.busy
                onClicked: AirDrop.setMode(modelData.mode)

                IconWell {
                    highlighted: row.current
                    Icon {
                        anchors.centerIn: parent
                        name: row.modelData.icon
                        size: 16
                        color: row.current ? Appearance.textOnAccent : Appearance.textPrimary
                    }
                }
                trailingContent: Icon {
                    visible: row.current
                    name: "check"
                    size: 13
                    color: Appearance.accent
                }
            }
        }
    }

    // AIR-3: why it cannot start, in the helper's own words.
    Label {
        visible: AirDrop.available && !AirDrop.on && (AirDrop.lastError !== "" || AirDrop.blockedReason !== "")
        width: root.width
        wrapMode: Text.Wrap
        text: AirDrop.lastError !== "" ? AirDrop.lastError : AirDrop.blockedReason
        font.pixelSize: Appearance.fontSizeSmall
        color: Appearance.orange
    }

    SectionDivider {
        visible: AirDrop.available
        width: root.width
    }

    Label {
        visible: AirDrop.available
        width: root.width
        wrapMode: Text.Wrap
        text: (AirDrop.deviceName !== "" ? "Others see this computer as “" + AirDrop.deviceName + "”. " : "")
              + "Received files are saved to " + (AirDrop.downloadDir.split("/").pop() || "Downloads")
              + " without asking, and copied to the clipboard."
        font.pixelSize: Appearance.fontSizeSmall
        color: Appearance.textSecondary
    }
}
