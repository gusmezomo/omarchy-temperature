import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "gusmezomo.temperature"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property int hotAt: 90
  property int ssdHotAt: 75
  property string sensorPath: ""
  property string ssdPath: ""
  property real ssdCelsius: NaN
  property real celsius: NaN
  readonly property bool known: !isNaN(celsius)
  readonly property bool ssdKnown: !isNaN(ssdCelsius)
  readonly property string degrees: known ? I18n.formatNumber(Math.round(celsius)) : "—"
  readonly property string ssdDegrees: ssdKnown ? I18n.formatNumber(Math.round(ssdCelsius)) : "—"
  readonly property string details: !known ? strings.t("unavailable")
    : ssdKnown ? strings.t("tooltip.ssd").arg(degrees).arg(ssdDegrees)
    : strings.t("tooltip").arg(degrees)

  function parse(raw) {
    raw = raw.trim()
    return /^-?\d+$/.test(raw) ? Number(raw) / 1000 : NaN
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // Sensor numbers can change between boots, so they are found by type or name.
  // The CPU package sensor follows the hottest point of the chip, not an average.
  Process {
    id: finder
    running: true
    command: ["sh", "-c", "for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat \"$z/type\")\" = x86_pkg_temp ] && echo \"cpu $z/temp\" && break; done; for h in /sys/class/hwmon/hwmon*; do [ \"$(cat \"$h/name\")\" = nvme ] && echo \"ssd $h/temp1_input\" && break; done"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = text.trim().split("\n")
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].indexOf("cpu ") === 0) root.sensorPath = lines[i].substring(4)
          else if (lines[i].indexOf("ssd ") === 0) root.ssdPath = lines[i].substring(4)
        }
      }
    }
  }

  FileView {
    id: sensor
    path: root.sensorPath
    printErrors: false
    onLoaded: root.celsius = root.parse(text())
    onLoadFailed: root.celsius = NaN
  }

  FileView {
    id: ssdSensor
    path: root.ssdPath
    printErrors: false
    onLoaded: root.ssdCelsius = root.parse(text())
    onLoadFailed: root.ssdCelsius = NaN
  }

  // Each SSD reading is a command to the drive, so it is asked less often.
  Timer {
    interval: 30000
    repeat: true
    running: root.ssdPath !== ""
    onTriggered: ssdSensor.reload()
  }

  Timer {
    interval: 3000
    repeat: true
    running: true
    onTriggered: {
      if (root.sensorPath) sensor.reload()
      else finder.running = true
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: vertical ? root.degrees + "°" : "󰔏 " + root.degrees + "°"
    active: (root.known && root.celsius >= root.hotAt) || (root.ssdKnown && root.ssdCelsius >= root.ssdHotAt)
    pressable: false
    tooltipText: root.details
  }
}
