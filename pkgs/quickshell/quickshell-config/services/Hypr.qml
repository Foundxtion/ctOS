pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

import "root:/config"

// The focused window, the workspaces, and what the menus can do to them.
// Focus and titles come from the compositor-neutral toplevel protocol, so the
// bar still names applications outside Hyprland; actions are Hyprland's.
Singleton {
    id: root

    readonly property var toplevel: {
        const t = ToplevelManager.activeToplevel;
        return t !== null && t.activated ? t : null;
    }
    readonly property bool hasWindow: toplevel !== null
    readonly property string appId: toplevel?.appId ?? ""
    readonly property string title: toplevel?.title ?? ""
    readonly property var entry: appId !== "" ? DesktopEntries.heuristicLookup(appId) : null
    readonly property string appName: {
        if (!hasWindow)
            return Settings.desktopName;
        if (entry !== null && entry.name)
            return entry.name;
        return prettify(appId);
    }
    readonly property bool isTerminal: Settings.terminalClasses.indexOf(appId.toLowerCase()) !== -1

    // "org.gnome.Nautilus" → "Nautilus", "firefox" → "Firefox".
    function prettify(id: string): string {
        const last = id.split(".").pop() ?? "";
        return last.length > 0 ? last.charAt(0).toUpperCase() + last.slice(1) : Settings.desktopName;
    }

    // ── Workspaces ──────────────────────────────────────────────────
    readonly property int activeWorkspace: Hyprland.focusedWorkspace?.id ?? 0
    readonly property var occupied: {
        const ids = [];
        for (const w of Hyprland.workspaces.values)
            if (w.id > 0)
                ids.push(w.id);
        return ids;
    }
    readonly property int workspaceCount: Math.max(Settings.spacesMinimum, activeWorkspace, ...occupied)

    // Windows of the focused workspace, for the Window menu.
    readonly property var windows: {
        const out = [];
        for (const t of Hyprland.toplevels.values)
            if (t.workspace !== null && t.workspace.id === activeWorkspace)
                out.push(t);
        return out;
    }
    readonly property string activeAddress: Hyprland.activeToplevel?.address ?? ""

    // ── Actions ─────────────────────────────────────────────────────
    // Hyprland configured in Lua only takes Lua dispatchers; the classic
    // syntax is kept for configurations that still use it.
    function run(lua: string, classic: string): void {
        if (Settings.dryRun)
            console.log("dry run: dispatch", lua);
        else
            Hyprland.dispatch(Hyprland.usingLua ? lua : classic);
    }

    function workspace(id: int): void { run("hl.dsp.focus({ workspace = " + id + " })", "workspace " + id); }
    function workspaceRelative(delta: int): void {
        const target = Math.max(1, activeWorkspace + delta);
        if (target !== activeWorkspace)
            workspace(target);
    }
    function exit(): void { run("hl.dsp.exit()", "exit"); }

    function closeWindow(): void { run("hl.dsp.window.close()", "killactive"); }
    function forceQuit(): void { run("hl.dsp.window.kill()", "forcekillactive"); }
    function toggleFullscreen(): void { run("hl.dsp.window.fullscreen({})", "fullscreen 0"); }
    function toggleZoom(): void { run('hl.dsp.window.fullscreen({ mode = "maximized" })', "fullscreen 1"); }
    function toggleFloating(): void { run('hl.dsp.window.float({ action = "toggle" })', "togglefloating"); }
    function centre(): void { run("hl.dsp.window.center()", "centerwindow"); }
    function pin(): void { run("hl.dsp.window.pin()", "pin"); }
    function toggleSplit(): void { run('hl.dsp.layout("togglesplit")', "layoutmsg togglesplit"); }
    function moveToWorkspace(id: int): void { run("hl.dsp.window.move({ workspace = " + id + " })", "movetoworkspace " + id); }
    function hide(): void { run('hl.dsp.window.move({ workspace = "special:hidden", follow = false })', "movetoworkspacesilent special:hidden"); }
    function showHidden(): void { run('hl.dsp.workspace.toggle_special("hidden")', "togglespecialworkspace hidden"); }
    function focusWindow(address: string): void {
        run('hl.dsp.focus({ window = "address:0x' + address + '" })', "focuswindow address:0x" + address);
    }
    function newWindow(): void {
        if (entry !== null && !Settings.dryRun)
            entry.execute();
    }

    // Edit menu: a key chord delivered to the window that was focused when
    // the menu opened. Terminals take Ctrl+Shift for clipboard chords.
    function sendChord(key: string, shiftInTerminal: bool): void {
        const mods = (isTerminal && shiftInTerminal) ? "CTRL SHIFT" : "CTRL";
        const target = activeAddress !== "" ? "address:0x" + activeAddress : "";
        run('hl.dsp.send_shortcut({ mods = "' + mods + '", key = "' + key + '"'
            + (target !== "" ? ', window = "' + target + '"' : "") + " })",
            "sendshortcut " + mods + "," + key + "," + target);
    }
}
