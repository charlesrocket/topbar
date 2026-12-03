pragma ComponentBehavior: Bound

import QtQuick

import Quickshell
import Quickshell.Wayland

import TopBar.Nullspace

import qs.core

Scope {
    id: root

    readonly property bool present: NullspaceIpc.available
                                    && NullspaceIpc.layoutName === "float"
                                    && States.hasVisibleWindow
    property var entries: []
    property int nextKey: 0

    function sync() {
        const live = ToplevelManager.toplevels.values;
        const added = [];
        for (const t of live) {
            if (!entries.some(e => e.toplevel === t))
                added.push({
                               key: nextKey++,
                               toplevel: t
                           });
        }
        if (added.length > 0)
            entries = entries.concat(added);
    }

    function drop(key) {
        entries = entries.filter(e => e.key !== key);
    }

    Component.onCompleted: sync()

    Connections {
        function onValuesChanged() {
            root.sync();
        }

        target: ToplevelManager.toplevels
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData

            screen: modelData
            color: "transparent"
            focusable: false
            visible: root.present || dock.reveal > 0
            implicitHeight: dock.height + Config.bar.padding
            exclusiveZone: root.present ? win.height : 0
            WlrLayershell.namespace: "topbar"
            WlrLayershell.layer: WlrLayer.Top
            BackgroundEffect.blurRegion: visible ? blur : null

            mask: Region {
                item: dock
            }

            anchors {
                left: true
                right: true
                bottom: true
            }

            Region {
                id: blur

                item: dock
                radius: Math.round(dock.radius)
            }

            Rectangle {
                id: dock

                readonly property int gap: 6
                readonly property int iconSize: Config.dock.iconSize
                property real reveal: root.present ? 1 : 0

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -height + reveal * (height
                                                          + Config.bar.padding)
                width: row.implicitWidth + (gap * 2)
                height: iconSize + gap * 2
                color: States.ecoMode ? Config.colors.bge : Config.colors.bg
                //color: Qt.alpha(Config.colors.bg, 0.3)
                //border.color: Config.colors.border
                // TODO
                border.width: 0 //Config.appearance.borderWidth
                radius: Config.appearance.roundedCorners
                        ? Config.appearance.cornerRadius : 0

                Behavior on reveal {
                    NumberAnimation {
                        duration: Config.appearance.animDuration
                        easing.type: Easing.OutCubic
                    }
                }

                Row {
                    id: row

                    anchors.centerIn: parent
                    spacing: 0

                    Repeater {
                        model: ScriptModel {
                            values: root.entries
                        }

                        MouseArea {
                            id: item

                            required property var modelData
                            readonly property var toplevel: modelData.toplevel
                            readonly property bool alive:
                                ToplevelManager.toplevels.values.includes(
                                    toplevel)
                            property string appId: ""
                            readonly property var entry: appId
                                                         ? DesktopEntries.heuristicLookup(
                                                               appId) : null
                            property bool appeared: false
                            property real shown: (alive && appeared) ? 1 : 0

                            function maybeDrop() {
                                if (!alive && shown === 0)
                                    Qt.callLater(root.drop, modelData.key);
                            }

                            width: (dock.iconSize + dock.gap) * shown
                            height: dock.iconSize
                            hoverEnabled: alive
                            enabled: alive
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor

                            Behavior on shown {
                                NumberAnimation {
                                    duration: Config.appearance.animDuration
                                    easing.type: Easing.OutCubic
                                }
                            }

                            onShownChanged: maybeDrop()
                            onAliveChanged: maybeDrop()
                            Component.onCompleted: appeared = true
                            onClicked: mouse => {
                                if (!alive)
                                    return;
                                if (mouse.button === Qt.MiddleButton) {
                                    toplevel.close();
                                } else if (toplevel.activated) {
                                    toplevel.minimized = true;
                                } else {
                                    toplevel.minimized = false;
                                    toplevel.activate();
                                }
                            }

                            Binding {
                                target: item
                                property: "appId"
                                value: item.toplevel ? item.toplevel.appId : ""
                                when: item.toplevel !== null && item.toplevel
                                      !== undefined
                                restoreMode: Binding.RestoreNone
                            }

                            Image {
                                id: icon

                                readonly property real restScale: Math.round(
                                                                      dock.iconSize
                                                                      * 0.90) / dock.iconSize
                                property real hoverScale: item.containsMouse
                                                          ? 1 : restScale

                                anchors.horizontalCenter:
                                    parent.horizontalCenter
                                width: dock.iconSize
                                height: dock.iconSize
                                asynchronous: true
                                cache: true
                                smooth: true
                                mipmap: true
                                source: Quickshell.iconPath(item.entry?.icon
                                                            || item.appId,
                                                            "application-x-executable")
                                scale: hoverScale * item.shown
                                opacity: item.shown

                                Behavior on hoverScale {
                                    NumberAnimation {
                                        duration: Config.appearance.animDuration
                                                  / 2
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            Rectangle {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter
                                y: parent.height
                                width: 4
                                height: 3
                                radius: 1.5
                                scale: item.shown
                                color: item.alive && item.toplevel.minimized
                                       ? Config.colors.action :
                                         Config.colors.accent
                                visible: item.alive && (item.toplevel.activated
                                                        || item.toplevel.minimized)
                            }
                        }
                    }
                }
            }
        }
    }
}
