import QtQuick

import "root:/config"

// Text in the shell's typeface (SPEC.md section 3.3).
Text {
    color: Appearance.textPrimary
    font.family: Appearance.fontFamily
    font.pixelSize: Appearance.fontSizeNormal
    elide: Text.ElideRight
    renderType: Text.NativeRendering
}
