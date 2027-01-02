import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import qs.bar as Bar
import qs.core

Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        id: root

        required property var modelData
        readonly property string screenSlug: {
            const s = root.screen && root.screen.name ? root.screen.name : "";
            return s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(
                        /^-+|-+$/g, "");
        }
        property bool barVisible: true
        property bool barEnabled: true
        readonly property int barArea: Config.bar.height + Config.bar.padding
        readonly property string ipcTarget: screenSlug.length > 0 ? "bar-"
                                                                    + screenSlug :
                                                                    ""

        function setBarVisible(v) {
            root.barVisible = v;
            if (v) {
                hideTimer.stop();
                root.barEnabled = true;
                bar.y = Config.bar.padding;
            } else {
                bar.y = -(Config.bar.height);
                hideTimer.start();
            }
        }

        function getAllVisibleItems() {
            const items = [];

            function collect(item) {
                if (!item)
                    return;

                items.push(item);

                for (const child of item.children) {
                    if (child.visible) {
                        collect(child);
                    }
                }
            }

            collect(root.contentItem);
            return items;
        }

        function getBlurItems() {
            const items = [];

            function collect(item) {
                if (!item || !item.visible)
                    return;

                if (item.blurSurface === true)
                    items.push(item);

                for (const child of item.children) {
                    collect(child);
                }
            }

            for (const child of root.contentItem.children) {
                collect(child);
            }

            return items;
        }

        function refreshBlur() {
            blurUnion.changed();
        }

        screen: root.modelData
        mask: itemsRegions
        color: "transparent"
        implicitHeight: States.dropdownOwner !== null ? screen.height : barArea
        exclusiveZone: bar.visible ? bar.height + Config.bar.padding : 0
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "topbar"

        BackgroundEffect.blurRegion: Region {
            id: blurUnion

            Region {
                id: barBlur

                readonly property real clipTop: Math.max(0, bar.y
                                                         + launchSequence.y)
                readonly property real clipBottom: Math.min(root.height, bar.y
                                                            + launchSequence.y
                                                            + bar.height)
                readonly property bool shown: bar.visible && clipBottom
                                              - clipTop > 0

                x: shown ? bar.x : 0
                y: shown ? clipTop : 0
                width: shown ? bar.width : 1
                height: shown ? clipBottom - clipTop : 1
                radius: shown ? Config.appearance.cornerRadius : 0
            }

            Region {
                id: dropdownBlur

                regions: dropdownBlurVariants.instances
            }
        }

        Component.onCompleted: States.registerBarPanel(root)
        Component.onDestruction: States.unregisterBarPanel(root)

        Loader {
            active: root.screenSlug.length > 0

            sourceComponent: IpcHandler {
                function hide(): void {
                    root.setBarVisible(false);
                }

                function reveal(): void {
                    root.setBarVisible(true);
                }

                function toggle(): void {
                    root.setBarVisible(!root.barVisible);
                }

                function outputName(): string {
                    return root.screen ? root.screen.name : "";
                }

                target: root.ipcTarget
            }
        }

        anchors {
            top: true
            left: true
            right: true
        }

        ColAnim {}

        Rectangle {
            id: bar

            function hidden(val) {
                if (val) {
                    bar.y = -(Config.bar.height);
                    hideTimer.start();
                } else {
                    root.barEnabled = true;
                    bar.y = Config.bar.padding;
                    bar.visible = true;
                }
            }

            y: Config.bar.padding
            visible: root.barEnabled && !States.barsLocked
            anchors.horizontalCenter: parent.horizontalCenter
            implicitWidth: root.screen.width - Config.bar.padding * 2
            implicitHeight: Config.bar.height
            height: Config.bar.height
            color: States.ecoMode ? Theme.bge : Theme.bg
            radius: Config.appearance.cornerRadius

            Behavior on y {
                NumberAnimation {
                    duration: Config.appearance.animDuration * 2
                    easing.type: Easing.OutQuint
                }
            }

            // startup animation
            transform: Translate {
                id: launchSequence

                y: -(Config.bar.height + Config.bar.padding)

                Behavior on y {
                    NumberAnimation {
                        duration: Config.appearance.animDuration * 5
                        easing.type: Easing.OutQuint
                    }
                }
            }

            Component.onCompleted: launchSequence.y = 0

            // dynamic bar border
            Loader {
                id: barBorder

                z: 1
                active: Config.appearance.borderWidth > 0
                visible: barBorder.active

                sourceComponent: Bar.DynamicFrame {
                    barWidth: bar.width
                    barHeight: bar.height
                }
            }

            // sections
            Loader {
                id: sectionsLoader

                active: root.barEnabled && !States.barsLocked
                visible: sectionsLoader.active
                Layout.alignment: Qt.AlignCenter
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12

                sourceComponent: RowLayout {
                    Bar.Left {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.alignment: Qt.AlignLeft
                    }

                    Bar.Center {
                        Layout.fillWidth: false
                        Layout.preferredWidth: 400
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Bar.Right {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.alignment: Qt.AlignRight
                    }
                }
            }

            Timer {
                id: hideTimer

                interval: Config.appearance.animDuration * 2

                onTriggered: {
                    if (root.barVisible)
                        return;
                    root.barEnabled = false;
                }
            }
        }

        Region {
            id: itemsRegions

            regions: regions.instances
        }

        Variants {
            id: regions

            model: States.dropdownRevealed ? getAllVisibleItems() :
                                             root.contentItem.children

            delegate: Region {
                required property Item modelData

                item: modelData
            }
        }

        Variants {
            id: dropdownBlurVariants

            model: States.dropdownRevealed ? root.getBlurItems() : []

            delegate: Region {
                required property Item modelData

                item: modelData
                radius: modelData.blurRadius
            }
        }

        Connections {
            function onDropdownRevealedChanged() {
                regions.model = States.dropdownRevealed ? getAllVisibleItems() :
                                                          root.contentItem.children;
                itemsRegions.changed();
                Qt.callLater(root.refreshBlur);
            }

            target: States
        }

        Connections {
            // post-start region refresh
            function onYChanged() {
                itemsRegions.changed();
                root.refreshBlur();
            }

            target: launchSequence
        }

        Connections {
            function onYChanged() {
                if (States.dropdownRevealed)
                    root.refreshBlur();
            }

            target: bar
        }
    }
}
