import QtQuick
import Quickshell

import "root:/services"
import "root:/modules/bar"
import "root:/modules/osd"
import "root:/modules/notifications"
import "root:/modules/alerts"

// Composition root: SPEC.md section 14.
ShellRoot {
    Bar {}
    Banners {}
    Osd {}
    ScreenshotThumbnail {}
    AlertOverlay {}
    Sheets {}
    Ipc {}

    // Singletons start when first used; these must be listening from the
    // start (the sound directory listed, the battery's state known).
    Component.onCompleted: {
        Sounds.files;
        Battery.ready;
    }
}
