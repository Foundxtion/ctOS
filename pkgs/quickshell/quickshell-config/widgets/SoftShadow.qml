import QtQuick
import QtQuick.Effects

import "root:/config"

// The wide, soft shadow under every floating surface. Place it behind a
// surface with the same geometry; the host window needs
// Appearance.shadowMargin of transparent space around the surface.
RectangularShadow {
    property real cornerRadius: Appearance.panelRadius
    property real strength: 1.0

    radius: cornerRadius
    blur: Appearance.shadowBlur
    offset: Qt.vector2d(0, Appearance.shadowOffset)
    // Outside the surface this stays under the compositor's blur threshold
    // (ignore_alpha), or the shadow itself would be frosted.
    color: Qt.rgba(0, 0, 0, Appearance.shadowOpacity * strength)
}
