pragma Singleton
import Quickshell
import Quickshell.Hyprland
import QtQuick

// Which menu or panel of the bar is open, and on which screen (BAR-7). The
// bar, the key bindings and the IPC interface all go through here. Bar items
// register themselves so that a panel opened by name still knows which item
// to hang from.
Singleton {
    id: root

    property string open: ""
    property string screen: ""

    // "screen:name" → { item, alignment }
    property var anchors: ({})

    readonly property list<string> menus: ["system", "app", "file", "edit", "view", "window", "help"]
    function isMenu(name: string): bool {
        return menus.indexOf(name) !== -1;
    }

    function register(screenName: string, name: string, item: Item, alignment: string): void {
        anchors[screenName + ":" + name] = { item: item, alignment: alignment };
    }
    // A panel whose own item is not in the bar at the moment (AirDrop while
    // it is off) hangs from Control Center, which is where it was opened.
    function anchorOf(screenName: string, name: string): var {
        const own = anchors[screenName + ":" + name] ?? null;
        if (own !== null && own.item.visible)
            return own;
        return anchors[screenName + ":controlcenter"] ?? own;
    }

    function focusedScreen(): string {
        const names = Quickshell.screens.map(s => s.name);
        const focused = Hyprland.focusedMonitor?.name ?? "";
        return names.indexOf(focused) !== -1 ? focused : (names[0] ?? "");
    }

    function show(name: string, screenName: string): void {
        screen = screenName !== "" ? screenName : focusedScreen();
        open = name;
    }
    function toggle(name: string, screenName: string): void {
        if (open === name)
            open = "";
        else
            show(name, screenName);
    }
    function close(): void {
        open = "";
    }
}
