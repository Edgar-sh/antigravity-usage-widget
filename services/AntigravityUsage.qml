pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.common.functions

Singleton {
    id: root

    readonly property bool enabled: Config.ready && Config.options.background.widgets.antigravityUsage.enable
    readonly property int fetchIntervalMs: Math.max(30, Config.options.background.widgets.antigravityUsage.refreshIntervalSec) * 1000
    readonly property string agyBin: {
        const custom = Config.options.background.widgets.antigravityUsage.agyPath;
        if (custom && custom.length > 0) return custom;
        return `${FileUtils.trimFileProtocol(Directories.home)}/.local/bin/agy`;
    }

    property bool loading: fetcher.running
    property bool hasData: gemini5h !== null || geminiWeekly !== null
    property string error: ""
    property string lastUpdated: ""
    property var geminiWeekly: null
    property var gemini5h: null

    function load() {
        if (root.enabled) root.refresh();
    }

    function refresh() {
        if (!root.agyBin || fetcher.running) return;
        fetcher.running = true;
    }

    function fractionFor(bucket, showConsumed) {
        if (!bucket || typeof bucket.remaining_fraction !== "number") return 0;
        const remaining = Math.max(0, Math.min(1, bucket.remaining_fraction));
        return showConsumed ? (1 - remaining) : remaining;
    }

    function percentFor(bucket, showConsumed) {
        return Math.round(fractionFor(bucket, showConsumed) * 100);
    }

    function formatReset(isoString) {
        if (!isoString) return "";
        const diffMs = new Date(isoString).getTime() - Date.now();
        if (isNaN(diffMs) || diffMs <= 0) return "agora";
        const totalMin = Math.floor(diffMs / 60000);
        const days = Math.floor(totalMin / 1440);
        const hours = Math.floor((totalMin % 1440) / 60);
        const mins = totalMin % 60;
        if (days > 0) return `${days}d ${hours}h`;
        if (hours > 0) return `${hours}h ${String(mins).padStart(2, "0")}m`;
        return `${mins}m`;
    }

    function parsePayload(raw) {
        const payload = JSON.parse(raw);
        if (payload?.status !== "SUCCESS") {
            root.error = payload?.status || "Erro ao consultar cota";
            return;
        }
        const groups = payload?.command?.data?.groups ?? [];
        let weekly = null;
        let fiveHour = null;
        for (const g of groups) {
            for (const b of (g.buckets ?? [])) {
                if (b.id === "gemini-weekly") weekly = b;
                else if (b.id === "gemini-5h") fiveHour = b;
            }
        }
        root.geminiWeekly = weekly;
        root.gemini5h = fiveHour;
        root.error = "";
        root.lastUpdated = Qt.formatTime(new Date(), "hh:mm");
    }

    onEnabledChanged: {
        if (root.enabled && !root.hasData) root.refresh();
    }

    Timer {
        interval: root.fetchIntervalMs
        repeat: true
        running: root.enabled
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: fetcher
        command: [root.agyBin, "usage", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                const trimmed = text.trim();
                if (trimmed.length === 0) return;
                try {
                    root.parsePayload(trimmed);
                } catch (e) {
                    root.error = e.message;
                    console.error(`[AntigravityUsage] Parse error: ${e.message}`);
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                const trimmed = text.trim();
                if (trimmed.length > 0 && !root.hasData) {
                    root.error = trimmed;
                    console.error(`[AntigravityUsage] ${trimmed}`);
                }
            }
        }
    }

    IpcHandler {
        target: "antigravityUsage"
        function refresh(): void {
            root.refresh();
        }
        function status(): string {
            return JSON.stringify({
                enabled: root.enabled,
                loading: root.loading,
                hasData: root.hasData,
                lastUpdated: root.lastUpdated,
                error: root.error,
                gemini5h: root.gemini5h,
                geminiWeekly: root.geminiWeekly,
                agyBin: root.agyBin
            });
        }
    }
}
