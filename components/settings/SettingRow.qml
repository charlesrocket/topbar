import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import qs
import qs.core

RowLayout {
    id: root

    required property string label
    required property var targetObject
    required property string targetProperty
    required property string valueType
    property real descriptionMaxWidth: Math.max(120, width * 0.45)
    property int rowWidth: 100
    property bool first
    property bool last
    property real sliderFrom: 0
    property real sliderTo: 100
    property bool _hoverArmed: false
    property point _hoverScenePos
    property real sliderStepSize: 1
    property string description: ""
    property bool status: false
    property bool integrationConnected: valueType === "integration" ? status :
                                                                      false
    property var comboOptions: []

    signal comboChanged(string value)
    signal logoutRequested

    function resolveColor() {
        const obj = root.targetObject;
        const prop = root.targetProperty;
        const v = obj[prop];

        if (v !== "" && v !== undefined && v !== null)
            return v;

        if (obj === Theme.palette) {
            if (prop === "card")
                return Theme.card;
        }

        return "transparent";
    }

    function colorToHex(c) {
        function h(v) {
            return Math.round(v * 255).toString(16).padStart(2, '0');
        }
        return "#" + h(c.a) + h(c.r) + h(c.g) + h(c.b);
    }

    Layout.fillWidth: true
    Layout.preferredHeight: root.description === "" ? 32 : Math.max(32,
                                                                    labelColumn.height
                                                                    + 16)
    spacing: 14

    SettingRect {
        id: rowRect

        property bool expanded: root._hoverArmed && (root.valueType
                                                     === "string"
                                                     || root.valueType
                                                     === "font"
                                                     || root.valueType
                                                     === "path"
                                                     || root.valueType
                                                     === "int")

        first: root.first
        last: root.last
        Layout.fillHeight: true
        Layout.fillWidth: true

        HoverHandler {
            id: mouse

            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onHoveredChanged: {
                // TODO
                if (hovered) {
                    _hoverScenePos = point.scenePosition;
                    _hoverArmed = false;
                } else {
                    _hoverArmed = false;
                }
            }
            onPointChanged: {
                if (!hovered || _hoverArmed)
                    return;
                var dx = point.scenePosition.x - _hoverScenePos.x;
                var dy = point.scenePosition.y - _hoverScenePos.y;

                if (dx * dx + dy * dy > 9)
                    _hoverArmed = true;
            }
        }

        Item {
            id: contentRow

            readonly property real gap: 12

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            height: Math.max(32, labelColumn.height)

            // label + description
            Item {
                id: labelColumn

                readonly property real labelWidth: labelText.implicitWidth + (
                                                       statusDot.visible
                                                       ? statusDot.width + 8 :
                                                         0)
                readonly property real descWidth: descriptionText.visible
                                                  ? Math.ceil(
                                                        descMeasure.contentWidth)
                                                    + 2 : 0

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(root.descriptionMaxWidth, Math.max(labelWidth,
                                                                   descWidth))
                height: labelRow.height + (descriptionText.visible
                                           ? descriptionText.implicitHeight + 2 :
                                             0)

                Text {
                    id: descMeasure

                    visible: false
                    width: root.descriptionMaxWidth
                    wrapMode: Text.WordWrap
                    text: root.description
                    font: descriptionText.font
                }

                Item {
                    id: labelRow

                    anchors.left: parent.left
                    anchors.top: parent.top
                    width: parent.width
                    height: Math.max(labelText.implicitHeight, statusDot.height)

                    Text {
                        id: labelText

                        anchors.left: parent.left
                        width: parent.width
                        elide: Text.ElideRight
                        text: root.label
                        font.family: Config.appearance.fontFamily
                        font.pixelSize: Config.appearance.fontSize
                        color: Theme.fg
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        id: statusDot

                        visible: root.valueType === "integration"
                        x: labelText.x + labelText.contentWidth + 8
                        width: 8
                        height: 14
                        radius: 4
                        color: root.integrationConnected ? Theme.green :
                                                           Theme.red
                        border.color: Qt.darker(color, 1.3)
                        border.width: 1

                        Behavior on color {
                            ColAnim {}
                        }
                    }
                }

                Text {
                    id: descriptionText

                    anchors.left: parent.left
                    anchors.top: labelRow.bottom
                    anchors.topMargin: 2
                    width: parent.width
                    wrapMode: Text.WordWrap
                    visible: root.description !== ""
                    text: root.description
                    font.family: Config.appearance.fontFamily
                    font.pixelSize: Config.appearance.fontSize - 2
                    color: Theme.fg
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // separator
            Rectangle {
                id: fillLine

                anchors.left: labelColumn.right
                anchors.leftMargin: contentRow.gap
                anchors.right: controlItem.left
                anchors.rightMargin: contentRow.gap
                anchors.verticalCenter: parent.verticalCenter
                height: 2
                visible: width > 0
                color: Theme.passive

                Rectangle {
                    visible: root.description.length > 0
                    width: 2
                    height: labelColumn.height / 2
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.passive
                }
            }

            // control element
            Item {
                id: controlItem

                readonly property real collapsedWidth: root.valueType
                                                       === "color" ? 40 :
                                                                     root.valueType
                                                                     === "bool"
                                                                     ? 48 : root.valueType
                                                                       === "integration"
                                                                       ? 110 : root.valueType
                                                                         === "combo"
                                                                         ? 160 : root.rowWidth
                readonly property real expandedWidth: Math.max(collapsedWidth,
                                                               Math.min(rowRect.width
                                                                        / 2, contentRow.width
                                                                        - labelColumn.width
                                                                        - contentRow.gap
                                                                        * 2 - 16))
                property real targetWidth: rowRect.expanded ? expandedWidth :
                                                              collapsedWidth
                property real animatedWidth: targetWidth

                width: Math.round(animatedWidth)
                height: 32
                x: Math.round(contentRow.width - width)
                anchors.verticalCenter: parent.verticalCenter

                Behavior on animatedWidth {
                    NumberAnimation {
                        duration: Config.appearance.animDuration * 2
                        easing.type: Easing.OutQuint
                    }
                }

                // color
                Rectangle {
                    id: colorSwatch

                    visible: root.valueType === "color"
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    implicitHeight: 24
                    color: visible ? root.resolveColor() : "transparent"
                    border.color: colorMouseArea.containsMouse ? Theme.action :
                                                                 Theme.border
                    border.width: 1
                    radius: Config.appearance.cornerRadius

                    Behavior on border.color {
                        ColAnim {}
                    }

                    MouseArea {
                        id: colorMouseArea

                        anchors.fill: parent
                        hoverEnabled: true

                        onClicked: colorDialog.open()
                    }

                    ColorDialog {
                        id: colorDialog

                        title: qsTr("Select %1").arg(root.label)
                        selectedColor: root.resolveColor()
                        options: ColorDialog.ShowAlphaChannel

                        onAccepted: root.targetObject[root.targetProperty]
                                    = root.colorToHex(colorDialog.selectedColor)
                    }
                }

                // string
                TextField {
                    id: textField

                    visible: root.valueType === "string"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.left: parent.left
                    font.family: Config.appearance.fontFamily
                    font.pixelSize: Config.appearance.fontSize - 2
                    implicitHeight: 24
                    selectionColor: Theme.action
                    horizontalAlignment: Text.AlignHCenter
                    selectedTextColor: States.ecoMode ? Theme.bge : Theme.bg
                    color: activeFocus ? Theme.fg : "transparent"

                    background: Rectangle {
                        color: Theme.card
                        border.color: parent.activeFocus ? Theme.action :
                                                           Theme.border
                        border.width: 1
                        radius: Config.appearance.cornerRadius

                        Behavior on border.color {
                            ColAnim {}
                        }
                    }

                    Component.onCompleted: {
                        text = root.targetObject[root.targetProperty].toString(
                                    );
                    }
                    onEditingFinished: {
                        root.targetObject[root.targetProperty] = text;
                    }

                    Text {
                        id: elidedText

                        z: 1
                        anchors.fill: parent
                        anchors.margins: 6
                        text: textField.text
                        elide: Text.ElideLeft
                        font: textField.font
                        color: Theme.fg
                        horizontalAlignment: textField.horizontalAlignment
                        verticalAlignment: Text.AlignVCenter
                        visible: !textField.activeFocus
                        enabled: false
                    }
                }

                // integer
                RowLayout {
                    id: intSliderRow

                    visible: root.valueType === "int"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.left: parent.left
                    spacing: 10

                    Slider {
                        id: intSlider

                        Layout.fillWidth: true
                        from: root.sliderFrom
                        to: root.sliderTo
                        stepSize: root.sliderStepSize
                        live: true

                        background: Rectangle {
                            x: intSlider.leftPadding
                            y: intSlider.topPadding + intSlider.availableHeight
                               / 2 - height / 2
                            width: intSlider.availableWidth
                            implicitHeight: 4
                            height: implicitHeight
                            radius: 2
                            color: Theme.passive

                            Rectangle {
                                width: intSlider.visualPosition * parent.width
                                height: parent.height
                                radius: 2
                                color: Theme.accent
                            }
                        }
                        handle: Rectangle {
                            x: intSlider.leftPadding + intSlider.visualPosition
                               * (intSlider.availableWidth - width)
                            y: intSlider.topPadding + intSlider.availableHeight
                               / 2 - height / 2
                            implicitWidth: 20
                            implicitHeight: 20
                            radius: 10
                            color: Theme.fg
                            border.color: intSlider.pressed ? Theme.action :
                                                              Theme.border
                            border.width: 1

                            Behavior on border.color {
                                ColAnim {}
                            }
                        }

                        Component.onCompleted: {
                            value = root.targetObject[root.targetProperty];
                        }
                        onMoved: {
                            root.targetObject[root.targetProperty] = Math.round(
                                        value);
                        }
                    }

                    Text {
                        id: intValueText

                        Layout.preferredWidth: 30
                        text: Math.round(intSlider.value)
                        font.family: Config.appearance.fontFamily
                        font.pixelSize: Config.appearance.fontSize - 2
                        font.bold: true
                        color: Theme.fg
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                // path
                Loader {
                    id: pathLoader

                    active: root.valueType === "path"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.left: parent.left

                    sourceComponent: Rectangle {
                        id: pathField

                        implicitHeight: 24
                        color: Theme.card
                        border.color: pathMouseArea.containsMouse
                                      ? Theme.action : Theme.border
                        border.width: 1
                        radius: Config.appearance.cornerRadius

                        Behavior on border.color {
                            ColAnim {}
                        }

                        Text {
                            id: pathText

                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            font.family: Config.appearance.fontFamily
                            font.pixelSize: Config.appearance.fontSize - 2
                            color: Theme.fg
                            elide: Text.ElideLeft
                            horizontalAlignment: Qt.AlignRight
                            text: root.targetObject[root.targetProperty] || qsTr(
                                      "Select a file")
                        }

                        MouseArea {
                            id: pathMouseArea

                            anchors.fill: parent
                            hoverEnabled: true

                            onClicked: pathDialog.open()
                        }

                        FileDialog {
                            id: pathDialog

                            title: qsTr("Select %1").arg(root.label.toLowerCase(
                                                             ))

                            Component.onCompleted: {
                                var current
                                        = root.targetObject[root.targetProperty];

                                if (typeof current === "string"
                                        && current.length > 0) {
                                    var idx = current.lastIndexOf("/");
                                    var dir = idx >= 0 ? current.substring(0,
                                                                           idx) : "";

                                    if (dir.length > 0)
                                        currentFolder = "file://" + dir;
                                }
                            }
                            onAccepted: {
                                var path = selectedFile.toString().replace(
                                            /^file:\/{2,3}/, "/");

                                root.targetObject[root.targetProperty]
                                        = decodeURIComponent(path);
                            }
                        }
                    }
                }

                // font
                Loader {
                    id: fontLoader

                    active: root.valueType === "font"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.left: parent.left

                    sourceComponent: Rectangle {
                        id: fontField

                        implicitHeight: 24
                        color: Theme.card
                        border.color: fontMouseArea.containsMouse
                                      ? Theme.action : Theme.border
                        border.width: 1
                        radius: Config.appearance.cornerRadius

                        Behavior on border.color {
                            ColAnim {}
                        }

                        Text {
                            id: fontText

                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            font.family: Config.appearance.fontFamily
                            font.pixelSize: Config.appearance.fontSize - 2
                            color: Theme.fg
                            elide: Text.ElideLeft
                            horizontalAlignment: Qt.AlignRight
                            text: root.targetObject[root.targetProperty] || qsTr(
                                      "Select a font")
                        }

                        MouseArea {
                            id: fontMouseArea

                            anchors.fill: parent
                            hoverEnabled: true

                            onClicked: fontDialog.open()
                        }

                        FontDialog {
                            id: fontDialog

                            title: qsTr("Select %1").arg(root.label.toLowerCase(
                                                             ))

                            Component.onCompleted: {
                                var current
                                        = root.targetObject[root.targetProperty];
                                if (typeof current === "string"
                                        && current.length > 0)
                                    currentFont.family = current;
                            }
                            onAccepted: {
                                root.targetObject[root.targetProperty]
                                        = fontDialog.selectedFont.family;
                            }
                        }
                    }
                }

                // bool
                Switch {
                    id: boolSwitch

                    visible: root.valueType === "bool"
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    padding: 0
                    implicitWidth: 48
                    implicitHeight: 24
                    checked: root.targetObject[root.targetProperty]

                    indicator: Rectangle {
                        implicitWidth: 48
                        implicitHeight: 24
                        radius: 12
                        color: parent.checked ? Theme.accent : Theme.passive
                        border.color: Theme.border
                        border.width: 1

                        Behavior on color {
                            ColAnim {}
                        }

                        Rectangle {
                            x: parent.parent.checked ? parent.width - width - 2 :
                                                       2
                            y: 2
                            width: 20
                            height: 20
                            radius: 10
                            color: Theme.fg

                            Behavior on x {
                                NumberAnimation {
                                    duration: Config.appearance.animDuration
                                }
                            }
                        }
                    }

                    onToggled: root.targetObject[root.targetProperty] = checked
                }

                // integration
                RowLayout {
                    id: integrationRow

                    visible: root.valueType === "integration"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    spacing: 10

                    Button {
                        id: logoutButton

                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredHeight: 24
                        Layout.preferredWidth: logoutContent.implicitWidth + 20
                        text: ""
                        font.family: "Symbols Nerd Font"
                        font.pixelSize: Config.appearance.fontSize - 3

                        background: Rectangle {
                            color: Theme.card
                            border.color: logoutButton.hovered ? Theme.action :
                                                                 Theme.border
                            border.width: 1
                            radius: Config.appearance.cornerRadius

                            Behavior on border.color {
                                ColAnim {}
                            }
                        }
                        contentItem: Text {
                            id: logoutContent

                            text: logoutButton.text
                            font: logoutButton.font
                            color: Theme.fg
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: root.logoutRequested()
                    }

                    Switch {
                        id: integrationSwitch

                        Layout.alignment: Qt.AlignVCenter
                        padding: 0
                        implicitWidth: 48
                        implicitHeight: 24
                        checked: root.targetObject[root.targetProperty]

                        indicator: Rectangle {
                            implicitWidth: 48
                            implicitHeight: 24
                            radius: 12
                            color: parent.checked ? Theme.accent : Theme.passive
                            border.color: Theme.border
                            border.width: 1

                            Behavior on color {
                                ColAnim {}
                            }

                            Rectangle {
                                x: parent.parent.checked ? parent.width - width
                                                           - 2 : 2
                                y: 2
                                width: 20
                                height: 20
                                radius: 10
                                color: Theme.fg

                                Behavior on x {
                                    NumberAnimation {
                                        duration: Config.appearance.animDuration
                                    }
                                }
                            }
                        }

                        onToggled: root.targetObject[root.targetProperty]
                                   = checked
                    }
                }

                // combo
                ComboBox {
                    id: comboBox

                    visible: root.valueType === "combo"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.left: parent.left
                    implicitHeight: 24
                    padding: 0
                    topPadding: 0
                    bottomPadding: 0
                    leftPadding: 0
                    rightPadding: 0
                    model: root.comboOptions
                    currentIndex: {
                        var v = root.targetObject[root.targetProperty];
                        var i = root.comboOptions.indexOf(v);
                        return i >= 0 ? i : 0;
                    }

                    background: Rectangle {
                        color: Theme.card
                        border.color: comboBox.hovered
                                      || comboBox.popup.visible ? Theme.action :
                                                                  Theme.border
                        border.width: 1
                        radius: Config.appearance.cornerRadius

                        Behavior on border.color {
                            ColAnim {}
                        }
                    }
                    contentItem: Text {
                        leftPadding: 12
                        rightPadding: 24
                        text: comboBox.displayText
                        font.family: Config.appearance.fontFamily
                        font.pixelSize: Config.appearance.fontSize - 2
                        color: Theme.fg
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                    indicator: Text {
                        x: comboBox.width - width - 10
                        y: (comboBox.height - height) / 2
                        text: ""
                        color: Theme.fg
                        font.family: "Symbols Nerd Font"
                        font.pixelSize: Config.appearance.fontSize - 2
                    }
                    delegate: ItemDelegate {
                        id: del

                        width: comboBox.popup.width - 2
                        height: 28
                        highlighted: comboBox.highlightedIndex === index

                        contentItem: Text {
                            leftPadding: 12
                            text: modelData
                            color: Theme.fg
                            font.family: Config.appearance.fontFamily
                            font.pixelSize: Config.appearance.fontSize - 2
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: del.highlighted || del.hovered ? Qt.rgba(
                                                                        Theme.accent.r,
                                                                        Theme.accent.g,
                                                                        Theme.accent.b,
                                                                        0.2) : "transparent"
                        }
                    }
                    popup: Popup {
                        y: comboBox.height + 2
                        width: comboBox.width
                        padding: 1
                        implicitHeight: Math.min(contentItem.implicitHeight + 2,
                                                 240)

                        contentItem: ListView {
                            clip: true
                            implicitHeight: contentHeight
                            model: comboBox.popup.visible
                                   ? comboBox.delegateModel : null
                            currentIndex: comboBox.highlightedIndex
                        }
                        background: Rectangle {
                            radius: Config.appearance.cornerRadius
                            color: Theme.bge

                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: Theme.card
                                border.width: 1
                                border.color: Theme.border
                            }
                        }
                    }

                    onActivated: index => {
                        var value = root.comboOptions[index];
                        root.targetObject[root.targetProperty] = value;
                        root.comboChanged(value);
                    }
                }
            }
        }
    }
}
