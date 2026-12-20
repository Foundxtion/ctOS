pragma Singleton
import Quickshell
import QtQuick

// One modal question at a time (SPEC.md section 6.7). `ask` takes
// { icon, title, message, confirm, cancel, countdown, action, destructive };
// a "%1" in the message is replaced by the seconds left.
Singleton {
    id: root

    property var current: null
    property int remaining: 0
    readonly property bool active: current !== null

    function ask(spec: var): void {
        current = spec;
        remaining = spec.countdown ?? 0;
        if (remaining > 0)
            ticker.restart();
    }
    function confirm(): void {
        const action = current?.action;
        dismiss();
        if (action)
            action();
    }
    function dismiss(): void {
        ticker.stop();
        current = null;
    }

    Timer {
        id: ticker
        interval: 1000
        repeat: true
        onTriggered: {
            root.remaining -= 1;
            if (root.remaining <= 0)
                root.confirm();
        }
    }
}
