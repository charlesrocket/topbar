//@ pragma UseQApplication
//@ pragma NativeTextRendering

import QtQuick

import Quickshell

import qs.core

ShellRoot {
    Component.onCompleted: {
        Quickshell.watchFiles = false;
    }

    LazyLoader {
        active: Config.loaded

        Scope {
            Panel {}

            LazyLoader {
                active: Config.dock.enabled

                Dock {}
            }

            Backend {}
        }
    }

    Connections {
        function onLastWindowClosed() {
            Qt.quit();
        }

        target: Quickshell
    }
}
