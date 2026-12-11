// RPG のリミットゲージ風に、割合 (CPU・メモリなど) を細いバーで見せるモジュール。
// (dotfiles: quattro/.config/omarchy/bar/modules/LimitGauge.qml)
//
// ふだんは青いゲージが伸び縮みし、しきい値 (limit) を超えると黄色に変わって明滅する
// (「LIMIT BREAK」状態。明滅は 1 秒ごとの切り替え)。ゲージの右に数字も出す。
//
// exec の JSON で状態も渡せる:
//   class "muted"     … ゲージを灰色にし、数字の代わりに MUTE と出す (音量のミュート)
//   class "charging"  … ゲージを緑にする (充電中)
//   marker (0-100)    … ゲージの中のその位置に白い目盛りを立てる (充電の上限など)
//
// shell.json の bar.layout に { "id": "...", "type": "qml",
//   "source": "~/.config/omarchy/bar/modules/LimitGauge.qml", ...settings } で置く。
//
// settings:
//   exec        string  実行コマンド (bash -c)。Waybar 形式 JSON の percentage (0-100) と tooltip を読む
//   interval    number  秒 (既定 5)
//   label       string  ゲージの左に出す短い名前 (例 "CPU")
//   limit       number  これ以上で LIMIT 状態 (既定 90)
//   alertBelow  bool    true なら limit 以下で LIMIT 状態 (バッテリー残量向け。既定 false)
//   width       number  ゲージの長さ px (既定 40)
//   onClick / onRightClick / onMiddleClick   string  クリック時コマンド
//   onScrollUp / onScrollDown                string  ホイール時コマンド
//   クリックとホイールのあとは exec をすぐ読み直す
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
  property string state_: ""
  property real marker: -1

  function setting(name, fallback) {
    var value = settings ? settings[name] : undefined
    return value === undefined || value === null ? fallback : value
  }

  readonly property real limit: Number(setting("limit", 90))
  readonly property bool alertBelow: setting("alertBelow", false) === true
  readonly property bool muted: state_ === "muted"
  readonly property bool charging: state_ === "charging"
  readonly property bool limitBreak: !muted && !charging
    && (alertBelow ? percent <= limit : percent >= limit)
  readonly property real padding: Number(setting("padding", 8))
  readonly property real rightMargin: Number(setting("margin", 0))
  readonly property color foreground: bar ? bar.foreground : "white"
  readonly property bool animate: Commons.Style.duration(100) > 0
  property bool blinkDim: false

  Timer {
    interval: 1000
    repeat: true
    running: root.limitBreak && root.animate
    onTriggered: root.blinkDim = !root.blinkDim
    onRunningChanged: if (!running) root.blinkDim = false
  }

  // ゲージの色: LIMIT は黄、充電中は緑、ミュートは灰、ふだんは青
  readonly property color fillFrom: limitBreak ? "#ff9d2e" : charging ? "#1f9e5a"
    : muted ? "#4a5060" : "#2556d8"
  readonly property color fillTo: limitBreak ? "#fff27a" : charging ? "#8ff0a4"
    : muted ? "#8a90a0" : "#7fd8ff"
  readonly property color valueColor: limitBreak ? "#ffd84a" : root.foreground

  implicitWidth: row.implicitWidth + padding * 2 + rightMargin
  implicitHeight: bar ? bar.barSize : 26

  function update(raw) {
    var data = null
    try { data = JSON.parse(String(raw || "").trim()) } catch (e) { data = null }
    if (!data || typeof data !== "object") return
    var p = Number(data.percentage)
    if (isFinite(p)) percent = Math.max(0, Math.min(100, p))
    tip = data.tooltip !== undefined ? String(data.tooltip) : ""
    state_ = data["class"] !== undefined ? String(data["class"]) : ""
    var m = Number(data.marker)
    marker = data.marker !== undefined && isFinite(m) ? Math.max(0, Math.min(100, m)) : -1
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
    spacing: 4

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: String(root.setting("label", ""))
      visible: text !== ""
      textFormat: Text.PlainText
      font.family: bar ? bar.fontFamily : "JetBrainsMono Nerd Font"
      font.pixelSize: 9
      font.bold: true
      font.letterSpacing: 0.5
      color: root.valueColor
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
          GradientStop { position: 0.0; color: root.fillFrom }
          GradientStop { position: 1.0; color: root.fillTo }
        }

        Behavior on width {
          NumberAnimation { duration: Commons.Style.duration(250); easing.type: Easing.OutCubic }
        }

        // LIMIT 状態のあいだだけ明滅する。なめらかなアニメーションは毎フレーム
        // バー全体を描き直して CPU を食う (quickshell と Hyprland で常時 40% 近く)
        // ので、1 秒ごとに明暗を切り替えるだけにする (描き直しは 1 秒に 1 回)
        opacity: root.limitBreak && root.animate && root.blinkDim ? 0.5 : 1.0
      }

      // 目盛り (充電の上限など)。ゲージの上下に少しはみ出す白い縦線
      Rectangle {
        visible: root.marker >= 0 && root.marker < 100
        x: 1.5 + (parent.width - 3) * root.marker / 100 - width / 2
        y: -1.5
        width: 1.5
        height: parent.height + 3
        radius: 0.75
        color: Qt.rgba(1, 1, 1, 0.9)
      }
    }

    // 数字。桁が変わっても幅が揺れないよう "100%" の幅で右寄せにする
    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.setting("showValue", true) !== false
      width: valueMetrics.width
      horizontalAlignment: Text.AlignRight
      text: root.muted ? "MUTE" : Math.round(root.percent) + "%"
      textFormat: Text.PlainText
      font.family: bar ? bar.fontFamily : "JetBrainsMono Nerd Font"
      font.pixelSize: Number(root.setting("fontSize", 11))
      font.features: { "tnum": 1 }
      color: root.valueColor
      opacity: root.muted ? 0.6 : 1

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
      root.runAndRefresh(command)
    }

    onWheel: function(wheel) {
      var up = wheel.angleDelta.y > 0
      root.runAndRefresh(String(root.setting(up ? "onScrollUp" : "onScrollDown", "")))
    }
  }

  // コマンドを走らせ、少し待ってから exec を読み直す (音量などをすぐ反映する)
  function runAndRefresh(command) {
    if (command === "" || !bar) return
    bar.run(command)
    refresh.restart()
  }

  Timer {
    id: refresh
    interval: 250
    onTriggered: if (!proc.running) proc.running = true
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
