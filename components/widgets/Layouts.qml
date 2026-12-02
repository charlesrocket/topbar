import QtQml
import QtQuick

import TopBar.Nullspace

import qs.core

Item {
    id: root

    property color colMain: Config.colors.fg
    property color colBg: "transparent"
    property color colBorder: Config.colors.fg
    property color colText: Config.colors.fg
    property int slideDuration: Config.appearance.animDuration
    property int fontSize: Config.appearance.fontSize
    property string fontFamily: "FiraCode Nerd Font"
    readonly property var layoutIcons: ({
                                            "vtile": "",
                                            "vgrid": "",
                                            "htile": "",
                                            "hrtile": "",
                                            "monocle": "",
                                            "hgrid": "",
                                            "float": ""
                                        })
    readonly property string layoutName: NullspaceIpc.layoutName
    readonly property string icon: layoutIcons[layoutName] ?? ""

    implicitWidth: layoutContainer.width + (hoverDetector.containsMouse
                                            ? infoContainer.width + 6 : 0)
    implicitHeight: layoutContainer.height

    Behavior on implicitWidth {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    Item {
        id: layoutContainer

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: layoutRect.width
        height: layoutRect.height

        Rectangle {
            id: layoutRect

            anchors.centerIn: parent
            color: Config.colors.extraDark
            width: Math.ceil(layoutText.contentWidth) + 11
            height: Math.ceil(layoutText.contentHeight) + 7
            radius: 4

            Text {
                id: layoutText

                anchors.centerIn: parent
                text: root.icon
                color: root.colText
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                font {
                    family: "Symbols Nerd Font"
                    pixelSize: root.fontSize
                    bold: true
                }
            }
        }

        TapHandler {
            acceptedButtons: Qt.LeftButton

            onTapped: NullspaceIpc.cycleLayout()
        }
    }

    Rectangle {
        id: infoContainer

        anchors.left: layoutContainer.right
        anchors.leftMargin: hoverDetector.containsMouse ? 8 : 0
        anchors.verticalCenter: parent.verticalCenter
        width: infoText.contentWidth + 10
        height: infoText.contentHeight + 2
        color: root.colBg
        radius: 6
        border.width: 1
        border.color: root.colBorder
        opacity: hoverDetector.containsMouse ? 1 : 0
        scale: hoverDetector.containsMouse ? 1 : 0
        transformOrigin: Item.Left
        visible: opacity > 0

        Behavior on anchors.leftMargin {
            NumberAnimation {
                duration: root.slideDuration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: root.slideDuration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: root.slideDuration
                easing.type: Easing.OutCubic
            }
        }

        Text {
            id: infoText

            anchors.centerIn: parent
            text: root.layoutName
            color: root.colMain

            font {
                family: root.fontFamily
                pixelSize: root.fontSize - 1
                bold: true
            }
        }
    }

    MouseArea {
        id: hoverDetector

        anchors.fill: parent
        hoverEnabled: true
        propagateComposedEvents: true

        //cursorShape: Qt.PointingHandCursor

        onPressed: function (mouse) {
            mouse.accepted = false;
        }
    }
}
