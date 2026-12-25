import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

RowLayout {
    id: root
    property color textColor: Appearance.colors.colOnLayer0
    spacing: 5

    MaterialSymbol {
        text: "auto_awesome"
        iconSize: 15
        color: root.textColor
        style: Text.Raised
        styleColor: Appearance.colors.colShadow
    }

    StyledText {
        text: {
            if (AntigravityUsage.loading) return "Gemini • atualizando...";
            if (AntigravityUsage.error.length > 0 && !AntigravityUsage.hasData) return "Gemini • erro";
            return "GEMINI";
        }
        color: (AntigravityUsage.error.length > 0 && !AntigravityUsage.hasData)
            ? Appearance.colors.colError
            : ColorUtils.transparentize(root.textColor, 0.18)
        font {
            family: "Google Sans Flex"
            pixelSize: 12
            weight: 600
            letterSpacing: 1.4
        }
        style: Text.Raised
        styleColor: Appearance.colors.colShadow
    }
}
