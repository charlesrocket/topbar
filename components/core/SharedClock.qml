pragma Singleton

import Quickshell

Singleton {
    property alias hours: clock.hours
    property alias minutes: clock.minutes
    property alias date: clock.date

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
