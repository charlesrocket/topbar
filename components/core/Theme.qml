pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import TopBar.System

Singleton {
    id: root

    readonly property string preference: {
        const t = Config.appearance.theme;
        return (t === "light" || t === "auto") ? t : "dark";
    }
    readonly property bool isAuto: preference === "auto"
    readonly property string mode: isAuto ? (scheduleDark ? "dark" : "light") :
                                            preference

    readonly property bool isDark: root.mode === "dark"
    readonly property bool scheduleDark: {
        const now = SharedClock.hours * 60 + SharedClock.minutes;
        const dark = root.parseHM(Config.appearance.autoDarkAt ?? "19:00");
        const light = root.parseHM(Config.appearance.autoLightAt ?? "07:00");
        return dark > light ? (now >= dark || now < light) : (now >= dark
                                                              && now < light);
    }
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
        const current = root.isDark;
        Config.appearance.theme = (name === "light" || name === "auto") ? name :
                                                                          "dark";
        Config.save(); // DEF
        if (root.isDark === current)
            System.setThemeWithDark(root.isDark);
    }

    function toggle() {
        set(isDark ? "light" : "dark");
    }

    function cycle() {
        set(preference === "dark" ? "light" : preference === "light" ? "auto" :
                                                                       "dark");
    }

    function syncToSystem() {
        System.setThemeWithDark(root.isDark);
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

    onIsDarkChanged: Qt.callLater(syncToSystem)
    Component.onCompleted: Qt.callLater(syncToSystem)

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
