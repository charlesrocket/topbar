import QtQml
import QtQuick

import TopBar.Nullspace

import qs.core

Item {
    id: root

    property color colMain: Theme.isDark? Theme.fg : Theme.bg
    property color colBg: "transparent"
    property color colBorder: Theme.fg
    property color colText: Theme.isDark? Theme.fg : Theme.fg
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
    property bool showA: true
    property bool crossfadeBusy: false
    property string pendingIcon: ""

    function startCrossfade(newIcon) {
        crossfadeBusy = true;
        if (root.showA)
            textB.text = newIcon;
        else
            textA.text = newIcon;
        root.showA = !root.showA;
        crossfadeTimer.restart();
    }

    implicitWidth: layoutContainer.width + (hoverDetector.containsMouse
                                            ? infoContainer.width + 6 : 0)
    implicitHeight: layoutContainer.height

    Behavior on implicitWidth {
        NumberAnimation {
            duration: root.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    onIconChanged: {
        if (crossfadeBusy) {
            pendingIcon = root.icon;
            return;
        }

        startCrossfade(root.icon);
    }

    Timer {
        id: crossfadeTimer

        interval: root.slideDuration + 20

        onTriggered: {
            if (root.showA)
                textB.text = "";
            else
                textA.text = "";
            root.crossfadeBusy = false;
            if (root.pendingIcon !== "") {
                const p = root.pendingIcon;
                root.pendingIcon = "";
                root.startCrossfade(p);
            }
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
            color: Theme.mode === "dark" ? Theme.card : Theme.border
            width: Math.ceil(Math.max(textA.contentWidth, textB.contentWidth))
                   + 11
            height: Math.ceil(Math.max(textA.contentHeight,
                                       textB.contentHeight)) + 7
            radius: 4

            Behavior on width {
                NumberAnimation {
                    duration: root.slideDuration
                    easing.type: Easing.OutCubic
                }
            }

            Text {
                id: textA

                anchors.centerIn: parent
                color: root.colText
                opacity: root.showA ? 1 : 0
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                Behavior on opacity {
                    NumberAnimation {
                        duration: root.slideDuration
                        easing.type: Easing.OutCubic
                    }
                }

                font {
                    family: "Symbols Nerd Font"
                    pixelSize: root.fontSize
                    bold: true
                }
            }

            Text {
                id: textB

                anchors.centerIn: parent
                color: root.colText
                opacity: root.showA ? 0 : 1
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                Behavior on opacity {
                    NumberAnimation {
                        duration: root.slideDuration
                        easing.type: Easing.OutCubic
                    }
                }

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
        color: "transparent"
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

        onPressed: function (mouse) {
            mouse.accepted = false;
        }
    }
}
