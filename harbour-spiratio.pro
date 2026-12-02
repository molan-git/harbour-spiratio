# NOTICE:
#
# Application name defined in TARGET has a corresponding QML filename.
# If name defined in TARGET is changed, the following needs to be done
# to match new name:
#   - corresponding QML filename must be changed
#   - desktop icon filename must be changed
#   - desktop filename must be changed
#   - icon definition filename in desktop file must be changed
#   - translation filenames have to be changed

# The name of your application
TARGET = harbour-spiratio

CONFIG += sailfishapp
QT += multimedia

SOURCES += \
    src/main.cpp

DISTFILES += \
    qml/components/PlaySessionBar.qml \
    qml/cover/CoverPage.qml \
    qml/harbour-spiratio.qml \
    qml/js/translations.js \
    qml/pages/AboutPage.qml \
    qml/pages/CreditPage.qml \
    qml/pages/MainPage.qml \
    qml/pages/PatternEditorPage.qml \
    qml/pages/SessionPage.qml \
    qml/components/BreathGraph.qml \
    qml/images/icon-l-reload.avg \
    qml/js/patterns.js \
    qml/pages/SettingsPage.qml \
    rpm/harbour-spiratio.changes.in \
    rpm/harbour-spiratio.changes.run.in \
    rpm/harbour-spiratio.spec \
    sounds/gong1.wav \
    sounds/gong2.wav \
    sounds/gong3.wav \
    sounds/voiceIn.wav \
    sounds/voiceOut.wav \
    sounds/voiceHold.wav \
    translations/*.ts \
    harbour-spiratio.desktop

SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172

# to disable building translations every time, comment out the
# following CONFIG line
CONFIG += sailfishapp_i18n

# German translation is enabled as an example. If you aren't
# planning to localize your app, remember to comment out the
# following TRANSLATIONS line. And also do not forget to
# modify the localized app name in the .desktop file.
TRANSLATIONS += translations/harbour-spiratio-de.ts

HEADERS += \
    src/settings.h

# Ship the sounds folder as /usr/share/harbour-spiratio/sounds
sounds.files = sounds
sounds.path = /usr/share/$$TARGET
INSTALLS += sounds
