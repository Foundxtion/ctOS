pragma Singleton
import Quickshell
import QtQuick

// Design tokens: SPEC.md section 3. Nothing else in the shell names a colour,
// a radius, a duration or a font size.
Singleton {
    id: root

    readonly property bool dark: Settings.appearance !== "light"
    function tone(alpha: real): color {
        return dark ? Qt.rgba(1, 1, 1, alpha) : Qt.rgba(0, 0, 0, alpha);
    }

    // ── Geometry ────────────────────────────────────────────────────
    readonly property int barHeight: Settings.barHeight
    readonly property int barSidePadding: 8
    readonly property int barItemHeight: Math.min(24, barHeight - 4)
    readonly property int barItemRadius: 6
    readonly property int menuTitlePadding: 9
    readonly property int statusItemPadding: 7
    readonly property int statusIconSize: 18
    readonly property int iconSize: 18

    readonly property int menuRadius: 13
    readonly property int menuPadding: 5
    readonly property int menuItemHeight: 24
    readonly property int menuItemRadius: 7
    readonly property int menuGap: 4

    readonly property int panelRadius: 22
    readonly property int panelPadding: 12
    readonly property int panelSpacing: 10
    readonly property int panelGap: 6
    readonly property int tileRadius: 18
    readonly property int tileGap: 10
    readonly property int rowHeight: 34
    readonly property int rowRadius: 9
    readonly property int toggleSize: 30

    readonly property int bannerWidth: 356
    readonly property int bannerRadius: 20
    readonly property int bannerGap: 8
    readonly property int screenMargin: 10
    readonly property int osdWidth: 268
    readonly property int osdHeight: 46

    // Every floating surface carries this much transparent margin, so that
    // its shadow has somewhere to land.
    readonly property int shadowMargin: 28
    readonly property real shadowBlur: 30
    readonly property int shadowOffset: 8
    readonly property real shadowOpacity: dark ? 0.45 : 0.28

    // ── Colour ──────────────────────────────────────────────────────
    readonly property color glass: dark ? Qt.rgba(0.118, 0.118, 0.125, 0.62)
                                        : Qt.rgba(0.957, 0.957, 0.965, 0.68)
    readonly property color glassEdge: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.60)
    readonly property color glassOuterEdge: dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(0, 0, 0, 0.12)
    readonly property color tile: dark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.55)
    readonly property color field: dark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color toggleIdle: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10)

    readonly property color textPrimary: dark ? Qt.rgba(1, 1, 1, 0.92) : Qt.rgba(0, 0, 0, 0.88)
    readonly property color textSecondary: dark ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(0, 0, 0, 0.50)
    readonly property color textTertiary: dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.28)
    readonly property color textOnAccent: "#FFFFFF"
    readonly property color separator: dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.10)
    readonly property color hoverFill: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color pressFill: dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.12)

    readonly property color accent: dark ? "#0A84FF" : "#007AFF"
    readonly property color green: dark ? "#30D158" : "#34C759"
    readonly property color yellow: dark ? "#FFD60A" : "#FFCC00"
    readonly property color red: dark ? "#FF453A" : "#FF3B30"
    readonly property color orange: dark ? "#FF9F0A" : "#FF9500"

    readonly property color sliderTrack: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10)
    readonly property color sliderFill: dark ? Qt.rgba(1, 1, 1, 0.96) : "#FFFFFF"
    readonly property color scrim: Qt.rgba(0, 0, 0, dark ? 0.35 : 0.22)

    // Translucent bar style only (BAR-2).
    readonly property color barTint: dark ? Qt.rgba(0.09, 0.09, 0.10, 0.50) : Qt.rgba(1, 1, 1, 0.50)

    // ── Type ────────────────────────────────────────────────────────
    readonly property string fontFamily: Settings.fontFamily
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeNormal: 13
    readonly property int fontSizeMenu: 13
    readonly property int fontSizeTitle: 13
    readonly property int fontSizeDate: 26

    // ── Motion ──────────────────────────────────────────────────────
    readonly property int animFast: 90
    readonly property int animNormal: 160
    readonly property int animMenu: 120
    readonly property int animPanel: 180
    readonly property int animBannerIn: 380
    readonly property int animBannerOut: 220
    readonly property int animOsdIn: 120
    readonly property int animOsdOut: 400
}
