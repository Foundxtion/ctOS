pragma Singleton
import Quickshell
import QtQuick

import "root:/config"
import "root:/services"

// What each menu of the bar contains (SPEC.md sections 6.1–6.6). Shortcuts
// are the bindings the ctOS Hyprland module defines, in macOS notation: SUPER
// is ⌘, SHIFT ⇧, ALT ⌥, CTRL ⌃ (MEN-4).
Singleton {
    readonly property var sep: ({ separator: true })
    readonly property list<string> names: ["file", "edit", "view", "window", "help"]
    readonly property var titles: ({ file: "File", edit: "Edit", view: "View", window: "Window", help: "Help" })

    function items(name: string): var {
        switch (name) {
        case "system": return system();
        case "app": return application();
        case "file": return file();
        case "edit": return edit();
        case "view": return view();
        case "window": return windowMenu();
        case "help": return help();
        }
        return [];
    }

    function system(): var {
        return [
            { text: "About This Computer", action: () => About.open() },
            sep,
            { text: "System Settings…", enabled: false },
            sep,
            { text: "Force Quit " + Hypr.appName, enabled: Hypr.hasWindow, action: () => Hypr.forceQuit() },
            sep,
            { text: "Sleep", action: () => Session.sleep() },
            { text: "Restart…", action: () => Session.restart() },
            { text: "Shut Down…", action: () => Session.shutDown() },
            sep,
            { text: "Lock Screen", shortcut: "⌘L", action: () => Session.lock() },
            { text: "Log Out " + Settings.userName + "…", shortcut: "⇧⌘E", action: () => Session.logOut() }
        ];
    }

    function application(): var {
        const has = Hypr.hasWindow;
        const rows = [{ text: "About " + Hypr.appName, enabled: false }];
        if (has && Hypr.title !== "")
            rows.push({ text: Hypr.title.length > 44 ? Hypr.title.slice(0, 43) + "…" : Hypr.title, note: true });
        return rows.concat([
            sep,
            { text: "Hide " + Hypr.appName, enabled: has, action: () => Hypr.hide() },
            { text: "Show All", action: () => Hypr.showHidden() },
            sep,
            { text: "Quit " + Hypr.appName, shortcut: "⌘Q", enabled: has, action: () => Hypr.closeWindow() }
        ]);
    }

    function file(): var {
        return [
            { text: "New Window", enabled: Hypr.entry !== null, action: () => Hypr.newWindow() },
            sep,
            { text: "Close Window", shortcut: "⌘Q", enabled: Hypr.hasWindow, action: () => Hypr.closeWindow() }
        ];
    }

    function edit(): var {
        const has = Hypr.hasWindow;
        return [
            { text: "Undo", enabled: has, action: () => Hypr.sendChord("Z", false) },
            { text: "Redo", enabled: has, action: () => Hypr.sendChord("Y", false) },
            sep,
            { text: "Cut", enabled: has, action: () => Hypr.sendChord("X", true) },
            { text: "Copy", enabled: has, action: () => Hypr.sendChord("C", true) },
            { text: "Paste", enabled: has, action: () => Hypr.sendChord("V", true) },
            { text: "Select All", enabled: has, action: () => Hypr.sendChord("A", false) }
        ];
    }

    function view(): var {
        const has = Hypr.hasWindow;
        return [
            { text: "Enter Full Screen", shortcut: "⌘F", enabled: has, action: () => Hypr.toggleFullscreen() },
            { text: "Toggle Split Direction", shortcut: "⌘H", enabled: has, action: () => Hypr.toggleSplit() }
        ];
    }

    function windowMenu(): var {
        const has = Hypr.hasWindow;
        const rows = [
            { text: "Zoom", enabled: has, action: () => Hypr.toggleZoom() },
            { text: "Float or Tile", shortcut: "⇧⌘Space", enabled: has, action: () => Hypr.toggleFloating() },
            { text: "Centre", shortcut: "⌘Space", enabled: has, action: () => Hypr.centre() },
            { text: "Pin", enabled: has, action: () => Hypr.pin() },
            sep
        ];
        for (let n = 1; n <= Settings.spacesMinimum; n++) {
            const id = n;
            rows.push({ text: "Move to Desktop " + id, shortcut: "⇧⌘" + id, enabled: has && id !== Hypr.activeWorkspace,
                        action: () => Hypr.moveToWorkspace(id) });
        }
        const windows = Hypr.windows;
        if (windows.length > 0)
            rows.push(sep);
        for (const w of windows) {
            const address = w.address;
            const title = w.title || "Window";
            rows.push({ text: title.length > 44 ? title.slice(0, 43) + "…" : title,
                        checked: address === Hypr.activeAddress,
                        action: () => Hypr.focusWindow(address) });
        }
        return rows;
    }

    function help(): var {
        return [
            { text: "Keyboard Shortcuts", action: () => About.openShortcuts() },
            { text: "ctOS on GitHub", action: () => Qt.openUrlExternally("https://github.com/Foundxtion/ctos") }
        ];
    }
}
