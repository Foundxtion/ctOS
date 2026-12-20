pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Behaviour toggles: SPEC.md P-3. The persisted ones live in
// ~/.config/ctos-shell/settings.json, which is the only thing the Settings
// application of phase 2 has to edit; the file is watched, so edits apply live.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") ?? ""
    readonly property string configDir: Quickshell.env("CTOS_SHELL_CONFIG") || ((Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")) + "/ctos-shell")

    // ── Persisted ───────────────────────────────────────────────────
    property alias appearance: store.appearance            // "dark" | "light"
    property alias barStyle: store.barStyle                // "transparent" | "translucent"
    property alias barForeground: store.barForeground      // "auto" | "light" | "dark"
    property alias barHeight: store.barHeight
    property alias fontFamily: store.fontFamily
    property alias desktopName: store.desktopName
    property alias clockFormat: store.clockFormat

    property alias spacesStyle: store.spacesStyle          // "all" | "current" | "off"

    property alias showBatteryPercent: store.showBatteryPercent
    property alias showBluetooth: store.showBluetooth
    property alias showSound: store.showSound
    property alias showSpotlight: store.showSpotlight
    property alias showNowPlaying: store.showNowPlaying

    property alias doNotDisturb: store.doNotDisturb
    property alias bannerLimit: store.bannerLimit
    property alias notificationsOnAllScreens: store.notificationsOnAllScreens

    property alias notificationSound: store.notificationSound
    property alias soundEffects: store.soundEffects
    property alias effectsVolume: store.effectsVolume
    property alias volumeFeedback: store.volumeFeedback

    property alias osdStyle: store.osdStyle                // "tahoe" | "classic"
    property alias osdTimeout: store.osdTimeout

    property alias firstDayOfWeek: store.firstDayOfWeek    // 0 Sunday … 6 Saturday
    property alias logoIcon: store.logoIcon

    FileView {
        id: file
        path: root.configDir + "/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        // First run: there is no file yet, so write the defaults.
        onLoadFailed: writeAdapter()

        JsonAdapter {
            id: store
            property string appearance: "dark"
            property string barStyle: "transparent"
            property string barForeground: "auto"
            property int barHeight: 37
            property string fontFamily: "Inter"
            property string desktopName: "Finder"
            property string clockFormat: "ddd d MMM  HH:mm"

            property string spacesStyle: "all"

            property bool showBatteryPercent: true
            property bool showBluetooth: true
            property bool showSound: true
            property bool showSpotlight: true
            property bool showNowPlaying: true

            property bool doNotDisturb: false
            property int bannerLimit: 3
            property bool notificationsOnAllScreens: false

            property string notificationSound: "notification"
            property bool soundEffects: true
            property real effectsVolume: 0.6
            property bool volumeFeedback: true

            property string osdStyle: "tahoe"
            property int osdTimeout: 1400

            property int firstDayOfWeek: 1
            property string logoIcon: "logo"
        }
    }

    // ── From the environment (set by the Nix wrapper, SPEC.md section 14) ──
    readonly property string soundsDir: Quickshell.env("CTOS_SHELL_SOUNDS") ?? ""
    readonly property string wallpaper: Quickshell.env("CTOS_SHELL_WALLPAPER") ?? ""
    readonly property string airdropDir: Quickshell.env("CTOS_SHELL_AIRDROP") ?? ""
    readonly property string screenshotDir: Quickshell.env("CTOS_SHELL_SCREENSHOTS") || (home + "/Screenshots")

    readonly property string userName: Quickshell.env("USER") ?? ""
    // Log instead of acting on the session or the compositor (tests).
    readonly property bool dryRun: Quickshell.env("CTOS_SHELL_DRY_RUN") === "1"

    // ── Fixed ───────────────────────────────────────────────────────
    readonly property list<string> spotlightCommand: ["rofi", "-show", "drun", "-show-icons"]
    readonly property list<string> lockCommand: ["hyprlock"]
    // Opened by the calendar widget of Notification Center (NOT-34).
    readonly property list<string> calendarCommand: ["gnome-calendar"]
    // Windows of these classes take Ctrl+Shift for the Edit menu (MEN 6.4).
    readonly property list<string> terminalClasses: ["alacritty", "kitty", "foot", "org.wezfurlong.wezterm", "ghostty"]

    readonly property int spacesMinimum: 5
    readonly property int volumeStep: 6            // 1/16, rounded: OSD-6
    readonly property int brightnessStep: 6

    readonly property int bluetoothScanSeconds: 12
    readonly property int wifiScanInterval: 8000
    readonly property int throughputInterval: 1000
    readonly property bool throughputInBits: false
    readonly property var ignoredInterfaces: ["lo"]
    readonly property int brightnessPollInterval: 150

    // Classic bezel (OSD-4).
    readonly property int osdSize: 180
    readonly property int osdSegments: 16
    readonly property int osdBottomMargin: 140
}
