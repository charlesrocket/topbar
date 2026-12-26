import QtQuick

import TopBar.Nullspace

Item {
    id: root

    function pushGaps() {
        const p = Config.bar.padding;
        NullspaceIpc.setGapOuterH(p);
        NullspaceIpc.setGapOuterV(p);
        NullspaceIpc.setGapInnerH(p);
        NullspaceIpc.setGapInnerV(p);
    }

    function pushAnimDuration() {
        const v = String(Config.appearance.animDuration);
        NullspaceIpc.setConfig("animations_duration_move", v);
        NullspaceIpc.setConfig("animations_duration_open", v);
        NullspaceIpc.setConfig("animations_duration_close", v);
        NullspaceIpc.setConfig("animations_duration_space", v);
    }

    function pushColors() {
        if (!NullspaceIpc.available)
            return;

        NullspaceIpc.setConfig("border_color_active", toCompositorColor(
                                   Theme.accent));
        NullspaceIpc.setConfig("border_color_inactive", toCompositorColor(
                                   Theme.border));
        NullspaceIpc.setConfig("deco_color_active", toCompositorColor(
                                   Theme.bg));
        NullspaceIpc.setConfig("deco_color_inactive", toCompositorColor(
                                   Theme.bg));

        NullspaceIpc.setConfig("deco_color_font_active", toCompositorColor(
                                   Theme.fg));
        NullspaceIpc.setConfig("deco_color_font_inactive", toCompositorColor(
                                   Theme.fg));

        NullspaceIpc.setConfig("deco_color_button_active", toCompositorColor(
                                   Theme.accent));
        NullspaceIpc.setConfig("deco_color_button_inactive", toCompositorColor(
                                   Theme.fg));
    }

    function hexByte(v) {
        v = Math.max(0, Math.min(255, Math.round(v)));
        let s = v.toString(16);
        return s.length === 1 ? "0" + s : s;
    }

    function toCompositorColor(c) {
        return "#" + hexByte(c.r * 255) + hexByte(c.g * 255) + hexByte(c.b
                                                                       * 255) + hexByte(
                    c.a * 255);
    }

    function pushRoundedCorners() {
        NullspaceIpc.setConfig("rounded_corners_radius", String(
                                   Config.appearance.cornerRadius));
    }

    function pushBorderWidth() {
        NullspaceIpc.setConfig("window_border_width", String(
                                   Config.appearance.borderWidth));
    }

    function pushBlur() {
        const v = Config.appearance.blur ? "true" : "false";
        //NullspaceIpc.setConfig("window_blur", v);
        NullspaceIpc.setConfig("wallpaper_blur_enabled", v);
    }

    function pushShadows() {
        //NullspaceIpc.setConfig("window_shadow_enabled", Config.appearance.shadows ? "true" : "false");
    }

    function pushWallpaper() {
        let p = Utils.expandPath(Config.appearance.wallpaper);
        if (p.startsWith("file://"))
            p = p.substring("file://".length);
        if (p.startsWith("/"))
            NullspaceIpc.setConfig("wallpaper_path", p);
        else
            console.warn("Invalid wallpaper path:", p);
    }

    function pushAll() {
        if (!NullspaceIpc.available)
            return;
        root.pushGaps();
        root.pushColors();
        root.pushAnimDuration();
        root.pushRoundedCorners();
        root.pushBorderWidth();
        root.pushBlur();
        root.pushShadows();
        root.pushWallpaper();
    }

    Component.onCompleted: {
        if (NullspaceIpc.available)
            root.pushAll();
    }

    Connections {
        function onAvailableChanged() {
            if (NullspaceIpc.available)
                root.pushAll();
        }

        target: NullspaceIpc
    }

    Connections {
        function onPaddingChanged() {
            if (NullspaceIpc.available)
                root.pushGaps();
        }

        target: Config.bar
    }

    Connections {
        function onAnimDurationChanged() {
            if (NullspaceIpc.available)
                root.pushAnimDuration();
        }

        function onCornerRadiusChanged() {
            if (NullspaceIpc.available)
                root.pushRoundedCorners();
        }

        function onBorderWidthChanged() {
            if (NullspaceIpc.available)
                root.pushBorderWidth();
        }

        function onBlurChanged() {
            if (NullspaceIpc.available)
                root.pushBlur();
        }

        function onShadowsChanged() {
            if (NullspaceIpc.available)
                root.pushShadows();
        }

        function onWallpaperChanged() {
            if (NullspaceIpc.available)
                root.pushWallpaper();
        }

        target: Config.appearance
    }

    Connections {
        function onBgChanged() {
            Qt.callLater(root.pushColors);
        }

        function onFgChanged() {
            Qt.callLater(root.pushColors);
        }

        function onAccentChanged() {
            Qt.callLater(root.pushColors);
        }

        function onBorderChanged() {
            Qt.callLater(root.pushColors);
        }

        target: Theme
    }
}
