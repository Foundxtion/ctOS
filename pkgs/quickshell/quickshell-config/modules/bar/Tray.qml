import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

import "root:/config"
import "root:/widgets"

// Third-party status items (BAR-20).
Row {
    id: root

    required property var window

    Repeater {
        model: SystemTray.items

        BarItem {
            id: item
            required property var modelData

            onClicked: modelData.onlyMenu ? openMenu() : modelData.activate()
            onSecondaryClicked: openMenu()
            onScrolled: steps => modelData.scroll(steps * 120, false)

            function openMenu(): void {
                if (!modelData.hasMenu)
                    return;
                const at = item.mapToItem(null, 0, item.height);
                modelData.display(root.window, at.x, at.y);
            }

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: Appearance.statusIconSize
                source: item.modelData.icon
            }
        }
    }
}
