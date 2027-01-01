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
    readonly property color textColor: Theme.fg
    property var groups: []
    property int nextKey: 0
    readonly property var liveIds: ToplevelManager.toplevels.values.map(t
                                                                        => root.groupId(
                                                                               t))

    function groupId(toplevel) {
        return toplevel.appId || toplevel;
    }

    function sync() {
        const added = [];
        for (const id of liveIds) {
            if (!groups.some(g => g.id === id) && !added.some(g => g.id === id))
                added.push({
                               key: nextKey++,
                               id: id
                           });
        }

        if (added.length > 0)
            groups = groups.concat(added);
    }

    function drop(key) {
        groups = groups.filter(g => g.key !== key || liveIds.includes(g.id));
    }

    function toggle(toplevel) {
        if (toplevel.activated && !toplevel.minimized) {
            toplevel.minimized = true;
        } else {
            toplevel.minimized = false;
            toplevel.activate();
        }
    }

    onLiveIdsChanged: sync()
    Component.onCompleted: sync()

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData
            property Item openItem: null
            readonly property bool listOpen: root.present && openItem !== null
                                             && openItem.windows.length > 1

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

            onListOpenChanged: {
                if (!listOpen)
                    openItem = null;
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

            Timer {
                interval: Math.max(250, Config.appearance.animDuration * 2)
                running: win.listOpen && !listHover.hovered && !win.openItem
                         ?.containsMouse

                onTriggered: win.openItem = null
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
                color: States.ecoMode ? Theme.bge : Theme.bg
                //color: Qt.alpha(Theme.bg, 0.3)
                border.color: Theme.border
                border.width: Config.appearance.borderWidth
                radius: Config.appearance.cornerRadius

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
                            values: root.groups
                        }

                        MouseArea {
                            id: item

                            required property var modelData
                            readonly property var windows:
                                ToplevelManager.toplevels.values.filter(t
                                                                        => root.groupId(
                                                                               t) === item.modelData.id)
                            readonly property bool alive: windows.length > 0
                            readonly property string appId: typeof modelData.id
                                                            === "string"
                                                            ? modelData.id : ""
                            readonly property var entry: {
                                const loaded
                                      = DesktopEntries.applications.values.length;
                                return appId && loaded
                                        ? DesktopEntries.heuristicLookup(appId) :
                                          null;
                            }
                            property bool appeared: false
                            property real shown: (alive && appeared) ? 1 : 0
                            readonly property var currentDots: windows.map(t => (
                            {
                                win: t,
                                state: t.minimized ? 1 : t.activated ? 2 : 0
                            })).sort((a, b) => b.state - a.state).slice(0, 3)
                            property var dotModels: []
                            property int nextDotKey: 0

                            function syncDots() {
                                const next = [];
                                for (const m of currentDots) {
                                    const prev = dotModels.find(d => d.win
                                                                     === m.win);
                                    next.push({
                                                  key: prev ? prev.key :
                                                              nextDotKey++,
                                                  win: m.win,
                                                  state: m.state,
                                                  present: true
                                              });
                                }
                                for (const d of dotModels) {
                                    if (d.present && !next.some(n => n.win
                                                                     === d.win))
                                        next.push({
                                                      key: d.key,
                                                      win: d.win,
                                                      state: d.state,
                                                      present: false
                                                  });
                                }
                                dotModels = next;
                            }

                            function dropDot(key) {
                                dotModels = dotModels.filter(d => d.key !== key
                                                                  || d.present);
                            }

                            function maybeDrop() {
                                if (!alive && shown === 0) {
                                    const scope = root;
                                    const key = modelData.key;
                                    Qt.callLater(() => scope.drop(key));
                                }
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
                            onCurrentDotsChanged: syncDots()
                            Component.onCompleted: {
                                appeared = true;
                                syncDots();
                            }
                            onClicked: mouse => {
                                const wasOpen = win.openItem === item;
                                win.openItem = null;
                                if (windows.length > 1) {
                                    if (!wasOpen)
                                        win.openItem = item;
                                } else if (alive) {
                                    if (mouse.button === Qt.MiddleButton)
                                        windows[0].close();
                                    else
                                        root.toggle(windows[0]);
                                }
                            }

                            Image {
                                id: icon

                                readonly property real restScale: Math.round(
                                                                      dock.iconSize
                                                                      * 0.90) / dock.iconSize
                                property real hoverScale: item.containsMouse
                                                          || win.openItem
                                                          === item ? 1 :
                                                                     restScale

                                anchors.horizontalCenter:
                                    parent.horizontalCenter
                                width: dock.iconSize
                                height: dock.iconSize
                                sourceSize: Qt.size(width, height)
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

                            Row {
                                anchors.horizontalCenter:
                                    parent.horizontalCenter
                                y: parent.height
                                spacing: 2
                                scale: item.shown

                                Repeater {
                                    model: ScriptModel {
                                        values: item.dotModels
                                    }

                                    Rectangle {
                                        id: dot

                                        required property var modelData
                                        property bool entered: false
                                        readonly property bool active:
                                            modelData.present && entered

                                        width: (modelData.state === 2 ? 10 : 4)
                                               * (active ? 1 : 0)
                                        height: 3
                                        radius: 1.5
                                        color: modelData.state === 2
                                               ? Theme.accent : modelData.state
                                                 === 1 ? Theme.action : Theme.fg
                                        opacity: active ? (modelData.state
                                                           === 0 ? 0.45 : 1) : 0

                                        Behavior on width {
                                            NumberAnimation {
                                                duration: Config.appearance.animDuration
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                        Behavior on opacity {
                                            NumberAnimation {
                                                duration: Config.appearance.animDuration
                                                easing.type: Easing.OutCubic
                                            }
                                        }

                                        Component.onCompleted: entered = true

                                        Timer {
                                            interval: Config.appearance.animDuration
                                                      + 50
                                            running: dot.modelData ?
                                                         !dot.modelData.present :
                                                         false

                                            onTriggered: {
                                                if (dot.modelData)
                                                    item.dropDot(
                                                                dot.modelData.key);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            PopupWindow {
                id: list

                readonly property int lift: dock.gap * 2

                anchor.item: win.openItem
                anchor.edges: Edges.Top
                anchor.gravity: Edges.Top
                implicitWidth: 280
                implicitHeight: panel.height + lift
                color: "transparent"
                visible: win.listOpen
                BackgroundEffect.blurRegion: visible ? listBlur : null

                Region {
                    id: listBlur

                    item: panel
                    radius: Math.round(panel.radius)
                }

                Item {
                    anchors.fill: parent

                    HoverHandler {
                        id: listHover

                        enabled: list.visible
                    }

                    Rectangle {
                        id: panel

                        width: parent.width
                        height: rows.implicitHeight + dock.gap * 2
                        color: dock.color
                        border.color: Theme.border
                        border.width: Config.appearance.borderWidth
                        radius: Config.appearance.cornerRadius

                        Column {
                            id: rows

                            anchors.centerIn: parent
                            width: parent.width - dock.gap * 2

                            Repeater {
                                model: ScriptModel {
                                    values: win.openItem?.windows ?? []
                                }

                                MouseArea {
                                    id: windowRow

                                    required property var modelData

                                    width: rows.width
                                    height: 30
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton
                                                     | Qt.MiddleButton
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: mouse => {
                                        if (mouse.button === Qt.MiddleButton) {
                                            modelData.close();
                                        } else {
                                            root.toggle(modelData);
                                            win.openItem = null;
                                        }
                                    }

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Config.appearance.cornerRadius
                                        color: Theme.accent
                                        opacity: windowRow.containsMouse ? 0.15 :
                                                                           0
                                    }

                                    Rectangle {
                                        x: 8
                                        anchors.verticalCenter:
                                            parent.verticalCenter
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: windowRow.modelData?.minimized
                                               ? Theme.action :
                                                 windowRow.modelData?.activated
                                                 ? Theme.accent : Theme.fg
                                        opacity: windowRow.modelData?.minimized
                                                 || windowRow.modelData
                                                 ?.activated ? 1 : 0.45
                                    }

                                    Text {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 20
                                        anchors.right: closeButton.left
                                        anchors.verticalCenter:
                                            parent.verticalCenter
                                        text: windowRow.modelData?.title
                                              || "Untitled window"
                                        textFormat: Text.PlainText
                                        elide: Text.ElideRight
                                        color: root.textColor
                                        opacity: windowRow.modelData?.minimized
                                                 ? 0.6 : 1
                                        font.pixelSize: 13
                                    }

                                    MouseArea {
                                        id: closeButton

                                        anchors.right: parent.right
                                        width: 30
                                        height: parent.height
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor

                                        onClicked: windowRow.modelData.close()

                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            radius: Config.appearance.cornerRadius
                                            color: Theme.fg
                                            opacity: closeButton.containsMouse
                                                     ? 0.15 : 0
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            text: "×"
                                            color: root.textColor
                                            font.pixelSize: 16
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
