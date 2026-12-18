pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string mode: Config.appearance.theme === "bright"
                                   ? "bright" : "dark"
    readonly property bool isDark: mode === "dark"
    readonly property var palette: isDark ? Config.appearance.dark :
                                            Config.appearance.bright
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

    function set(name) {
        Config.appearance.theme = name === "bright" ? "bright" : "dark";
        Config.save(); // DEF
    }

    function toggle() {
        set(isDark ? "bright" : "dark");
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

    IpcHandler {
        function toggle(): void {
            root.toggle();
        }

        function set(name: string): void {
            root.set(name);
        }

        function get(): string {
            return root.mode;
        }

        target: "theme"
    }
}
