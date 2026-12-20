import QtQuick

import "root:/config"
import "root:/services"

// Measures how bright the wallpaper is under the bar (BAR-4). The wallpaper
// is drawn into a strip a few pixels tall and its mean luminance is read
// back; the result goes to the Wallpaper service.
Canvas {
    id: root

    // The bar covers roughly the top 3 % of the picture.
    readonly property real strip: 0.04
    readonly property string source: Settings.wallpaper !== "" ? "file://" + Settings.wallpaper : ""

    width: 48
    height: 4
    opacity: 0

    onSourceChanged: {
        if (source !== "")
            loadImage(source);
    }
    Component.onCompleted: {
        if (source !== "")
            loadImage(source);
    }
    onImageLoaded: requestPaint()
    onPaint: {
        if (source === "" || !isImageLoaded(source))
            return;
        const ctx = getContext("2d");
        ctx.drawImage(source, 0, 0, width, height / strip);
        const pixels = ctx.getImageData(0, 0, width, height).data;
        let sum = 0;
        for (let i = 0; i < pixels.length; i += 4) {
            const lin = c => {
                const v = c / 255;
                return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
            };
            sum += 0.2126 * lin(pixels[i]) + 0.7152 * lin(pixels[i + 1]) + 0.0722 * lin(pixels[i + 2]);
        }
        Wallpaper.luminance = sum / (pixels.length / 4);
    }
}
