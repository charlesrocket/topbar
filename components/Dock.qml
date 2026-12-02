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

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData

            screen: modelData
            color: "transparent"
            focusable: false
            visible: root.present || dock.opacity > 0
            implicitWidth: dock.width
            implicitHeight: dock.height
            exclusiveZone: root.present ? win.height + Config.bar.padding : 0
            WlrLayershell.namespace: "topbar"
            WlrLayershell.layer: WlrLayer.Top
            anchors.bottom: true
            margins.bottom: Config.bar.padding
            BackgroundEffect.blurRegion: root.present ? blur : null

            Region {
                id: blur

                item: dock
                radius: Math.round(dock.radius)
            }

            Rectangle {
                id: dock

                readonly property int gap: 6
                readonly property int iconSize: Config.dock.iconSize

                width: row.implicitWidth + gap * 2
                height: iconSize + gap * 2
                color: States.ecoMode ? Config.colors.bge : Config.colors.bg
                //color: Qt.alpha(Config.colors.bg, 0.3)
                //border.color: Config.colors.border
                border.width: 0 //Config.appearance.borderWidth
                radius: Config.appearance.roundedCorners
                        ? Config.appearance.cornerRadius : 0
                opacity: root.present ? 1 : 0 // TODO slide

                Behavior on opacity {
                    NumberAnimation {
                        duration: Config.appearance.animDuration
                        easing.type: Easing.OutCubic
                    }
                }

                Row {
                    id: row

                    anchors.centerIn: parent
                    spacing: dock.gap

                    Repeater {
                        model: ToplevelManager.toplevels

                        MouseArea {
                            id: item

                            required property Toplevel modelData
                            readonly property var entry: modelData.appId
                                                         ? DesktopEntries.heuristicLookup(
                                                               modelData.appId) :
                                                           null

                            width: dock.iconSize
                            height: dock.iconSize
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor

                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) {
                                    modelData.close();
                                } else if (modelData.activated) {
                                    modelData.minimized = true;
                                } else {
                                    modelData.minimized = false;
                                    modelData.activate();
                                }
                            }

                            Image {
                                id: icon

                                readonly property real restScale: Math.round(
                                                                      dock.iconSize
                                                                      * 0.90) / dock.iconSize

                                anchors.fill: parent
                                asynchronous: true
                                cache: true
                                smooth: true
                                mipmap: true
                                source: Quickshell.iconPath(item.entry?.icon
                                                            || item.modelData.appId,
                                                            "application-x-executable")
                                scale: item.containsMouse ? 1 : restScale

                                Behavior on scale {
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
                                color: item.modelData.minimized
                                       ? Config.colors.action :
                                         Config.colors.accent
                                visible: item.modelData.activated
                                         || item.modelData.minimized
                            }
                        }
                    }
                }
            }
        }
    }
}
