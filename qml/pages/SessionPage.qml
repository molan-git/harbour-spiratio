import QtQuick 2.0
import Sailfish.Silica 1.0
import QtMultimedia 5.0
import Nemo.KeepAlive 1.2
import "../js/translations.js" as Tr
import "../components"

Page {
    id: page

    property var pattern: null
    property int durationMinutes: 10

    property var phases: pattern ? pattern.phases : []
    property var phaseStart: []
    property real cycleTime: 1
    property int phaseIndex: 0
    property real phaseElapsed: 0
    property real sessionElapsed: 0
    property real timeInCycle: 0
    property real lastTick: 0
    // volume is read once here; it cannot change while a session runs
    readonly property real cueVolume: Settings.value("volume", "50") / 100
    // keep-display-on is read once here; it cannot change while a session runs
    readonly property bool keepScreenOn: Settings.value("keepDisplayOn", "false") === "true"
    property bool running: false
    property bool finished: false
    readonly property bool isSession: true

    readonly property string sessionTitle: {
        if (!pattern)
            return qsTr("Spiratio")
        var n = Tr.trName(pattern.id)
        return n.length > 0 ? n : pattern.name
    }

    readonly property string sessionSubtitle: {
        if (!pattern)
            return ""
        var known = Tr.trName(pattern.id).length > 0
        var b
        if (known)
            b = Tr.trBenefit(pattern.id)
        else if (pattern.description && pattern.description.length > 0)
            b = pattern.description
        else
            b = pattern.benefit ? pattern.benefit : qsTr("Custom")
        return "(" + pattern.tag + ") – " + b
    }

    onStatusChanged: {
        if (status === PageStatus.Active && !finished && sessionElapsed === 0) {
            lastTick = 0
            running = true
            cueCurrent()
        } else if (status === PageStatus.Inactive) {
            // another page was pushed on top of us: stop ticking and cueing
            running = false
        }
    }

    Component.onCompleted: {
        var t = 0
        phaseStart = []
        if (phases.length === 0)
            return
        for (var i = 0; i < phases.length; i++) {
            phaseStart.push(t)
            t += phases[i].s
        }
        cycleTime = t
    }

    // prevent system suspend while a session runs, so cues and timer
    // keep working with a blanked display
    KeepAlive {
        enabled: page.running && !page.finished
    }

    // optionally keep the display on (user setting)
    DisplayBlanking {
        preventBlanking: page.keepScreenOn && page.running && !page.finished
    }

    Timer {
        id: tick
        interval: 50
        repeat: true
        running: page.running && !page.finished
        onTriggered: {
            var now = Date.now()
            var dt = page.lastTick === 0 ? 0 : (now - page.lastTick) / 1000
            page.lastTick = now
            if (dt > 1) dt = 1   // cap: no cue bursts after long throttling
            page.advance(dt)
        }
    }

    function advance(dt) {
        sessionElapsed += dt

        if (durationMinutes > 0 && sessionElapsed >= durationMinutes * 60) {
            sessionElapsed = durationMinutes * 60
            finishSession()
            return
        }

        phaseElapsed += dt
        var dur = phases[phaseIndex].s
        while (phaseElapsed >= dur) {
            phaseElapsed -= dur
            phaseIndex = (phaseIndex + 1) % phases.length
            cue(phases[phaseIndex])
            dur = phases[phaseIndex].s
        }
        timeInCycle = phaseStart[phaseIndex] + phaseElapsed
    }

    function finishSession() {
        running = false
        finished = true
        playCue("done")   // "done" is intentionally silent in playCue for now
    }

    // replay the exact same pattern with the same session length
    function restartSession() {
        sessionElapsed = 0
        phaseElapsed = 0
        phaseIndex = 0
        timeInCycle = 0
        lastTick = 0
        finished = false
        running = true
        cueCurrent()
    }

    function cueCurrent() {
        if (phases.length > 0)
            cue(phases[phaseIndex])
    }

    function cue(phase) {
        playCue(phase.t)
    }

    function soundOn() {
        return Settings.value("soundEnabled", "true") === "true"
    }

    function playCue(type) {
        if (!soundOn())
            return
        var name
        if (type === "in")
            name = Settings.value("soundIn", "gong1")
        else if (type === "out")
            name = Settings.value("soundOut", "gong2")
        else if (type === "hold")
            name = Settings.value("soundHold", "gong3")
        else
            return   // "done": silent for now, or add a dedicated sound later

        var e = effectFor(name)
        if (e && e.status === SoundEffect.Ready)
            e.play()
    }

    function effectFor(name) {
        if (name === "gong1") return gong1
        if (name === "gong2") return gong2
        if (name === "gong3") return gong3
        if (name === "voiceIn") return voiceIn
        if (name === "voiceOut") return voiceOut
        if (name === "voiceHold") return voiceHold
        return null   // unknown name → silence instead of a "wrong" sound
    }

    function phaseLabel(type) {
        if (type === "in")  return qsTr("Breathe in")
        if (type === "out") return qsTr("Breathe out")
        return qsTr("Hold")
    }

    function fmtTime(totalSeconds) {
        var s = Math.max(0, Math.round(totalSeconds))
        var m = Math.floor(s / 60)
        var r = s % 60
        return (m < 10 ? "0" + m : m) + ":" + (r < 10 ? "0" + r : r)
    }

    property string bigLabel: finished ? qsTr("Session finished")
                                       : (running ? phaseLabel(phases.length ? phases[phaseIndex].t : "hold")
                                                  : qsTr("Paused"))
    property string bigCount: finished ? "" : ("" + Math.ceil(phases.length ? phases[phaseIndex].s - phaseElapsed : 0))
    property string timeLine: durationMinutes > 0
                              ? (finished ? "" : qsTr("%1 left").arg(fmtTime(durationMinutes * 60 - sessionElapsed)))
                              : fmtTime(sessionElapsed)

    // time shown on the cover while this session is active
    readonly property string coverTimeText: finished ? "0:00"
                                             : (durationMinutes > 0
                                                ? fmtTime(durationMinutes * 60 - sessionElapsed)
                                                : fmtTime(sessionElapsed))

    SoundEffect {
        id: gong1
        source: "/usr/share/harbour-spiratio/sounds/gong1.wav"
        volume: page.cueVolume
    }
    SoundEffect {
        id: gong2
        source: "/usr/share/harbour-spiratio/sounds/gong2.wav"
        volume: page.cueVolume
    }
    SoundEffect {
        id: gong3
        source: "/usr/share/harbour-spiratio/sounds/gong3.wav"
        volume: page.cueVolume
    }
    SoundEffect {
        id: voiceIn
        source: "/usr/share/harbour-spiratio/sounds/voiceIn.wav"
        volume: page.cueVolume
    }
    SoundEffect {
        id: voiceOut
        source: "/usr/share/harbour-spiratio/sounds/voiceOut.wav"
        volume: page.cueVolume
    }
    SoundEffect {
        id: voiceHold
        source: "/usr/share/harbour-spiratio/sounds/voiceHold.wav"
        volume: page.cueVolume
    }

    Item {
        anchors.fill: parent

        PageHeader {
            id: header
            width: parent.width
            title: page.sessionTitle
            description: page.sessionSubtitle
        }

        // Bottom: labels + buttons
        Column {
            id: bottomCol
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.paddingLarge
            anchors.left: parent.left
            anchors.right: parent.right
            width: parent.width
            spacing: Theme.paddingMedium

            // Breath step indicator
            Label {
                width: parent.width
                height: Theme.fontSizeHuge * 1.4
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: page.bigLabel
                font.pixelSize: Theme.fontSizeHuge
                color: Theme.highlightColor
            }

            // Breath step timer
            Label {
                width: parent.width
                height: Theme.fontSizeHuge * 1.4
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: page.bigCount
                font.pixelSize: Theme.fontSizeHuge
                color: Theme.highlightColor
                visible: text.length > 0
            }

            // Remaining Time
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.timeLine
                font.pixelSize: Theme.fontSizeMedium
                color: Theme.secondaryHighlightColor
            }

            Item {
                width: parent.width
                height: Theme.paddingLarge
            }

            // Play, pause, reload session button
            IconButton {
                anchors.horizontalCenter: parent.horizontalCenter
                icon.source: page.finished
                             ? "../images/icon-l-reload.svg"
                             : (page.running
                                ? "image://theme/icon-l-pause"
                                : "image://theme/icon-l-play")
                icon.width: Theme.iconSizeLarge
                icon.height: Theme.iconSizeLarge
                icon.fillMode: Image.PreserveAspectFit

                onClicked: {
                    if (page.finished) {
                        page.restartSession()
                    } else if (page.running) {
                        page.running = false
                    } else {
                        page.lastTick = 0
                        page.running = true
                        if (page.phaseElapsed === 0)
                            page.cueCurrent()   // only cue if at the start of a phase
                    }
                }
            }

            Item { width: parent.width; height: Theme.paddingMedium }
        }

        // BreathGraph fills remaining screen space
        Item {
            id: graphArea
            anchors.top: header.bottom
            anchors.bottom: bottomCol.top
            anchors.left: parent.left
            anchors.right: parent.right

            BreathGraph {
                id: graph
                anchors.fill: parent
                phases: page.phases
                cycleTime: page.cycleTime
                timeInCycle: page.timeInCycle
            }
        }
    }
}
