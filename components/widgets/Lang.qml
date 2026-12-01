import QtQuick
import TopBar.Mango
import TopBar.Nullspace

import qs.core

Rectangle {
    id: root

    property string fontFamily: "SpaceMono Nerd Font"
    property color colMain: Config.colors.fg
    property color colBorder: Qt.darker(Config.colors.accent, 1.5)
    property color colBackground: "transparent"
    readonly property string currentLayout: {
        switch (States.desktop) {
        case "nullspace":
            return NullspaceIpc.available ? NullspaceIpc.kbLayout : "";
        case "mango":
            return States.mangoOutput?.kbLayout ?? "";
        default:
            return "";
        }
    }

    implicitWidth: Math.max(Math.ceil(layoutText.implicitWidth) + 8, 24)
    implicitHeight: Math.ceil(layoutText.implicitHeight) + 2
    color: colBackground
    border.color: colBorder
    border.width: 1
    radius: 4

    Text {
        id: layoutText

        anchors.centerIn: parent
        text: {
            if (!root.currentLayout)
                return "XX";

            if (root.currentLayout.includes('(') && root.currentLayout.includes(
                        ')')) {
                const match = root.currentLayout.match(/\(([^)]+)\)/);
                return match ? match[1].toUpperCase() :
                               root.currentLayout.substring(0, 2).toUpperCase();
            }

            const firstWord = root.currentLayout.split(' ')[0];
            return firstWord.length <= 3 ? firstWord.toUpperCase() :
                                           firstWord.substring(0, 2).toUpperCase(
                                               );
        }
        font.pixelSize: 12
        font.bold: true
        font.family: root.fontFamily
        color: root.colMain
    }
}
