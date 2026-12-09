// RPG のリミットゲージ風に、割合 (CPU・メモリなど) を細いバーで見せるモジュール。
// (dotfiles: quattro/.config/omarchy/bar/modules/LimitGauge.qml)
//
// ふだんは青いゲージが伸び縮みし、しきい値 (limit) を超えると黄色に変わって明滅する
// (「LIMIT BREAK」状態)。ゲージの右に数字も出す。
//
// shell.json の bar.layout に { "id": "...", "type": "qml",
//   "source": "~/.config/omarchy/bar/modules/LimitGauge.qml", ...settings } で置く。
//
// settings:
//   exec        string  実行コマンド (bash -c)。Waybar 形式 JSON の percentage (0-100) と tooltip を読む
//   interval    number  秒 (既定 5)
//   label       string  ゲージの左に出す短い名前 (例 "CPU")
//   limit       number  これ以上で LIMIT 状態 (既定 90)
//   width       number  ゲージの長さ px (既定 40)
//   onClick / onRightClick / onMiddleClick   string  クリック時コマンド
//   padding     number  左右パディング px (既定 8)
//   margin      number  右マージン px (既定 0)
//   showValue   bool    右に数字を出す (既定 true)
//   fontSize    number  数字の大きさ px (既定 11)
import QtQuick
import Quickshell.Io
import qs.Commons as Commons

Item {
  id: root

  property var bar
  property string moduleName
  property var settings

  property real percent: 0
  property string tip: ""

  function setting(name, fallback) {
    var value = settings ? settings[name] : undefined
    return value === undefined || value === null ? fallback : value
  }

  readonly property real limit: Number(setting("limit", 90))
  readonly property bool limitBreak: percent >= limit
  readonly property real padding: Number(setting("padding", 8))
  readonly property real rightMargin: Number(setting("margin", 0))
  readonly property color foreground: bar ? bar.foreground : "white"
  readonly property bool animate: Commons.Style.duration(100) > 0

  implicitWidth: row.implicitWidth + padding * 2 + rightMargin
  implicitHeight: bar ? bar.barSize : 26

  function update(raw) {
    var data = null
    try { data = JSON.parse(String(raw || "").trim()) } catch (e) { data = null }
    if (!data || typeof data !== "object") return
    var p = Number(data.percentage)
    if (isFinite(p)) percent = Math.max(0, Math.min(100, p))
    tip = data.tooltip !== undefined ? String(data.tooltip) : ""
  }

  Rectangle {
    id: background
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width - root.rightMargin
    height: parent.height - 6
    radius: height / 2
    color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.12)
  }

  Row {
    id: row
    anchors.centerIn: background
    spacing: 5

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: String(root.setting("label", ""))
      visible: text !== ""
      textFormat: Text.PlainText
      font.family: bar ? bar.fontFamily : "JetBrainsMono Nerd Font"
      font.pixelSize: 9
      font.bold: true
      font.letterSpacing: 0.5
      color: root.limitBreak ? "#ffd84a" : root.foreground
      opacity: root.limitBreak ? 1 : 0.8
    }

    // ゲージの枠: 紺の地に細い白枠 (FF 風のウィンドウ枠)
    Rectangle {
      id: frame
      anchors.verticalCenter: parent.verticalCenter
      width: Number(root.setting("width", 40))
      height: 7
      radius: 2
      color: "#0b1638"
      border.width: 1
      border.color: Qt.rgba(1, 1, 1, 0.55)

      Rectangle {
        id: fill
        x: 1.5
        y: 1.5
        height: parent.height - 3
        radius: 1
        width: Math.max(0, (parent.width - 3) * root.percent / 100)
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.0; color: root.limitBreak ? "#ff9d2e" : "#2556d8" }
          GradientStop { position: 1.0; color: root.limitBreak ? "#fff27a" : "#7fd8ff" }
        }

        Behavior on width {
          NumberAnimation { duration: Commons.Style.duration(250); easing.type: Easing.OutCubic }
        }

        // LIMIT 状態のあいだだけ明滅する (アニメーションを切っていれば点灯のまま)
        SequentialAnimation on opacity {
          running: root.limitBreak && root.animate
          loops: Animation.Infinite
          alwaysRunToEnd: true
          NumberAnimation { to: 0.45; duration: 450; easing.type: Easing.InOutSine }
          NumberAnimation { to: 1.0; duration: 450; easing.type: Easing.InOutSine }
        }
      }
    }

    // 数字。桁が変わっても幅が揺れないよう "100%" の幅で右寄せにする
    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.setting("showValue", true) !== false
      width: valueMetrics.width
      horizontalAlignment: Text.AlignRight
      text: Math.round(root.percent) + "%"
      textFormat: Text.PlainText
      font.family: bar ? bar.fontFamily : "JetBrainsMono Nerd Font"
      font.pixelSize: Number(root.setting("fontSize", 11))
      font.features: { "tnum": 1 }
      color: root.limitBreak ? "#ffd84a" : root.foreground

      TextMetrics {
        id: valueMetrics
        font: parent.font
        text: "100%"
      }
    }
  }

  MouseArea {
    anchors.fill: background
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    hoverEnabled: true

    onEntered: {
      var text = (root.limitBreak ? "LIMIT BREAK!\n" : "") + Math.round(root.percent) + "%"
        + (root.tip !== "" ? "\n" + root.tip : "")
      if (bar) bar.showTooltip(root, text)
    }
    onExited: if (bar) bar.hideTooltip(root)

    onClicked: function(mouse) {
      var command = ""
      if (mouse.button === Qt.RightButton) command = String(root.setting("onRightClick", ""))
      else if (mouse.button === Qt.MiddleButton) command = String(root.setting("onMiddleClick", ""))
      else command = String(root.setting("onClick", ""))
      if (command !== "" && bar) bar.run(command)
    }
  }

  Process {
    id: proc
    command: ["bash", "-c", String(root.setting("exec", ""))]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.update(text)
    }
  }

  Timer {
    interval: Math.max(1, Number(root.setting("interval", 5))) * 1000
    running: String(root.setting("exec", "")) !== ""
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!proc.running) proc.running = true
  }
}
