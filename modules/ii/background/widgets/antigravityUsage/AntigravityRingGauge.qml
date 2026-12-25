import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

ColumnLayout {
    id: gauge
    property string title: ""
    property var bucket: null
    property color textColor: Appearance.colors.colOnLayer0
    property bool showConsumed: false
    property bool showResetTime: true
    property int tick: 0
    property real size: 112
    property real lineWidth: 9

    readonly property real targetFraction: (gauge.bucket && typeof gauge.bucket.remaining_fraction === "number")
        ? AntigravityUsage.fractionFor(gauge.bucket, gauge.showConsumed)
        : 0
    property real displayedFraction: targetFraction
    readonly property bool low: (gauge.bucket && typeof gauge.bucket.remaining_fraction === "number")
        ? gauge.bucket.remaining_fraction <= 0.2
        : false
    readonly property color ringColor: gauge.low ? Appearance.colors.colError : gauge.textColor
    readonly property color trackColor: ColorUtils.transparentize(gauge.textColor, 0.78)
    readonly property string percentText: (gauge.bucket && typeof gauge.bucket.remaining_fraction === "number")
        ? `${AntigravityUsage.percentFor(gauge.bucket, gauge.showConsumed)}%`
        : "--"
    readonly property string resetText: {
        void gauge.tick;
        if (!gauge.showResetTime || !gauge.bucket) return "";
        if (!gauge.bucket.reset_time) {
            return gauge.bucket.remaining_fraction >= 0.999 ? "100% livre" : "";
        }
        const formatted = AntigravityUsage.formatReset(gauge.bucket.reset_time);
        return formatted ? `reseta em ${formatted}` : "";
    }

    spacing: 6
    Layout.alignment: Qt.AlignHCenter

    Behavior on displayedFraction {
        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }

    onDisplayedFractionChanged: canvas.requestPaint()
    onRingColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()

    Item {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: gauge.size + 12
        implicitHeight: gauge.size + 12

        Canvas {
            id: canvas
            anchors.fill: parent
            antialiasing: true
            Component.onCompleted: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const cx = width / 2;
                const cy = height / 2;
                const radius = gauge.size / 2 - gauge.lineWidth / 2 - 1;
                const startAngle = -Math.PI / 2;
                const clamped = Math.max(0, Math.min(1, gauge.displayedFraction));

                ctx.beginPath();
                ctx.arc(cx, cy, radius, 0, Math.PI * 2);
                ctx.lineWidth = gauge.lineWidth;
                ctx.strokeStyle = gauge.trackColor;
                ctx.lineCap = "round";
                ctx.stroke();

                if (clamped > 0.002) {
                    ctx.save();
                    ctx.shadowColor = "rgba(0, 0, 0, 0.35)";
                    ctx.shadowBlur = 6;
                    ctx.shadowOffsetX = 0;
                    ctx.shadowOffsetY = 2;
                    ctx.beginPath();
                    if (clamped >= 0.998) {
                        ctx.arc(cx, cy, radius, 0, Math.PI * 2);
                    } else {
                        ctx.arc(cx, cy, radius, startAngle, startAngle + clamped * Math.PI * 2, false);
                    }
                    ctx.lineWidth = gauge.lineWidth;
                    ctx.strokeStyle = gauge.ringColor;
                    ctx.lineCap = "round";
                    ctx.stroke();
                    ctx.restore();
                }
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: -2

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: gauge.percentText
                color: gauge.low ? Appearance.colors.colError : gauge.textColor
                font {
                    family: "Google Sans Flex"
                    pixelSize: 27
                    weight: 600
                }
                style: Text.Raised
                styleColor: Appearance.colors.colShadow
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: gauge.showConsumed ? "usado" : "restante"
                color: ColorUtils.transparentize(gauge.textColor, 0.25)
                font {
                    family: "Google Sans Flex"
                    pixelSize: 11
                    weight: 450
                }
                style: Text.Raised
                styleColor: Appearance.colors.colShadow
            }
        }
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: 1

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: gauge.title
            color: gauge.textColor
            font {
                family: "Google Sans Flex"
                pixelSize: 14
                weight: 600
            }
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            visible: gauge.showResetTime && gauge.resetText.length > 0
            text: gauge.resetText
            color: ColorUtils.transparentize(gauge.textColor, 0.28)
            font {
                family: "Google Sans Flex"
                pixelSize: 11
                weight: 400
            }
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
        }
    }
}
