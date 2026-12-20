import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io

import "root:/config"

// One glyph of assets/icons in a colour (ICO-2). `size` is the height; the
// width follows the drawing's own aspect ratio, so wide glyphs such as the
// battery need no special case.
//
// The colour is written into the SVG before it is rasterised, rather than
// applied by a shader afterwards: the drawings are white ("#fff") on purpose,
// and a tinting effect resamples the rasterised glyph and loses its
// antialiasing, which is plainly visible at fractional output scales.
Item {
    id: root

    property string name: ""
    property real size: Appearance.iconSize
    property color color: Appearance.textPrimary

    property string drawing: ""
    readonly property string hex: "#" + [root.color.r, root.color.g, root.color.b]
        .map(c => Math.round(c * 255).toString(16).padStart(2, "0")).join("")

    implicitHeight: size
    implicitWidth: image.status === Image.Ready && image.implicitHeight > 0
                   ? Math.round(size * image.implicitWidth / image.implicitHeight)
                   : size

    FileView {
        id: file
        path: root.name === "" ? "" : Quickshell.shellPath("assets/icons/" + root.name + ".svg")
        blockLoading: true
        printErrors: false
        onLoaded: root.drawing = text()
        onLoadFailed: root.drawing = ""
    }

    Image {
        id: image
        anchors.fill: parent
        visible: root.drawing !== ""
        source: root.drawing === "" ? ""
              : "data:image/svg+xml;utf8," + encodeURIComponent(root.drawing.replace(/#fff\b/g, root.hex))
        // Rasterise for the actual output scale, or fractional scales blur.
        sourceSize.height: Math.ceil(root.size * Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        opacity: root.color.a
        smooth: true
    }
}
