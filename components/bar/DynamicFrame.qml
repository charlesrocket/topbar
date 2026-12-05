import QtQuick
import QtQuick.Shapes

import qs.core

Item {
    id: root

    required property int barWidth
    required property int barHeight
    property int sw: Config.appearance.borderWidth > 0
                     ? Config.appearance.borderWidth : 0
    property int cr: Config.appearance.cornerRadius
    property int ramp: cr * 2
    readonly property real h: sw / 2
    readonly property real r: Math.max(cr - h, 0)
    readonly property real rr: ramp + h
    readonly property real yb: barHeight - h
    readonly property bool wantOpen: !!States.dropdownOwner
                                     && States.dropdownOwner.show
    property real reveal: wantOpen ? 1 : 0
    readonly property bool hasGeom: States.dropdownWidth > 0
    readonly property real dw: hasGeom ? Math.round(States.dropdownWidth) : 0
    readonly property real dh: Math.round(States.dropdownHeight)
    readonly property real dx: hasGeom ? Math.round(States.dropdownX) :
                                         Math.round(barWidth / 2)
    readonly property real xl: dx - ramp            // left ramp start
    readonly property real xr: dx + dw + ramp       // right ramp start

    z: 100

    Behavior on reveal {
        NumberAnimation {
            duration: Config.appearance.animDuration / 2
            easing.type: root.wantOpen ? Easing.OutCubic : Easing.InCubic
        }
    }

    // base
    Shape {
        ShapePath {
            strokeColor: Config.colors.border
            strokeWidth: root.sw
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            startX: root.xl
            startY: root.yb

            PathLine {
                x: root.cr
                y: root.yb
            }

            PathArc {
                x: root.h
                y: root.barHeight - root.cr
                radiusX: root.r
                radiusY: root.r
            }

            PathLine {
                x: root.h
                y: root.cr
            }

            PathArc {
                x: root.cr
                y: root.h
                radiusX: root.r
                radiusY: root.r
            }

            PathLine {
                x: root.barWidth - root.cr
                y: root.h
            }

            PathArc {
                x: root.barWidth - root.h
                y: root.cr
                radiusX: root.r
                radiusY: root.r
            }

            PathLine {
                x: root.barWidth - root.h
                y: root.barHeight - root.cr
            }

            PathArc {
                x: root.barWidth - root.cr
                y: root.yb
                radiusX: root.r
                radiusY: root.r
            }

            PathLine {
                x: root.xr
                y: root.yb
            }
        }
    }

    // gap
    Shape {
        visible: root.reveal < 1
        opacity: 1 - root.reveal

        ShapePath {
            strokeColor: Config.colors.border
            strokeWidth: root.sw
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            startX: root.xr
            startY: root.yb

            PathLine {
                x: root.xl
                y: root.yb
            }
        }
    }

    // dropdown outline
    Shape {
        visible: root.reveal > 0
        opacity: root.reveal

        ShapePath {
            strokeColor: Config.colors.border
            strokeWidth: root.sw
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            startX: root.xr
            startY: root.yb

            PathArc {
                x: root.dx + root.dw - root.h
                y: root.barHeight + root.ramp
                radiusX: root.rr
                radiusY: root.rr
                direction: PathArc.Counterclockwise
            }

            PathLine {
                x: root.dx + root.dw - root.h
                y: root.barHeight + root.dh - root.cr
            }

            PathArc {
                x: root.dx + root.dw - root.cr
                y: root.barHeight + root.dh - root.h
                radiusX: root.r
                radiusY: root.r
            }

            PathLine {
                x: root.dx + root.cr
                y: root.barHeight + root.dh - root.h
            }

            PathArc {
                x: root.dx + root.h
                y: root.barHeight + root.dh - root.cr
                radiusX: root.r
                radiusY: root.r
            }

            PathLine {
                x: root.dx + root.h
                y: root.barHeight + root.ramp
            }

            PathArc {
                x: root.xl
                y: root.yb
                radiusX: root.rr
                radiusY: root.rr
                direction: PathArc.Counterclockwise
            }
        }
    }
}
