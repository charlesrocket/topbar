import QtQuick

import qs
import qs.core

Rect {
    property bool first
    property bool last

    color: Theme.card
    topLeftRadius: first ? Config.appearance.cornerRadius : 2
    topRightRadius: first ? Config.appearance.cornerRadius : 2
    bottomLeftRadius: last ? Config.appearance.cornerRadius : 2
    bottomRightRadius: last ? Config.appearance.cornerRadius : 2
}
