import QtQuick
import QtQuick.Window

// A white glyph from assets/, rasterised for the output scale.
Image {
    property string name: ""
    property real size: 16

    source: name === "" ? "" : Qt.resolvedUrl("../assets/" + name + ".svg")
    sourceSize.height: Math.ceil(size * Screen.devicePixelRatio)
    height: size
    width: implicitHeight > 0 ? size * implicitWidth / implicitHeight : size
    fillMode: Image.PreserveAspectFit
    smooth: true
}
