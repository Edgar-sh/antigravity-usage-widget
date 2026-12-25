import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "antigravityUsage"
    property var clockWidget: null
    readonly property var cfg: Config.options.background.widgets.antigravityUsage
    readonly property bool followClock: cfg.placementStrategy === "followClock" && root.clockWidget !== null
    readonly property string layoutMode: cfg.layout || "stacked-left"
    readonly property bool isSplitMode: root.followClock && (root.layoutMode === "split-5h-left" || root.layoutMode === "split-weekly-left")
    readonly property bool weeklyOnLeft: root.layoutMode === "split-weekly-left"
    readonly property real clockGap: 44
    readonly property string widgetStyle: cfg.style
    readonly property bool showConsumed: cfg.showConsumed
    readonly property bool showResetTime: cfg.showResetTime
    needsColText: !root.followClock
    visibleWhenLocked: cfg.showOnLockScreen
    acceptedButtons: root.isSplitMode ? Qt.NoButton : Qt.LeftButton

    readonly property color effectiveTextColor: {
        if (GlobalStates.screenLocked && Config.options.lock.blur.enable)
            return Appearance.colors.colOnLayer0;
        if (root.followClock)
            return root.clockWidget.colText;
        return root.colText;
    }

    readonly property real followClockX: {
        if (!root.clockWidget) return root.targetX;
        const leftCandidate = root.clockWidget.x - root.width - root.clockGap;
        if (leftCandidate >= 16) return leftCandidate;
        return Math.min(root.scaledScreenWidth - root.width - 16, root.clockWidget.x + root.clockWidget.width + root.clockGap);
    }

    readonly property real followClockY: {
        if (!root.clockWidget) return root.targetY;
        const centered = root.clockWidget.y + (root.clockWidget.height - root.height) / 2;
        return Math.max(16, Math.min(centered, root.scaledScreenHeight - root.height - 16));
    }

    x: root.isSplitMode ? 0 : (root.followClock ? root.followClockX : root.targetX)
    y: root.isSplitMode ? 0 : (root.followClock ? root.followClockY : root.targetY)

    property int tick: 0

    implicitWidth: root.isSplitMode ? 0 : singleLoader.implicitWidth
    implicitHeight: root.isSplitMode ? 0 : singleLoader.implicitHeight

    onDoubleClicked: AntigravityUsage.refresh()

    Timer {
        interval: 60000
        repeat: true
        running: root.visible
        onTriggered: root.tick++
    }

    // Stacked mode (left of clock, draggable, leastBusy, or mostBusy)
    Item {
        id: singleLoader
        visible: !root.isSplitMode
        implicitWidth: root.widgetStyle === "minimal" ? minimalStacked.implicitWidth : ringsStacked.implicitWidth
        implicitHeight: root.widgetStyle === "minimal" ? minimalStacked.implicitHeight : ringsStacked.implicitHeight

        ColumnLayout {
            id: ringsStacked
            anchors.centerIn: parent
            visible: !root.isSplitMode && root.widgetStyle === "rings"
            spacing: 14

            AntigravityHeader {
                Layout.alignment: Qt.AlignHCenter
                textColor: root.effectiveTextColor
            }

            AntigravityRingGauge {
                title: "5 horas"
                bucket: AntigravityUsage.gemini5h
                textColor: root.effectiveTextColor
                showConsumed: root.showConsumed
                showResetTime: root.showResetTime
                tick: root.tick
            }

            AntigravityRingGauge {
                title: "Semanal"
                bucket: AntigravityUsage.geminiWeekly
                textColor: root.effectiveTextColor
                showConsumed: root.showConsumed
                showResetTime: root.showResetTime
                tick: root.tick
            }
        }

        ColumnLayout {
            id: minimalStacked
            anchors.centerIn: parent
            visible: !root.isSplitMode && root.widgetStyle === "minimal"
            spacing: 12

            AntigravityHeader {
                textColor: root.effectiveTextColor
            }

            AntigravityMinimalRow {
                tag: "5H"
                bucket: AntigravityUsage.gemini5h
                textColor: root.effectiveTextColor
                showConsumed: root.showConsumed
                showResetTime: root.showResetTime
                tick: root.tick
            }

            AntigravityMinimalRow {
                tag: "SEM"
                bucket: AntigravityUsage.geminiWeekly
                textColor: root.effectiveTextColor
                showConsumed: root.showConsumed
                showResetTime: root.showResetTime
                tick: root.tick
            }
        }
    }

    // Split diagonal mode (one bucket top-left of clock, the other bottom-right of clock)
    Item {
        id: splitContainer
        visible: root.isSplitMode

        readonly property var topLeftBucket: root.weeklyOnLeft ? AntigravityUsage.geminiWeekly : AntigravityUsage.gemini5h
        readonly property string topLeftTitle: root.weeklyOnLeft ? "Semanal" : "5 horas"
        readonly property string topLeftTag: root.weeklyOnLeft ? "SEM" : "5H"

        readonly property var bottomRightBucket: root.weeklyOnLeft ? AntigravityUsage.gemini5h : AntigravityUsage.geminiWeekly
        readonly property string bottomRightTitle: root.weeklyOnLeft ? "5 horas" : "Semanal"
        readonly property string bottomRightTag: root.weeklyOnLeft ? "5H" : "SEM"

        Item {
            id: topLeftBlock
            implicitWidth: root.widgetStyle === "minimal" ? minimalTopLeft.implicitWidth : ringTopLeft.implicitWidth
            implicitHeight: root.widgetStyle === "minimal" ? minimalTopLeft.implicitHeight : ringTopLeft.implicitHeight
            width: implicitWidth
            height: implicitHeight

            x: root.clockWidget ? Math.max(16, root.clockWidget.x - width - root.clockGap) : 16
            y: root.clockWidget ? Math.max(16, Math.min(root.clockWidget.y + 8, root.scaledScreenHeight - height - 16)) : 16

            Behavior on x { animation: Appearance.animation.elementMove.numberAnimation.createObject(this) }
            Behavior on y { animation: Appearance.animation.elementMove.numberAnimation.createObject(this) }

            ColumnLayout {
                id: ringTopLeft
                visible: root.widgetStyle === "rings"
                spacing: 6

                AntigravityHeader {
                    Layout.alignment: Qt.AlignHCenter
                    textColor: root.effectiveTextColor
                }

                AntigravityRingGauge {
                    title: splitContainer.topLeftTitle
                    bucket: splitContainer.topLeftBucket
                    textColor: root.effectiveTextColor
                    showConsumed: root.showConsumed
                    showResetTime: root.showResetTime
                    tick: root.tick
                }
            }

            ColumnLayout {
                id: minimalTopLeft
                visible: root.widgetStyle === "minimal"
                spacing: 6

                AntigravityHeader {
                    textColor: root.effectiveTextColor
                }

                AntigravityMinimalRow {
                    tag: splitContainer.topLeftTag
                    bucket: splitContainer.topLeftBucket
                    textColor: root.effectiveTextColor
                    showConsumed: root.showConsumed
                    showResetTime: root.showResetTime
                    tick: root.tick
                }
            }

            MouseArea {
                anchors.fill: parent
                onDoubleClicked: AntigravityUsage.refresh()
            }
        }

        Item {
            id: bottomRightBlock
            implicitWidth: root.widgetStyle === "minimal" ? minimalBottomRight.implicitWidth : ringBottomRight.implicitWidth
            implicitHeight: root.widgetStyle === "minimal" ? minimalBottomRight.implicitHeight : ringBottomRight.implicitHeight
            width: implicitWidth
            height: implicitHeight

            x: {
                if (!root.clockWidget) return root.scaledScreenWidth - width - 16;
                return Math.min(root.scaledScreenWidth - width - 16, root.clockWidget.x + root.clockWidget.width + root.clockGap);
            }
            y: {
                if (!root.clockWidget) return root.scaledScreenHeight - height - 16;
                const bottomAligned = root.clockWidget.y + root.clockWidget.height - height - 8;
                return Math.max(16, Math.min(bottomAligned, root.scaledScreenHeight - height - 16));
            }

            Behavior on x { animation: Appearance.animation.elementMove.numberAnimation.createObject(this) }
            Behavior on y { animation: Appearance.animation.elementMove.numberAnimation.createObject(this) }

            AntigravityRingGauge {
                id: ringBottomRight
                visible: root.widgetStyle === "rings"
                title: splitContainer.bottomRightTitle
                bucket: splitContainer.bottomRightBucket
                textColor: root.effectiveTextColor
                showConsumed: root.showConsumed
                showResetTime: root.showResetTime
                tick: root.tick
            }

            AntigravityMinimalRow {
                id: minimalBottomRight
                visible: root.widgetStyle === "minimal"
                tag: splitContainer.bottomRightTag
                bucket: splitContainer.bottomRightBucket
                textColor: root.effectiveTextColor
                showConsumed: root.showConsumed
                showResetTime: root.showResetTime
                tick: root.tick
            }

            MouseArea {
                anchors.fill: parent
                onDoubleClicked: AntigravityUsage.refresh()
            }
        }
    }
}
