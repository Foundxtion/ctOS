import QtQuick

// A round account picture, or macOS's grey silhouette when there is none.
Item {
    id: root

    property string source: ""
    property real size: 64

    // SDDM's generic face (faces/.face.icon) counts as no picture; a face
    // named after the account, such as fndx.graphical.loginPicture, does not.
    readonly property bool hasPicture: picture.status === Image.Ready && !/\/faces\/\.face\.icon$/.test(source)

    width: size
    height: size

    Rectangle {
        anchors.fill: parent
        visible: !root.hasPicture
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0; color: "#b4b4b9" }
            GradientStop { position: 1; color: "#7c7c82" }
        }
        Glyph {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: root.size * 0.05
            name: "person"
            size: root.size * 0.66
        }
    }

    // Only to know whether the picture loads, and its proportions.
    Image {
        id: picture
        visible: false
        source: root.source
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    // Painted rather than masked with a shader, so the picture also shows
    // where the greeter renders in software.
    Canvas {
        id: disc
        anchors.fill: parent
        visible: root.hasPicture
        readonly property string url: root.hasPicture ? root.source : ""
        onUrlChanged: {
            if (url !== "")
                loadImage(url);
            requestPaint();
        }
        onImageLoaded: requestPaint()
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (url === "" || !isImageLoaded(url))
                return;
            // Cover the circle, centred, like PreserveAspectCrop.
            const ratio = picture.implicitWidth / Math.max(1, picture.implicitHeight);
            const w = ratio >= 1 ? height * ratio : width;
            const h = ratio >= 1 ? height : width / ratio;
            ctx.beginPath();
            ctx.arc(width / 2, height / 2, width / 2, 0, 2 * Math.PI);
            ctx.clip();
            ctx.drawImage(url, (width - w) / 2, (height - h) / 2, w, h);
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.28)
    }
}
