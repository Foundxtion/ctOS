pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

import "root:/config"
import "root:/services"

// The notification server and everything the shell remembers about what it
// received (SPEC.md section 8). Banners and Notification Center are two views
// of `entries`.
Singleton {
    id: root

    // Newest first. Each entry is an Entry object (below).
    property var entries: []
    readonly property bool centerOpen: Panels.open === "notifications"
    readonly property bool dnd: Settings.doNotDisturb
    readonly property int count: entries.length

    // Entries still showing as banners, newest first, capped (NOT-12).
    readonly property var banners: entries.filter(e => e.banner).slice(0, Settings.bannerLimit)

    // [{ app, entries }] newest group first (NOT-31).
    readonly property var groups: {
        const order = [];
        const byApp = {};
        for (const e of entries) {
            if (byApp[e.app] === undefined) {
                byApp[e.app] = [];
                order.push(e.app);
            }
            byApp[e.app].push(e);
        }
        return order.map(app => ({ app: app, entries: byApp[app] }));
    }

    // Ticks so that relative times ("5m ago") stay current.
    property date now: new Date()
    Timer {
        interval: 30000
        running: root.entries.length > 0
        repeat: true
        onTriggered: root.now = new Date()
    }

    function setDnd(on: bool): void { Settings.doNotDisturb = on; }
    function toggleDnd(): void { Settings.doNotDisturb = !Settings.doNotDisturb; }
    function toggleCenter(): void { Panels.toggle("notifications", ""); }

    function ago(time: date): string {
        const seconds = Math.max(0, (now.getTime() - time.getTime()) / 1000);
        if (seconds < 60)
            return "now";
        if (seconds < 3600)
            return Math.floor(seconds / 60) + "m ago";
        if (seconds < 86400)
            return Math.floor(seconds / 3600) + "h ago";
        return Math.floor(seconds / 86400) + "d ago";
    }

    component Entry: QtObject {
        required property Notification notification
        property date time: new Date()
        property bool banner: true
        // Bumped when the sender replaces the notification (NOT-3).
        property int revision: 0

        readonly property string app: notification.appName || entry?.name || "Notification"
        readonly property var entry: notification.desktopEntry !== "" ? DesktopEntries.heuristicLookup(notification.desktopEntry) : null
        readonly property bool critical: notification.urgency === NotificationUrgency.Critical
        readonly property bool sticky: critical || notification.resident
        // NOT-4: hint image is separate; this is the application's mark.
        readonly property string icon: {
            const named = notification.appIcon;
            if (named !== "")
                return named.startsWith("/") || named.indexOf("://") !== -1 ? named : Quickshell.iconPath(named, true);
            if (entry !== null && entry.icon)
                return Quickshell.iconPath(entry.icon, true);
            return "";
        }
        readonly property var actions: notification.actions.filter(a => a.identifier !== "default")
        readonly property var defaultAction: notification.actions.find(a => a.identifier === "default") ?? null

        function activate(): void {
            if (defaultAction !== null)
                defaultAction.invoke();
            else
                notification.dismiss();
        }
        function dismiss(): void { notification.dismiss(); }
        // The banner is done: keep the entry unless the sender marked it
        // transient (NOT-2).
        function retire(): void {
            banner = false;
            if (notification.transient)
                notification.expire();
        }
    }
    Component {
        id: entryComponent
        Entry {}
    }

    function receive(notification: Notification): void {
        notification.tracked = true;
        let entry = entries.find(e => e.notification === notification);
        if (entry === undefined) {
            entry = entryComponent.createObject(root, { notification: notification });
            notification.closed.connect(() => root.forget(entry));
            entries = [entry].concat(entries);
        } else {
            entry.time = new Date();
            entry.revision += 1;
            entries = [entry].concat(entries.filter(e => e !== entry));
        }
        const quiet = dnd && !entry.critical;
        entry.banner = !quiet;
        now = new Date();
        if (!quiet)
            announce(notification);
    }

    function forget(entry: var): void {
        entries = entries.filter(e => e !== entry);
        entry.destroy();
    }

    function clearAll(): void {
        for (const e of entries.slice())
            e.notification.dismiss();
    }
    function clearApp(app: string): void {
        for (const e of entries.filter(x => x.app === app))
            e.notification.dismiss();
    }

    // NOT-17.
    function announce(notification: Notification): void {
        if (notification.urgency === NotificationUrgency.Low)
            return;
        const hints = notification.hints;
        if (hints["suppress-sound"] === true)
            return;
        // SND-5: what omdrop received.
        if (hints["x-ctos-source"] === "airdrop") {
            Sounds.play("airdrop-received");
            return;
        }
        const file = hints["sound-file"];
        if (typeof file === "string" && file !== "")
            Sounds.playFile(file);
        else
            Sounds.play(Settings.notificationSound);
    }

    NotificationServer {
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: notification => root.receive(notification)
    }
}
