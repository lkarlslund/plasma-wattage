import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property real watts: 0
    property string powerState: "Unknown"
    property int batteryCount: 0
    property int capacity: -1
    property bool readingAvailable: false
    property string readerPath: decodeURIComponent(
        Qt.resolvedUrl("../code/read-power").toString().replace("file://", "")
    )
    readonly property string selectedBattery: {
        const configured = String(Plasmoid.configuration.batterySource || "combined")
        return /^[A-Za-z0-9_.:-]+$/.test(configured) ? configured : "combined"
    }
    readonly property string readerCommand: readerPath + " " + selectedBattery

    readonly property string direction: {
        if (!Plasmoid.configuration.showDirection) {
            return ""
        }
        if (powerState === "Charging") {
            return "+"
        }
        if (powerState === "Discharging") {
            return "−"
        }
        return ""
    }

    readonly property string wattText: readingAvailable
        ? direction + watts.toLocaleString(Qt.locale(), "f", Plasmoid.configuration.decimalPlaces) + " W"
        : "— W"

    readonly property string statusIcon: {
        if (powerState === "Charging") {
            return "battery-100-charging"
        }
        if (powerState === "Discharging") {
            return "battery-100"
        }
        if (powerState === "Full") {
            return "battery-100"
        }
        return "battery-missing"
    }

    readonly property color statusColor: {
        if (powerState === "Discharging") {
            return "#da4453"
        }
        if (powerState === "Charging") {
            return "#27ae60"
        }
        if (powerState === "Full" || powerState === "Not charging") {
            return "#3daee9"
        }
        return "#7f8c8d"
    }

    readonly property string statusSymbol: {
        if (powerState === "Discharging") {
            return "−"
        }
        if (powerState === "Charging") {
            return "+"
        }
        if (powerState === "Full" || powerState === "Not charging") {
            return "✓"
        }
        return "?"
    }

    function consumeReading(output) {
        const line = output.trim().split("\n").pop()
        const fields = line.split("|")
        if (fields.length !== 4) {
            readingAvailable = false
            return
        }

        const microwatts = Number(fields[1])
        powerState = fields[0]
        batteryCount = Number(fields[2])
        capacity = Number(fields[3])
        readingAvailable = batteryCount > 0 && Number.isFinite(microwatts)
        watts = readingAvailable ? microwatts / 1000000 : 0
    }

    Plasmoid.title: i18n("Laptop Wattage")
    Plasmoid.icon: statusIcon
    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground
    toolTipMainText: i18n("Laptop Wattage")
    toolTipSubText: readingAvailable
        ? i18nc("Power value and battery state", "%1 · %2", wattText, powerState)
        : i18n("No battery power reading available")

    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar
        ? fullRepresentation
        : compactRepresentation

    Plasma5Support.DataSource {
        id: powerReader
        engine: "executable"
        connectedSources: [root.readerCommand]
        interval: Math.max(500, Plasmoid.configuration.updateInterval)

        onNewData: function(sourceName, data) {
            if (data["exit code"] === 0 && data.stdout !== undefined) {
                root.consumeReading(data.stdout)
            } else {
                root.readingAvailable = false
            }
        }
    }

    compactRepresentation: MouseArea {
        id: compact

        // Panel widgets use Plasma's complementary color set. Third-party
        // PlasmoidItems do not reliably inherit that scope on every shell
        // version, so establish it explicitly for the compact representation.
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Complementary

        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Layout.minimumWidth: content.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        Layout.minimumHeight: content.implicitHeight

        RowLayout {
            id: content
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            Rectangle {
                visible: Plasmoid.configuration.showIcon
                implicitWidth: Kirigami.Units.iconSizes.small
                implicitHeight: implicitWidth
                radius: width / 2
                color: root.statusColor

                Text {
                    anchors.centerIn: parent
                    text: root.statusSymbol
                    color: "white"
                    font.bold: true
                    font.pixelSize: Math.round(parent.height * 0.78)
                }
            }

            Text {
                text: root.wattText
                font.weight: Font.DemiBold
                verticalAlignment: Text.AlignVCenter
                // Plasma 6.7 can leak the window palette into third-party
                // compact applets. A light foreground with a soft outline
                // remains legible on dark, light, and translucent panels.
                color: "#f2f2f2"
                style: Text.Outline
                styleColor: "#66000000"
            }
        }
    }

    fullRepresentation: Item {
        implicitWidth: Kirigami.Units.gridUnit * 15
        implicitHeight: Kirigami.Units.gridUnit * 10

        ColumnLayout {
            anchors {
                fill: parent
                margins: Kirigami.Units.largeSpacing
            }
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.largeSpacing

                Rectangle {
                    implicitWidth: Kirigami.Units.iconSizes.large
                    implicitHeight: implicitWidth
                    radius: width / 2
                    color: root.statusColor

                    Text {
                        anchors.centerIn: parent
                        text: root.statusSymbol
                        color: "white"
                        font.bold: true
                        font.pixelSize: Math.round(parent.height * 0.72)
                    }
                }

                PlasmaComponents3.Label {
                    text: root.wattText
                    font.pixelSize: Math.round(Kirigami.Units.gridUnit * 1.4)
                    font.weight: Font.DemiBold
                }
            }

            Kirigami.Separator {
                Layout.fillWidth: true
            }

            GridLayout {
                columns: 2
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.smallSpacing

                PlasmaComponents3.Label {
                    text: i18n("Battery state")
                    opacity: 0.65
                }
                PlasmaComponents3.Label {
                    text: root.powerState
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                }

                PlasmaComponents3.Label {
                    visible: root.capacity >= 0
                    text: i18n("Charge")
                    opacity: 0.65
                }
                PlasmaComponents3.Label {
                    visible: root.capacity >= 0
                    text: i18nc("Battery charge percentage", "%1%", root.capacity)
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                }

                PlasmaComponents3.Label {
                    text: i18n("Source")
                    opacity: 0.65
                }
                PlasmaComponents3.Label {
                    text: root.batteryCount === 1
                        ? i18n("Internal battery")
                        : i18np("%1 battery", "%1 batteries", root.batteryCount)
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                }
            }

            Item {
                Layout.fillHeight: true
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: i18n("Battery flow; AC input power may differ.")
                opacity: 0.65
                font.pixelSize: Math.round(Kirigami.Units.gridUnit * 0.65)
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
