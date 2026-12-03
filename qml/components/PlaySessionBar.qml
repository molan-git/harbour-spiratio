import QtQuick 2.0
import Sailfish.Silica 1.0

/*
 * PlaySessionBar component docked to the bottom of MainPage.
 * Includes session duration selector and play button
 */

Item {
    id: playSessionBar

    property Item mainPage: null

    width: parent ? parent.width : 0
    height: Theme.itemSizeExtraLarge
    x: 0
    y: parent ? parent.height - height : 0

    PanelBackground {
        anchors.fill: parent
    }

    ComboBox {
        id: durationCombo
        width: parent.width / 2 - Theme.paddingSmall
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        label: qsTr("Session length")
        currentIndex: -1
        menu: ContextMenu {
            Repeater {
                model: playSessionBar.mainPage
                       ? playSessionBar.mainPage.durationLabels.length : 0
                MenuItem {
                    text: playSessionBar.mainPage.durationLabels[index]
                    onClicked: playSessionBar.mainPage.setDuration(
                                   playSessionBar.mainPage.durations[index])
                }
            }
        }
        Component.onCompleted: {
            var saved = parseInt(Settings.value("duration", "3"))
            var idx = playSessionBar.mainPage.durations.indexOf(saved)
            currentIndex = (idx >= 0) ? idx : playSessionBar.mainPage.durations.indexOf(3)
            playSessionBar.mainPage.durationMinutes = playSessionBar.mainPage.durations[currentIndex]
        }
    }

    IconButton {
        width: Theme.itemSizeLarge
        height: Theme.itemSizeLarge
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: parent.width / 4
        icon.source: "image://theme/icon-l-play"
        enabled: playSessionBar.mainPage
                 && playSessionBar.mainPage.findPattern(playSessionBar.mainPage.selectedId) !== null
        onClicked: playSessionBar.mainPage.startSession()
    }
}
