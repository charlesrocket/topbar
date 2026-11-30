import QtQuick
import QtQuick.Layouts

import qs.core
import qs.widgets
import qs.widgets.mango as Mango
import qs.widgets.nullspace as Nullspace

RowLayout {
    Layout.preferredWidth: parent.width / 3
    spacing: 6

    Loader {
        id: wrkspc

        active: Config.bar.widgets.workspaces
        visible: wrkspc.active
        asynchronous: true
        Layout.alignment: Qt.AlignVCenter
        sourceComponent: active ? workspacesComponent : null
    }

    Separator {
        visible: layouts.visible && wrkspc.visible
    }

    Loader {
        id: layouts

        active: Config.bar.widgets.layouts
        visible: layouts.active
        asynchronous: true
        Layout.leftMargin: 2

        sourceComponent: Nullspace.Layouts {}
    }

    Component {
        id: workspacesComponent

        RowLayout {
            Loader {
                asynchronous: true
                sourceComponent: switch (States.desktop) {
                                 case "nullspace":
                                     return nullspace;
                                 case "mango":
                                     return mango;
                                 default:
                                     return xdgws;
                                 }
            }

            Component {
                id: xdgws

                Workspaces {
                    names: [Config.workspaces.one, Config.workspaces.two,
                        Config.workspaces.three, Config.workspaces.four,
                        Config.workspaces.five, Config.workspaces.six,
                        Config.workspaces.seven, Config.workspaces.eight,
                        Config.workspaces.nine, Config.workspaces.zero]
                }
            }

            Component {
                id: nullspace

                Nullspace.Workspaces {
                    names: [Config.workspaces.one, Config.workspaces.two,
                        Config.workspaces.three, Config.workspaces.four,
                        Config.workspaces.five, Config.workspaces.six,
                        Config.workspaces.seven, Config.workspaces.eight,
                        Config.workspaces.nine, Config.workspaces.zero]
                }
            }

            Component {
                id: mango

                Mango.Workspaces {
                    names: [Config.workspaces.one, Config.workspaces.two,
                        Config.workspaces.three, Config.workspaces.four,
                        Config.workspaces.five, Config.workspaces.six,
                        Config.workspaces.seven, Config.workspaces.eight,
                        Config.workspaces.nine, Config.workspaces.zero]
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
    }
}
