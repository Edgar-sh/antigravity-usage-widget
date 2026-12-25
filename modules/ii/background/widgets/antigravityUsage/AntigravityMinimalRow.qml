import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

ColumnLayout {
    id: mRow
    property string tag: ""
    property var bucket: null
    property color textColor: Appearance.colors.colOnLayer0
    property bool showConsumed: false
    property bool showResetTime: true
    property int tick: 0

    readonly property bool low: (mRow.bucket && typeof mRow.bucket.remaining_fraction === "number")
        ? mRow.bucket.remaining_fraction <= 0.2
        : false
    readonly property string percentText: (mRow.bucket && typeof mRow.bucket.remaining_fraction === "number")
        ? `${AntigravityUsage.percentFor(mRow.bucket, mRow.showConsumed)}%`
        : "--"
    readonly property string resetText: {
        void mRow.tick;
        if (!mRow.showResetTime || !mRow.bucket) return "";
        if (!mRow.bucket.reset_time) {
            return mRow.bucket.remaining_fraction >= 0.999 ? "100% livre" : "";
        }
        const formatted = AntigravityUsage.formatReset(mRow.bucket.reset_time);
        return formatted ? `reseta em ${formatted}` : "";
    }

    spacing: -6

    RowLayout {
        spacing: 10
        Layout.alignment: Qt.AlignLeft

        StyledText {
            Layout.alignment: Qt.AlignBaseline
            text: mRow.percentText
            color: mRow.low ? Appearance.colors.colError : mRow.textColor
            font {
                family: "Google Sans Flex"
                pixelSize: 64
                weight: 500
            }
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
            animateChange: true
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: -2

            StyledText {
                text: mRow.tag
                color: mRow.textColor
                font {
                    family: "Google Sans Flex"
                    pixelSize: 18
                    weight: 600
                }
                style: Text.Raised
                styleColor: Appearance.colors.colShadow
            }

            StyledText {
                text: mRow.showConsumed ? "usado" : "restante"
                color: ColorUtils.transparentize(mRow.textColor, 0.28)
                font {
                    family: "Google Sans Flex"
                    pixelSize: 13
                    weight: 400
                }
                style: Text.Raised
                styleColor: Appearance.colors.colShadow
            }
        }
    }

    StyledText {
        visible: mRow.showResetTime && mRow.resetText.length > 0
        text: mRow.resetText
        color: ColorUtils.transparentize(mRow.textColor, 0.25)
        font {
            family: "Google Sans Flex"
            pixelSize: 13
            weight: 400
        }
        style: Text.Raised
        styleColor: Appearance.colors.colShadow
    }
}
