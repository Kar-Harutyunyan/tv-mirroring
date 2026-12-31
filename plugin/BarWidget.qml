import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "karen.tv-mirror"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool mirroring: false

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // Omarchy keeps this flag file while mirroring is on
  Process {
    id: check
    command: ["sh", "-c", "test -f \"$HOME/.local/state/omarchy/toggles/hypr/external-tv-mirror.lua\""]
    running: true
    onExited: function(exitCode) { root.mirroring = exitCode === 0 }
  }

  // Switching mirroring reloads Hyprland, also when done by keys or the lid
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "configreloaded") check.running = true
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    active: root.mirroring
    text: root.mirroring ? "󰄙" : "󰄘"
    tooltipText: strings.t(root.mirroring ? "tooltip.on" : "tooltip.off")
    onPressed: function(mouseButton) {
      root.bar.run("$HOME/.local/bin/tv-mirror toggle")
    }
  }
}
