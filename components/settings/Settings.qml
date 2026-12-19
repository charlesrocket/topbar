import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import Quickshell

import TopBar

import qs
import qs.core

FloatingWindow {
    id: root

    property int gap: 6
    property int fontSize: Config.appearance.fontSize

    function validateSection(obj, section, key, offset) {
        var configCount = Utils.getPropertyCount(obj);

        if (offset != null)
            configCount -= offset;

        if (configCount != section.children.length)
            console.warn("Validation failed for " + key + " " + configCount
                         + " != " + section.children.length);
    }

    function unit(v, word) {
        return v + " " + word + (v === 1 ? "" : "s");
    }

    minimumSize: Qt.size(980, 640)
    title: "Preferences"
    color: "transparent"

    onClosed: {
        States.settingsPresent = false;
    }

    contentItem {
        focus: true

        Keys.onPressed: event => {
            if (event.key == Qt.Key_Escape) {
                States.settingsPresent = false;
            }
        }
    }

    MouseArea {
        anchors.fill: parent

        onClicked: States.settingsPresent = false
    }

    FileDialog {
        id: fileDialog

        title: "Select profile image"
        nameFilters: ["Image files (*.png *.jpg *.jpeg *.bmp *.gif *.svg)"]

        onAccepted: {
            var path = fileDialog.selectedFile;
            if (path)
                States.changeUserIcon(path);
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bge
        radius: Config.appearance.cornerRadius

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 0

            // vertical tab bar + content
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // tab bar
                Rectangle {
                    color: "transparent"
                    radius: Config.appearance.cornerRadius
                    Layout.preferredWidth: 186
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent

                        Rectangle {
                            color: Theme.card
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            radius: Config.appearance.cornerRadius

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Row {
                                    spacing: 6
                                    Layout.bottomMargin: 12
                                    Layout.alignment: Qt.AlignLeft

                                    Text {
                                        id: header

                                        color: Theme.fg
                                        font.family:
                                            Config.appearance.fontFamily
                                        font.pixelSize: 20
                                        font.bold: true
                                        text: "TopBar"
                                    }

                                    Text {
                                        color: Qt.rgba(header.color.r,
                                                       header.color.g,
                                                       header.color.b, 0.5)
                                        font.family: header.font.family
                                        font.pixelSize: 16
                                        anchors.baseline: header.baseline
                                        text: Version.major + "."
                                              + Version.minor
                                    }
                                }

                                Repeater {
                                    model: ["General", "Appearance", "Bar",
                                        "Notifications", "Services", "Desktop",
                                        "Dock", "Spaces", "Lockscreen",
                                        "Session", "About"]

                                    delegate: Button {
                                        id: tabButton

                                        required property var modelData
                                        required property int index

                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 36
                                        checked: tabBar.currentIndex === index

                                        background: Rectangle {
                                            radius: Config.appearance.cornerRadius
                                            color: tabButton.checked
                                                   ? Theme.accent : (
                                                         tabButton.hovered
                                                         ? Qt.rgba(Theme.fg.r,
                                                                   Theme.fg.g,
                                                                   Theme.fg.b,
                                                                   0.08) : "transparent")

                                            Behavior on color {
                                                ColAnim {}
                                            }
                                        }
                                        contentItem: Text {
                                            text: tabButton.modelData
                                            font.family:
                                                Config.appearance.fontFamily
                                            font.pixelSize:
                                                Config.appearance.fontSize
                                            font.bold: tabButton.checked
                                            color: tabButton.checked
                                                   ? Theme.bge : Theme.fg
                                            leftPadding: 12
                                            verticalAlignment: Text.AlignVCenter
                                            horizontalAlignment: Text.AlignLeft
                                        }

                                        onClicked: tabBar.currentIndex = index
                                    }
                                }

                                Item {
                                    Layout.fillHeight: true
                                }

                                Text {
                                    id: saveFeedbackText

                                    Layout.alignment: Qt.AlignHCenter
                                    Layout.topMargin: 4
                                    Layout.bottomMargin: 2
                                    text: "DONE"
                                    color: Theme.green
                                    font.family: Config.appearance.fontFamily
                                    font.pixelSize: Config.appearance.fontSize
                                                    - 2
                                    opacity: 0
                                    visible: opacity > 0
                                }

                                Button {
                                    id: saveButton

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    visible: !Config.general.configWatch

                                    background: Rectangle {
                                        id: saveRectangle

                                        radius: Config.appearance.cornerRadius
                                        border.width:
                                            Config.appearance.borderWidth > 0
                                            ? Config.appearance.borderWidth : 1
                                        border.color: Theme.accent
                                        color: saveButton.pressed ? Qt.darker(
                                                                        Theme.accent,
                                                                        1.2) : (saveButton.hovered
                                                                                ? Theme.accent :
                                                                                  "transparent")

                                        Behavior on border.color {
                                            enabled: !saveFeedback.running &&
                                                     !failFeedback.running

                                            ColorAnimation {
                                                duration: Config.appearance.animDuration
                                            }
                                        }
                                        Behavior on color {
                                            ColAnim {}
                                        }

                                        SequentialAnimation {
                                            id: saveFeedback

                                            ColorAnimation {
                                                target: saveRectangle
                                                property: "border.color"
                                                to: Theme.green
                                                duration: Config.appearance.animDuration
                                            }

                                            NumberAnimation {
                                                target: saveFeedbackText
                                                property: "opacity"
                                                to: 1
                                                duration: Config.appearance.animDuration
                                            }

                                            PauseAnimation {
                                                duration: Config.appearance.animDuration
                                                          * 6
                                            }

                                            ParallelAnimation {
                                                ColorAnimation {
                                                    target: saveRectangle
                                                    property: "border.color"
                                                    to: Theme.accent
                                                    duration: Config.appearance.animDuration
                                                }

                                                NumberAnimation {
                                                    target: saveFeedbackText
                                                    property: "opacity"
                                                    to: 0
                                                    duration: Config.appearance.animDuration
                                                }
                                            }
                                        }

                                        SequentialAnimation {
                                            id: failFeedback

                                            loops: 3

                                            ColorAnimation {
                                                target: saveRectangle
                                                property: "border.color"
                                                to: Theme.red
                                                duration: Config.appearance.animDuration
                                                          / 2
                                            }

                                            ColorAnimation {
                                                target: saveRectangle
                                                property: "border.color"
                                                to: Theme.accent
                                                duration: Config.appearance.animDuration
                                                          / 2
                                            }
                                        }
                                    }
                                    contentItem: Text {
                                        text: "Save"
                                        font.family:
                                            Config.appearance.fontFamily
                                        font.pixelSize:
                                            Config.appearance.fontSize
                                        font.bold: true
                                        color: Theme.fg
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    onClicked: {
                                        Config.save();
                                    }

                                    Connections {
                                        function onSaveFailed() {
                                            failFeedback.restart();
                                        }

                                        function onSaveSucceeded() {
                                            saveFeedback.restart();
                                        }

                                        target: Config
                                    }
                                }
                            }
                        }
                    }
                }

                // drives SwipeView currentIndex
                TabBar {
                    id: tabBar

                    visible: false

                    Repeater {
                        model: 11

                        TabButton {}
                    }
                }

                // content
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8

                    SwipeView {
                        currentIndex: tabBar.currentIndex
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        orientation: Qt.Vertical
                        interactive: false
                        clip: true

                        // general
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: generalScroll

                                ColumnLayout {
                                    width: generalScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "User"
                                    }

                                    ColumnLayout {
                                        Rectangle {
                                            color: Theme.card
                                            Layout.fillWidth: true
                                            implicitHeight: 100
                                            radius: Config.appearance.cornerRadius
                                            clip: true

                                            Canvas {
                                                id: stripes

                                                anchors.right: parent.right
                                                anchors.top: parent.top
                                                anchors.bottom: parent.bottom
                                                width: 92

                                                onPaint: {
                                                    var ctx = getContext("2d");
                                                    ctx.clearRect(0, 0, width,
                                                                  height);

                                                    var stripeWidth = 20;
                                                    var gap = 20;
                                                    var starts = [8,
                                                                  stripeWidth
                                                                  + gap, stripeWidth
                                                                  + gap];
                                                    var h = height;

                                                    ctx.fillStyle
                                                            = Theme.accent;

                                                    for (var i = 0; i
                                                         < starts.length; i++) {
                                                        var x0 = starts[i];
                                                        ctx.beginPath();
                                                        // top-left
                                                        ctx.moveTo(x0, 0);
                                                        // top-right
                                                        ctx.lineTo(x0
                                                                   + stripeWidth,
                                                                   0);
                                                        // bottom-right
                                                        ctx.lineTo(x0
                                                                   + stripeWidth
                                                                   + h, h);
                                                        // bottom-left
                                                        ctx.lineTo(x0 + h, h);
                                                        ctx.closePath();
                                                        ctx.fill();
                                                    }
                                                }

                                                Connections {
                                                    function onAccentChanged() {
                                                        stripes.requestPaint();
                                                    }

                                                    target: Theme
                                                }
                                            }

                                            RowLayout {
                                                id: userBox

                                                anchors.left: parent.left
                                                anchors.top: parent.top
                                                anchors.bottom: parent.bottom
                                                anchors.leftMargin: 12
                                                spacing: 12

                                                Item {
                                                    id: userImageCont

                                                    Layout.preferredWidth: 80
                                                    Layout.preferredHeight: 80

                                                    UserImage {
                                                        anchors.fill:
                                                            userImageCont
                                                        shadow: false
                                                    }

                                                    Canvas {
                                                        anchors.fill:
                                                            userImageCont

                                                        onPaint: {
                                                            var ctx = getContext(
                                                                        "2d");
                                                            var topY = height
                                                                    - 22;
                                                            var cx = width / 2;
                                                            var cy = height / 2;
                                                            var r = Math.min(
                                                                        width, height)
                                                                    / 2;

                                                            var dx = Math.sqrt(
                                                                        r * r - Math.pow(
                                                                            topY - cy,
                                                                            2));
                                                            var xLeft = cx - dx;
                                                            var xRight = cx
                                                                    + dx;

                                                            ctx.beginPath();
                                                            ctx.moveTo(xLeft,
                                                                       topY);
                                                            ctx.lineTo(xRight,
                                                                       topY);
                                                            ctx.arc(cx, cy, r,
                                                                    Math.atan2(
                                                                        topY - cy,
                                                                        xRight - cx),
                                                                    Math.atan2(
                                                                        topY - cy,
                                                                        xLeft - cx),
                                                                    false);
                                                            ctx.closePath();

                                                            ctx.fillStyle
                                                                    = Qt.rgba(0,
                                                                              0, 0, 0.6);
                                                            ctx.fill();
                                                        }
                                                    }

                                                    Text {
                                                        anchors.left:
                                                            parent.left
                                                        anchors.right:
                                                            parent.right
                                                        anchors.bottom:
                                                            parent.bottom
                                                        anchors.bottomMargin: 4
                                                        text: "EDIT"
                                                        horizontalAlignment:
                                                            Text.AlignHCenter
                                                        color: "white"
                                                        font.family:
                                                            "Hack Nerd Font"
                                                        font.pixelSize: 10
                                                        font.bold: true
                                                    }

                                                    MouseArea {
                                                        anchors.fill: parent
                                                        cursorShape:
                                                            Qt.PointingHandCursor

                                                        onClicked:
                                                            fileDialog.open()
                                                    }
                                                }

                                                ColumnLayout {
                                                    spacing: 6

                                                    RowLayout {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true

                                                        Text {
                                                            color: Theme.fg
                                                            font.pixelSize:
                                                                root.fontSize
                                                                * 1.8
                                                            font.bold: true
                                                            font.family:
                                                                Config.appearance.fontFamily
                                                            horizontalAlignment:
                                                                Text.AlignLeft
                                                            verticalAlignment:
                                                                Text.AlignVCenter
                                                            text: States.userName
                                                        }
                                                    }

                                                    RowLayout {
                                                        Text {
                                                            color: Theme.fg
                                                            font.family:
                                                                Config.appearance.fontFamily
                                                            font.pixelSize:
                                                                root.fontSize
                                                                * 1.1
                                                            horizontalAlignment:
                                                                Text.AlignLeft
                                                            verticalAlignment:
                                                                Text.AlignVCenter
                                                            text: States.user
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    ColumnLayout {
                                        width: parent.width
                                        spacing: root.gap

                                        SettingLabel {
                                            label: "System"
                                        }

                                        ColumnLayout {
                                            id: generalSection

                                            implicitWidth: parent.width
                                            spacing: root.gap

                                            Component.onCompleted: {
                                                root.validateSection(
                                                            Config.general,
                                                            generalSection,
                                                            "Config.general",
                                                            null);
                                            }

                                            SettingRow {
                                                label: "Locale"
                                                targetObject: Config.general
                                                targetProperty: "locale"
                                                valueType: "string"
                                                first: true
                                                description:
                                                    "Language, country, and character encoding."
                                            }

                                            SettingRow {
                                                label: "Wallpaper"
                                                targetObject: Config.general
                                                targetProperty: "wallpaper"
                                                valueType: "path"
                                            }

                                            SettingRow {
                                                label: "Config watch"
                                                targetObject: Config.general
                                                targetProperty: "configWatch"
                                                valueType: "bool"
                                                last: true
                                                description:
                                                    "Automatically save and reload the configuration file."
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // appearance
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: appearanceScroll

                                ColumnLayout {
                                    width: appearanceScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Theme"
                                    }

                                    ThemeRow {}

                                    ColumnLayout {
                                        implicitWidth: parent.width
                                        spacing: root.gap
                                        visible: Theme.isAuto

                                        SettingRow {
                                            label: "Auto source"
                                            targetObject: Config.appearance
                                            targetProperty: "autoSource"
                                            valueType: "combo"
                                            last: Config.appearance.autoSource
                                                  === "system"
                                            comboOptions: ["schedule", "system"]
                                        }

                                        SettingRow {
                                            label: "Dark from"
                                            targetObject: Config.appearance
                                            targetProperty: "autoDarkAt"
                                            valueType: "string"
                                            visible: Config.appearance.autoSource
                                                     === "schedule"
                                            description: "24-hour HH:MM."
                                        }

                                        SettingRow {
                                            label: "Light from"
                                            targetObject: Config.appearance
                                            targetProperty: "autoLightAt"
                                            valueType: "string"
                                            visible: Config.appearance.autoSource
                                                     === "schedule"
                                            last: true
                                            description: "24-hour HH:MM."
                                        }
                                    }

                                    SettingLabel {
                                        label: "Geometry"
                                    }

                                    ColumnLayout {
                                        id: appearanceSection

                                        implicitWidth: parent.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.appearance,
                                                        appearanceSection,
                                                        "Config.appearance", 6);
                                        }

                                        SettingRow {
                                            label: "Font family"
                                            targetObject: Config.appearance
                                            targetProperty: "fontFamily"
                                            valueType: "font"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Font Size"
                                            targetObject: Config.appearance
                                            targetProperty: "fontSize"
                                            valueType: "int"
                                            sliderFrom: 2
                                            sliderTo: 65
                                            sliderStepSize: 1
                                        }

                                        SettingRow {
                                            label: "Border width"
                                            targetObject: Config.appearance
                                            targetProperty: "borderWidth"
                                            valueType: "int"
                                            sliderFrom: 0
                                            sliderTo: 50
                                            sliderStepSize: 1
                                        }

                                        SettingRow {
                                            label: "Rounded corners"
                                            targetObject: Config.appearance
                                            targetProperty: "roundedCorners"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Corner radius"
                                            targetObject: Config.appearance
                                            targetProperty: "cornerRadius"
                                            valueType: "int"
                                            sliderFrom: 0
                                            sliderTo: 20
                                            sliderStepSize: 1
                                        }

                                        SettingRow {
                                            label: "Animation duration"
                                            targetObject: Config.appearance
                                            targetProperty: "animDuration"
                                            valueType: "int"
                                            sliderFrom: 0
                                            sliderTo: 1000
                                            sliderStepSize: 1
                                        }

                                        SettingRow {
                                            label: "Blur"
                                            targetObject: Config.appearance
                                            targetProperty: "blur"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Shadows"
                                            targetObject: Config.appearance
                                            targetProperty: "shadows"
                                            valueType: "bool"
                                            last: true
                                        }
                                    }

                                    SettingLabel {
                                        label: Theme.isDark ? "Colors (dark)" :
                                                              "Colors (light)"
                                    }

                                    ColumnLayout {
                                        id: colorsSection

                                        implicitWidth: parent.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(Theme.palette,
                                                                 colorsSection,
                                                                 "Theme.palette",
                                                                 null);
                                        }

                                        SettingRow {
                                            label: "Background"
                                            targetObject: Theme.palette
                                            targetProperty: "bg"
                                            valueType: "color"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Background eco"
                                            targetObject: Theme.palette
                                            targetProperty: "bge"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Background light"
                                            targetObject: Theme.palette
                                            targetProperty: "bgl"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Foreground"
                                            targetObject: Theme.palette
                                            targetProperty: "fg"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Border"
                                            targetObject: Theme.palette
                                            targetProperty: "border"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Passive"
                                            targetObject: Theme.palette
                                            targetProperty: "passive"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Card"
                                            targetObject: Theme.palette
                                            targetProperty: "card"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Action"
                                            targetObject: Theme.palette
                                            targetProperty: "action"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Accent"
                                            targetObject: Theme.palette
                                            targetProperty: "accent"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Red"
                                            targetObject: Theme.palette
                                            targetProperty: "red"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Yellow"
                                            targetObject: Theme.palette
                                            targetProperty: "yellow"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Purple"
                                            targetObject: Theme.palette
                                            targetProperty: "purple"
                                            valueType: "color"
                                        }

                                        SettingRow {
                                            label: "Green"
                                            targetObject: Theme.palette
                                            targetProperty: "green"
                                            valueType: "color"
                                            last: true
                                        }
                                    }
                                }
                            }
                        }

                        // bar
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: barScroll

                                ColumnLayout {
                                    width: barScroll.scrollView.width
                                    spacing: root.gap

                                    ColumnLayout {
                                        width: parent.width
                                        spacing: root.gap

                                        SettingLabel {
                                            label: "Layout"
                                        }

                                        ColumnLayout {
                                            id: barSection

                                            implicitWidth: parent.width
                                            spacing: root.gap

                                            Component.onCompleted: {
                                                root.validateSection(Config.bar,
                                                                     barSection,
                                                                     "Config.bar",
                                                                     3);
                                            }

                                            SettingRow {
                                                label: "Height"
                                                targetObject: Config.bar
                                                targetProperty: "height"
                                                valueType: "int"
                                                sliderFrom: 8
                                                sliderTo: 100
                                                sliderStepSize: 1
                                                first: true
                                            }

                                            SettingRow {
                                                label: "Padding"
                                                targetObject: Config.bar
                                                targetProperty: "padding"
                                                valueType: "int"
                                                sliderFrom: 0
                                                sliderTo: 32
                                                sliderStepSize: 1
                                                last: true
                                            }
                                        }

                                        ColumnLayout {
                                            id: barTitleSection

                                            implicitWidth: parent.width
                                            spacing: root.gap

                                            Component.onCompleted: {
                                                root.validateSection(
                                                            Config.bar.title,
                                                            barTitleSection,
                                                            "Config.bar.title",
                                                            null);
                                            }

                                            SettingRow {
                                                label: "Width"
                                                targetObject: Config.bar.title
                                                targetProperty: "width"
                                                valueType: "int"
                                                sliderFrom: 120
                                                sliderTo: 2000
                                                sliderStepSize: 1
                                                first: true
                                            }

                                            SettingRow {
                                                label: "Placeholder"
                                                targetObject: Config.bar.title
                                                targetProperty: "empty"
                                                valueType: "string"
                                                last: true
                                                description:
                                                    "Empty window title text."
                                            }
                                        }
                                    }

                                    SettingLabel {
                                        label: "Dashboard"
                                    }

                                    ColumnLayout {
                                        width: parent.width
                                        spacing: root.gap

                                        ColumnLayout {
                                            id: dashboardSection

                                            implicitWidth: parent.width
                                            spacing: root.gap

                                            Component.onCompleted: {
                                                root.validateSection(
                                                            Config.bar.dashboard,
                                                            dashboardSection,
                                                            "Config.bar.dashboard",
                                                            1);
                                            }

                                            SettingRow {
                                                label: "Disk"
                                                targetObject:
                                                    Config.bar.dashboard
                                                targetProperty: "disk"
                                                valueType: "string"
                                                first: true
                                                last: true
                                                description:
                                                    "Mounting point of the probe."
                                            }
                                        }

                                        ColumnLayout {
                                            id: dashboardPlayerSection

                                            implicitWidth: parent.width
                                            spacing: root.gap

                                            Component.onCompleted: {
                                                root.validateSection(
                                                            Config.bar.dashboard.player,
                                                            dashboardPlayerSection,
                                                            "Config.bar.dashboard.player",
                                                            null);
                                            }

                                            SettingRow {
                                                label: "Queue buttons"
                                                targetObject:
                                                    Config.bar.dashboard.player
                                                targetProperty: "queueButtons"
                                                valueType: "bool"
                                                first: true
                                                description:
                                                    "Shuffle and repeat controls."
                                            }

                                            SettingRow {
                                                label: "Track notifications"
                                                targetObject:
                                                    Config.bar.dashboard.player
                                                targetProperty: "notifications"
                                                valueType: "bool"
                                                last: true
                                                description:
                                                    "Send a desktop notification on track changes."
                                            }
                                        }
                                    }

                                    SettingLabel {
                                        label: "Widgets"
                                    }

                                    ColumnLayout {
                                        id: widgetsSection

                                        width: parent.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.bar.widgets,
                                                        widgetsSection,
                                                        "Config.bar.widgets",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Workspaces"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "workspaces"
                                            valueType: "bool"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Layouts"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "layouts"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Title"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "title"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Stats"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "stats"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Audio"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "audio"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Bluetooth"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "bluetooth"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Network"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "network"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Tray"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "tray"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Jails"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "jails"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Weather"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "weather"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Language"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "language"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Clock"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "clock"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Battery"
                                            targetObject: Config.bar.widgets
                                            targetProperty: "battery"
                                            valueType: "bool"
                                            last: true
                                        }
                                    }
                                }
                            }
                        }

                        // notifications
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: notificationsScroll

                                ColumnLayout {
                                    width: notificationsScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Controls"
                                    }

                                    ColumnLayout {
                                        id: notificationsSection

                                        implicitWidth: notificationsScroll.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.notifications,
                                                        notificationsSection,
                                                        "Config.notifications",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Enabled"
                                            targetObject: Config.notifications
                                            targetProperty: "enabled"
                                            valueType: "bool"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Width"
                                            targetObject: Config.notifications
                                            targetProperty: "width"
                                            valueType: "int"
                                            sliderFrom: 10
                                            sliderTo: 1000
                                            sliderStepSize: 1
                                            last: true
                                        }
                                    }
                                }
                            }
                        }

                        // services
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: servicesScroll

                                ColumnLayout {
                                    width: servicesScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Integrations"
                                    }

                                    ColumnLayout {
                                        id: servicesSection

                                        implicitWidth: servicesScroll.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(Config.services,
                                                                 servicesSection,
                                                                 "Config.services",
                                                                 null);
                                        }

                                        SettingRow {
                                            label: "Codeberg"
                                            targetObject: Config.services
                                            targetProperty: "codeberg"
                                            valueType: "integration"
                                            status: States.codebergClient
                                                    ? States.codebergClient.authenticated :
                                                      false
                                            description:
                                                "Subscribe to Codeberg notifications."
                                            first: true

                                            onLogoutRequested: if (
                                                                       States.codebergClient)
                                                                   States.codebergClient.logout(
                                                                               )
                                        }

                                        SettingRow {
                                            label: "GitHub"
                                            targetObject: Config.services
                                            targetProperty: "github"
                                            valueType: "integration"
                                            status: States.githubClient
                                                    ? States.githubClient.authenticated :
                                                      false
                                            description:
                                                "Subscribe to GitHub notifications."
                                            last: true

                                            onLogoutRequested: if (
                                                                       States.githubClient)
                                                                   States.githubClient.logout(
                                                                               )
                                        }
                                    }
                                }
                            }
                        }

                        // desktop
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: desktopScroll

                                ColumnLayout {
                                    width: desktopScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Tools"
                                    }

                                    ColumnLayout {
                                        id: desktopSection

                                        implicitWidth: desktopScroll.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(Config.desktop,
                                                                 desktopSection,
                                                                 "Config.desktop",
                                                                 null);
                                        }

                                        SettingRow {
                                            label: "Launcher"
                                            targetObject: Config.desktop
                                            targetProperty: "launcher"
                                            valueType: "bool"
                                            first: true
                                            description: "Application launcher."
                                        }

                                        SettingRow {
                                            label: "OSD"
                                            targetObject: Config.desktop
                                            targetProperty: "osd"
                                            valueType: "bool"
                                            last: true
                                            description: "On-screen display."
                                        }
                                    }
                                }
                            }
                        }

                        // dock
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: dockScroll

                                ColumnLayout {
                                    width: dockScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Geometry"
                                    }

                                    ColumnLayout {
                                        id: dockSection

                                        implicitWidth: dockScroll.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(Config.dock,
                                                                 dockSection,
                                                                 "Config.dock",
                                                                 null);
                                        }

                                        SettingRow {
                                            label: "Enabled"
                                            targetObject: Config.dock
                                            targetProperty: "enabled"
                                            valueType: "bool"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Icon size"
                                            targetObject: Config.dock
                                            targetProperty: "iconSize"
                                            valueType: "int"
                                            last: true
                                            description:
                                                "Application icon size."
                                        }
                                    }
                                }
                            }
                        }

                        // workspaces
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: workspaceScroll

                                ColumnLayout {
                                    width: workspaceScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Labels"
                                    }

                                    ColumnLayout {
                                        id: workspaceSection

                                        implicitWidth: workspaceScroll.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.workspaces,
                                                        workspaceSection,
                                                        "Config.workspaces",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Workspace 1"
                                            targetObject: Config.workspaces
                                            targetProperty: "one"
                                            valueType: "string"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Workspace 2"
                                            targetObject: Config.workspaces
                                            targetProperty: "two"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 3"
                                            targetObject: Config.workspaces
                                            targetProperty: "three"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 4"
                                            targetObject: Config.workspaces
                                            targetProperty: "four"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 5"
                                            targetObject: Config.workspaces
                                            targetProperty: "five"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 6"
                                            targetObject: Config.workspaces
                                            targetProperty: "six"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 7"
                                            targetObject: Config.workspaces
                                            targetProperty: "seven"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 8"
                                            targetObject: Config.workspaces
                                            targetProperty: "eight"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 9"
                                            targetObject: Config.workspaces
                                            targetProperty: "nine"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Workspace 0"
                                            targetObject: Config.workspaces
                                            targetProperty: "zero"
                                            valueType: "string"
                                            last: true
                                        }
                                    }
                                }
                            }
                        }

                        // lockscreen
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: lockscreenScroll

                                ColumnLayout {
                                    width: lockscreenScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Widgets"
                                    }

                                    ColumnLayout {
                                        id: lockscreenWidgetSection

                                        width: lockscreenScroll.scrollView.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.lockscreen.widgets,
                                                        lockscreenWidgetSection,
                                                        "Config.lockscreen.widgets",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Buttons"
                                            targetObject:
                                                Config.lockscreen.widgets
                                            targetProperty: "buttons"
                                            valueType: "bool"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Clock"
                                            targetObject:
                                                Config.lockscreen.widgets
                                            targetProperty: "clock"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Battery"
                                            targetObject:
                                                Config.lockscreen.widgets
                                            targetProperty: "battery"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Show username"
                                            targetObject:
                                                Config.lockscreen.widgets
                                            targetProperty: "username"
                                            valueType: "bool"
                                        }

                                        SettingRow {
                                            label: "Show icon"
                                            targetObject:
                                                Config.lockscreen.widgets
                                            targetProperty: "icon"
                                            valueType: "bool"
                                            last: true
                                        }
                                    }

                                    SettingLabel {
                                        label: "Options"
                                    }

                                    ColumnLayout {
                                        id: lockscreenOptionSection

                                        width: lockscreenScroll.scrollView.width
                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.lockscreen.options,
                                                        lockscreenOptionSection,
                                                        "Config.lockscreen.options",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Wallpaper"
                                            targetObject:
                                                Config.lockscreen.options
                                            targetProperty: "wallpaper"
                                            valueType: "path"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Shadows"
                                            targetObject:
                                                Config.lockscreen.options
                                            targetProperty: "shadows"
                                            valueType: "bool"
                                            last: true
                                        }
                                    }
                                }
                            }
                        }

                        // session
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: sessionScroll

                                ColumnLayout {
                                    width: sessionScroll.scrollView.width
                                    spacing: root.gap

                                    SettingLabel {
                                        label: "Colors"
                                    }

                                    ColumnLayout {
                                        spacing: root.gap

                                        SettingRow {
                                            label: "Background color"
                                            targetObject: Config.session
                                            targetProperty: "background"
                                            valueType: "color"
                                            first: true
                                            last: true
                                        }
                                    }

                                    SettingLabel {
                                        label: "Timeouts"
                                    }

                                    ColumnLayout {
                                        id: sessionTimeoutsSection

                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.session.timeouts,
                                                        sessionTimeoutsSection,
                                                        "Config.session.timeouts",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Screen"
                                            targetObject:
                                                Config.session.timeouts
                                            targetProperty: "screen"
                                            valueType: "int"
                                            sliderFrom: 2
                                            sliderTo: 7200
                                            sliderStepSize: 1
                                            first: true
                                            description: {
                                                var s = Config.session.timeouts.screen;
                                                if (s < 60)
                                                    return qsTr(
                                                                "Lock the system after %1.").arg(
                                                                root.unit(s,
                                                                          "second"));

                                                var m = Math.round(s / 60);
                                                var h = Math.floor(m / 60);
                                                m = m % 60;

                                                var parts = [];
                                                if (h)
                                                    parts.push(root.unit(h,
                                                                         "hour"));
                                                if (m)
                                                    parts.push(root.unit(m,
                                                                         "minute"));

                                                return qsTr(
                                                            "Lock the system after %1.").arg(
                                                            parts.join(
                                                                " and "));
                                            }
                                        }

                                        SettingRow {
                                            label: "Display"
                                            targetObject:
                                                Config.session.timeouts
                                            targetProperty: "display"
                                            sliderFrom: 5
                                            sliderTo: 7200
                                            sliderStepSize: 1
                                            valueType: "int"
                                            description: {
                                                var s = Config.session.timeouts.display;
                                                if (s < 60)
                                                    return qsTr(
                                                                "Turn off the display after %1.").arg(
                                                                root.unit(s,
                                                                          "second"));

                                                var m = Math.round(s / 60);
                                                var h = Math.floor(m / 60);
                                                m = m % 60;

                                                var parts = [];
                                                if (h)
                                                    parts.push(root.unit(h,
                                                                         "hour"));
                                                if (m)
                                                    parts.push(root.unit(m,
                                                                         "minute"));

                                                return qsTr(
                                                            "Turn off the display after %1.").arg(
                                                            parts.join(
                                                                " and "));
                                            }
                                        }

                                        SettingRow {
                                            label: "Sleep"
                                            targetObject:
                                                Config.session.timeouts
                                            targetProperty: "sleep"
                                            valueType: "int"
                                            sliderFrom: 10
                                            sliderTo: 7200
                                            sliderStepSize: 1
                                            last: true
                                            description: {
                                                var s = Config.session.timeouts.sleep;
                                                if (s < 60)
                                                    return qsTr(
                                                                "Put the machine to sleep after %1.").arg(
                                                                root.unit(s,
                                                                          "second"));

                                                var m = Math.round(s / 60);
                                                var h = Math.floor(m / 60);
                                                m = m % 60;

                                                var parts = [];
                                                if (h)
                                                    parts.push(root.unit(h,
                                                                         "hour"));
                                                if (m)
                                                    parts.push(root.unit(m,
                                                                         "minute"));

                                                return qsTr(
                                                            "Put the machine to sleep after %1.").arg(
                                                            parts.join(
                                                                " and "));
                                            }
                                        }
                                    }

                                    SettingLabel {
                                        label: "Commands"
                                    }

                                    ColumnLayout {
                                        id: sessionCommandsSection

                                        spacing: root.gap

                                        Component.onCompleted: {
                                            root.validateSection(
                                                        Config.session.commands,
                                                        sessionCommandsSection,
                                                        "Config.session.commands",
                                                        null);
                                        }

                                        SettingRow {
                                            label: "Lock"
                                            targetObject:
                                                Config.session.commands
                                            targetProperty: "lock"
                                            valueType: "string"
                                            first: true
                                        }

                                        SettingRow {
                                            label: "Logout"
                                            targetObject:
                                                Config.session.commands
                                            targetProperty: "logout"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Suspend"
                                            targetObject:
                                                Config.session.commands
                                            targetProperty: "suspend"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Hibernate"
                                            targetObject:
                                                Config.session.commands
                                            targetProperty: "hibernate"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Shutdown"
                                            targetObject:
                                                Config.session.commands
                                            targetProperty: "shutdown"
                                            valueType: "string"
                                        }

                                        SettingRow {
                                            label: "Reboot"
                                            targetObject:
                                                Config.session.commands
                                            targetProperty: "reboot"
                                            valueType: "string"
                                            last: true
                                        }
                                    }
                                }
                            }
                        }

                        // about page
                        Loader {
                            active: SwipeView.isCurrentItem
                                    || SwipeView.isNextItem
                                    || SwipeView.isPreviousItem

                            sourceComponent: FadingScrollView {
                                id: aboutScroll

                                About {
                                    width: aboutScroll.scrollView.width
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component SettingLabel: Text {
        required property string label

        text: label
        font.family: Config.appearance.fontFamily
        Layout.topMargin: 6
        Layout.bottomMargin: 6
        font.pixelSize: Config.appearance.fontSize + 4
        font.bold: true
        color: Theme.fg
    }
    component ThemeRow: Rect {
        property bool first: true
        property bool last: !Theme.isAuto

        Layout.fillWidth: true
        implicitHeight: 42
        radius: Config.appearance.cornerRadius
        color: Theme.card
        topLeftRadius: first ? Config.appearance.cornerRadius : 2
        topRightRadius: first ? Config.appearance.cornerRadius : 2
        bottomLeftRadius: last ? Config.appearance.cornerRadius : 2
        bottomRightRadius: last ? Config.appearance.cornerRadius : 2

        Item {
            id: contentRow

            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12

            ColumnLayout {
                anchors.left: parent.left
                anchors.right: buttonRow.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    Layout.fillWidth: true
                    text: "Mode"
                    color: Theme.fg
                    font.family: Config.appearance.fontFamily
                    font.pixelSize: Config.appearance.fontSize + 1
                }
            }

            Row {
                id: buttonRow

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Repeater {
                    model: ["auto", "dark", "light"]

                    delegate: Button {
                        id: modeButton

                        required property string modelData
                        readonly property bool current: Theme.preference
                                                        === modelData

                        width: 70
                        height: 30

                        background: Rectangle {
                            radius: Config.appearance.cornerRadius
                            border.width: 1
                            border.color: Theme.accent
                            color: modeButton.current ? Theme.accent : (
                                                            modeButton.hovered
                                                            ? Qt.rgba(Theme.fg.r,
                                                                      Theme.fg.g,
                                                                      Theme.fg.b,
                                                                      0.08) : "transparent")

                            Behavior on color {
                                ColAnim {}
                            }
                        }
                        contentItem: Text {
                            text: modeButton.modelData.charAt(0).toUpperCase()
                                  + modeButton.modelData.slice(1)
                            color: modeButton.current ? Theme.bge : Theme.fg
                            font.family: Config.appearance.fontFamily
                            font.pixelSize: Config.appearance.fontSize
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: Config.appearance.theme = modelData
                    }
                }
            }
        }
    }
}
