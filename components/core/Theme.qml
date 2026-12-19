pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string preference: {
        const t = Config.appearance.theme;
        return (t === "light" || t === "auto") ? t : "dark";
    }
    readonly property bool isAuto: preference === "auto"
    readonly property string mode: isAuto ? (autoDark ? "dark" : "light") :
                                            preference

    readonly property bool isDark: mode === "dark"
    readonly property string autoSource: Config.appearance.autoSource
                                         ?? "schedule"
    readonly property bool useSystem: autoSource === "system" && !systemFailed
    readonly property bool autoDark: useSystem ? systemDark : scheduleDark
    readonly property bool scheduleDark: {
        const now = SharedClock.hours * 60 + SharedClock.minutes;
        const dark = root.parseHM(Config.appearance.autoDarkAt ?? "19:00");
        const light = root.parseHM(Config.appearance.autoLightAt ?? "07:00");
        return dark > light ? (now >= dark || now < light) : (now >= dark
                                                              && now < light);
    }
    property bool systemDark: true
    property bool systemFailed: false
    readonly property var palette: isDark ? Config.appearance.dark :
                                            Config.appearance.light
    property color bg: palette.bg
    property color bgl: palette.bgl
    property color bge: palette.bge
    property color fg: palette.fg
    property color border: palette.border
    property color action: palette.action
    property color accent: palette.accent
    property color red: palette.red
    property color yellow: palette.yellow
    property color purple: palette.purple
    property color green: palette.green
    readonly property color passive: Qt.color(palette.passive)
    readonly property color card: palette.card !== "" && palette.card
                                  !== undefined ? Qt.color(palette.card) : (
                                                      isDark ? Qt.lighter(bge,
                                                                          1.5) : Qt.darker(
                                                                   bge, 1.09))

    function parseHM(s) {
        const p = String(s).split(":").map(Number);
        return (p[0] || 0) * 60 + (p[1] || 0);
    }

    function set(name) {
        Config.appearance.theme = (name === "light" || name === "auto") ? name :
                                                                          "dark";
        Config.save(); // DEF
    }

    function toggle() {
        set(isDark ? "light" : "dark");
    }

    function cycle() {
        set(preference === "dark" ? "light" : preference === "light" ? "auto" :
                                                                       "dark");
    }

    Behavior on bg {
        ColorAnimation {
            duration: Config.appearance.animDuration
        }
    }
    Behavior on fg {
        ColorAnimation {
            duration: Config.appearance.animDuration
        }
    }

    Process {
        // TODO
        id: schemeWatcher

        command: ["sh", "-c",
            "gsettings get org.gnome.desktop.interface color-scheme && "
            + "exec gsettings monitor org.gnome.desktop.interface color-scheme"]
        running: root.isAuto && root.autoSource === "system"

        stdout: SplitParser {
            onRead: data => {
                root.systemFailed = false;
                root.systemDark = data.includes("dark");
            }
        }

        onExited: code => {
            if (code !== 0 && root.isAuto && root.autoSource === "system")
                root.systemFailed = true;
        }
    }

    IpcHandler {
        function toggle(): void {
            root.toggle();
        }

        function cycle(): void {
            root.cycle();
        }

        function set(name: string): void {
            root.set(name);
        }

        function get(): string {
            return root.mode;
        }

        function pref(): string {
            return root.preference;
        }

        target: "theme"
    }
}
