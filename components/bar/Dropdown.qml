import QtQuick
import QtQuick.Shapes

import qs.core

Item {
    id: root

    property alias timer: hideTimer
    property bool show: false
    property int offset: 0
    required property var boxParent
    default property alias content: contentArea.data
    readonly property Item barItem: {
        let it = root.parent;
        while (it && it.parent && it.parent.parent)
            it = it.parent;
        return it;
    }

    onShowChanged: {
        if (show) {
            States.dropdownOwner = root;

            let barItem = root.parent;
            while (barItem && barItem.parent && barItem.parent.parent)
                barItem = barItem.parent;

            const left = root.mapToItem(barItem, dropdown.x, 0).x;

            States.dropdownX = Math.round(left - Config.bar.padding);
            States.dropdownWidth = dropdown.width;
            States.dropdownHeight = dropdown.height;
            States.dropdownY = dropdown.y;
        }
    }

    Item {
        id: dropdown

        visible: false
        width: Math.ceil(contentArea.implicitWidth)
        height: Math.ceil(contentArea.implicitHeight)
        x: Math.round(root.boxParent.width / 2 - width / 2)
        y: {
            if (root.offset > 0) {
                return root.offset;
            }

            let topItem = root.parent;
            while (topItem && topItem.parent) {
                topItem = topItem.parent;
            }

            if (topItem) {
                const boxToTop = root.boxParent.mapToItem(topItem, 0, 0);
                const parentToTop = root.parent.mapToItem(topItem, 0, 0);
                const result = boxToTop.y - parentToTop.y
                      + root.boxParent.height + (Config.bar.padding) - 1;
                return result;
            }

            const mapped = root.boxParent.mapToItem(root.parent, 0, 0);
            const result = mapped.y + root.boxParent.height + (
                      Config.bar.padding) - 1;
            return result;
        }
        opacity: 0
        scale: 0
        transformOrigin: Item.Top

        states: [
            State {
                name: "visible"
                when: root.show

                PropertyChanges {
                    dropdown.opacity: 1
                    dropdown.scale: 1
                }
            },
            State {
                name: "hidden"
                when: !root.show

                PropertyChanges {
                    dropdown.opacity: 0
                    dropdown.scale: 0.65
                }
            }
        ]
        transitions: [
            Transition {
                from: "hidden"
                to: "visible"

                SequentialAnimation {
                    PropertyAction {
                        target: dropdown
                        property: "visible"
                        value: true
                    }

                    ParallelAnimation {
                        NumberAnimation {
                            property: "opacity"
                            duration: Config.appearance.animDuration / 2
                            easing.type: Easing.OutCubic
                        }

                        NumberAnimation {
                            property: "scale"
                            duration: Config.appearance.animDuration / 2
                            easing.type: Easing.OutCubic
                        }
                    }

                    PropertyAction {
                        target: States
                        property: "dropdownRevealed"
                        value: true
                    }
                }
            },
            Transition {
                from: "visible"
                to: "hidden"

                SequentialAnimation {
                    ParallelAnimation {
                        NumberAnimation {
                            property: "opacity"
                            duration: Config.appearance.animDuration / 2
                            easing.type: Easing.InCubic
                        }

                        NumberAnimation {
                            property: "scale"
                            duration: Config.appearance.animDuration / 2
                            easing.type: Easing.InCubic
                        }
                    }

                    PropertyAction {
                        target: dropdown
                        property: "visible"
                        value: false
                    }

                    ScriptAction {
                        script: {
                            if (States.dropdownOwner === root) {
                                States.dropdownX = 0;
                                States.dropdownWidth = 0;
                                States.dropdownHeight = 0;
                                States.dropdownY = 0;
                                States.dropdownOwner = null;
                            }
                        }
                    }
                }
            }
        ]

        Shape {
            id: ramp

            preferredRendererType: Shape.CurveRenderer
            anchors.fill: parent

            ShapePath {
                strokeColor: "transparent"
                strokeWidth: -1
                fillColor: States.ecoMode ? Config.colors.bge : Config.colors.bg
                startX: -(Config.appearance.cornerRadius * 2)
                startY: 0

                PathArc {
                    x: 0
                    y: Config.appearance.cornerRadius * 2
                    radiusX: Config.appearance.cornerRadius * 2
                    radiusY: Config.appearance.cornerRadius * 2
                }

                PathLine {
                    x: 0
                    y: dropdown.height - Config.appearance.cornerRadius
                }

                PathArc {
                    x: Config.appearance.cornerRadius
                    y: dropdown.height
                    direction: PathArc.Counterclockwise
                    radiusX: Config.appearance.cornerRadius
                    radiusY: Config.appearance.cornerRadius
                }

                PathLine {
                    x: dropdown.width - Config.appearance.cornerRadius
                    y: dropdown.height
                }

                PathArc {
                    x: dropdown.width
                    y: dropdown.height - Config.appearance.cornerRadius
                    direction: PathArc.Counterclockwise
                    radiusX: Config.appearance.cornerRadius
                    radiusY: Config.appearance.cornerRadius
                }

                PathLine {
                    x: dropdown.width
                    y: Config.appearance.cornerRadius * 2
                }

                PathArc {
                    x: dropdown.width + Config.appearance.cornerRadius * 2
                    y: 0
                    radiusX: Config.appearance.cornerRadius * 2
                    radiusY: Config.appearance.cornerRadius * 2
                }
            }
        }

        // ext-background-effect markers
        Item {
            property bool blurSurface: true
            property real blurRadius: Config.appearance.cornerRadius

            anchors.fill: parent
        }

        Item {
            id: contentArea

            z: 0
            implicitWidth: children.length > 0 ? children[0].implicitWidth : 0
            implicitHeight: children.length > 0 ? children[0].implicitHeight : 0
        }

        HoverHandler {
            id: dropdownHover

            grabPermissions: PointerHandler.TakeOverForbidden

            onHoveredChanged: {
                if (hovered) {
                    hideTimer.stop();
                } else {
                    hideTimer.start();
                }
            }
        }
    }

    Timer {
        id: hideTimer

        interval: 120
        repeat: false

        onTriggered: {
            if (!dropdownHover.hovered) {
                root.show = false;
                States.dropdownRevealed = false;
            }

            if (States.dashboardPresent)
                States.dashboardPresent = false;
        }
    }
}
