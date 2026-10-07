import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

// Panel front-end for ~/.local/bin/bedtime: shows whether bedtime mode
// (greyscale + mute) is on, toggles it, and edits the daily schedule.
PlasmoidItem {
    id: root

    readonly property string command: "\"$HOME/.local/bin/bedtime\""
    readonly property url iconSource: Qt.resolvedUrl("../icons/bedtime.svg")

    property bool active: false
    property bool schedule: true
    property string start: "22:00"
    property string end: "06:00"
    property bool loaded: false

    Plasmoid.icon: "weather-clear-night"
    Plasmoid.status: active ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    toolTipMainText: i18n("Bedtime")
    toolTipSubText: (active ? i18n("On: greyscale and muted") : i18n("Off"))
        + "\n" + (schedule ? i18n("Scheduled %1 – %2", start, end) : i18n("Schedule off"))

    function run(args) {
        executable.connectSource(command + " " + args);
    }

    function refresh() {
        run("status --json");
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            if (source.endsWith("status --json")) {
                try {
                    const s = JSON.parse(data.stdout);
                    root.active = s.active;
                    root.schedule = s.schedule;
                    root.start = s.start;
                    root.end = s.end;
                    root.loaded = true;
                } catch (e) {
                    console.warn("bedtime: could not parse status:", data.stdout, data.stderr);
                }
            } else {
                root.refresh();
            }
        }
    }

    // Picks up changes made by the timer or from the terminal
    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    onExpandedChanged: if (expanded) refresh()

    compactRepresentation: MouseArea {
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        hoverEnabled: true
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton)
                root.run(root.active ? "off" : "on");
            else
                root.expanded = !root.expanded;
        }

        Kirigami.Icon {
            anchors.fill: parent
            source: root.iconSource
            isMask: true
            color: Kirigami.Theme.textColor
            active: parent.containsMouse
            opacity: root.active ? 1 : 0.45
        }
    }

    fullRepresentation: PlasmaExtras.Representation {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.minimumHeight: header.implicitHeight + content.implicitHeight + Kirigami.Units.largeSpacing * 2
        Layout.preferredHeight: Layout.minimumHeight

        header: PlasmaExtras.PlasmoidHeading {
            Kirigami.Heading {
                text: i18n("Bedtime")
                level: 3
            }
        }

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                Kirigami.Icon {
                    source: root.iconSource
                    isMask: true
                    color: Kirigami.Theme.textColor
                    opacity: root.active ? 1 : 0.45
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                }
                ColumnLayout {
                    spacing: 0
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        text: root.active ? i18n("Bedtime mode is on") : i18n("Bedtime mode is off")
                        font.bold: true
                    }
                    PlasmaComponents.Label {
                        text: root.active ? i18n("Screen greyscale, volume at 0%") : i18n("Normal colours and volume")
                        opacity: 0.7
                    }
                }
                PlasmaComponents.Switch {
                    checked: root.active
                    enabled: root.loaded
                    onToggled: root.run(checked ? "on" : "off")
                }
            }

            Kirigami.Separator { Layout.fillWidth: true }

            PlasmaComponents.CheckBox {
                text: i18n("Turn on automatically every day")
                checked: root.schedule
                enabled: root.loaded
                onToggled: root.run("schedule " + (checked ? "on" : "off"))
            }

            RowLayout {
                enabled: root.schedule && root.loaded
                PlasmaComponents.Label { text: i18n("From") }
                TimeField {
                    id: startField
                    value: root.start
                    onValueEdited: newValue => root.run("times " + newValue + " " + root.end)
                }
                PlasmaComponents.Label { text: i18n("until") }
                TimeField {
                    id: endField
                    value: root.end
                    onValueEdited: newValue => root.run("times " + root.start + " " + newValue)
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.6
                font: Kirigami.Theme.smallFont
                text: i18n("Switching it on or off here lasts until the next scheduled start or end. Middle-click the panel icon to toggle quickly.")
            }
        }
    }

    // HH:MM entry that only reports valid times
    component TimeField: PlasmaComponents.TextField {
        property string value
        signal valueEdited(string newValue)

        text: value
        horizontalAlignment: TextInput.AlignHCenter
        inputMask: "99:99"
        validator: RegularExpressionValidator { regularExpression: /^([01]\d|2[0-3]):[0-5]\d$/ }
        Layout.preferredWidth: Kirigami.Units.gridUnit * 4
        onEditingFinished: if (acceptableInput && text !== value) valueEdited(text)
    }
}
