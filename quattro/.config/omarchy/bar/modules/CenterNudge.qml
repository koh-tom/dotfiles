// バーの真ん中 (center) の塊を、右側とぶつかるときだけ左へずらす見えないモジュール。
// (dotfiles: quattro/.config/omarchy/bar/modules/CenterNudge.qml)
//
// omarchy-shell の center は常に画面のど真ん中に固定で、右側 (動画の題名、Claude の札…) が
// 伸びると上に重なって読めなくなる。普段は真ん中のまま、重なるときだけ右側の手前まで
// 左へ寄せる。左側 (ワークスペース) にもぶつかるなら、そこで止める。
//
// shell.json の bar.layout.center のどこかに { "id": "center-nudge", "type": "qml",
//   "source": "~/.config/omarchy/bar/modules/CenterNudge.qml" } を置く。幅 0 で何も描かない。
//
// 標準の Bar.qml (/usr/share/omarchy/shell/plugins/bar/Bar.qml) の中の作りに頼っている:
// CenterBox (crossSize と extent を持つ) の x を書き換え、region が left / right / centerBegin /
// centerEnd の ModuleList の幅を見る。omarchy の更新で作りが変わって見つからなければ、
// 何もしない (いつもの真ん中固定に戻るだけ)。
//
// settings (任意):
//   gap  number  右側・左側との間をあける幅 px (既定 12)
import QtQuick

Item {
  id: root

  property var bar
  property string moduleName
  property var settings

  readonly property real gap: settings && settings.gap !== undefined ? settings.gap : 12

  implicitWidth: 0
  implicitHeight: 0
  visible: false

  property var box: null

  function findBox() {
    var p = root.parent
    for (var i = 0; p && i < 12; i++, p = p.parent) {
      if (p.crossSize !== undefined && p.extent !== undefined && p.fixedEdge !== undefined) return p
    }
    return null
  }

  function regionIn(item, name) {
    if (!item) return null
    var kids = item.children
    for (var i = 0; i < kids.length; i++) {
      if (kids[i].region === name) return kids[i]
    }
    return null
  }

  function centered(b) {
    return Math.round((b.parent.width - b.width) / 2)
  }

  function attach() {
    var b = findBox()
    var sections = b ? b.parent : null
    // 切り欠きのある画面では最初から右側の隣に並ぶので触らない
    if (!b || !sections || sections.besideRight === undefined || sections.besideRight) return
    var surface = sections.parent ? sections.parent.parent : null
    var left = regionIn(surface, "left")
    var right = regionIn(surface, "right")
    var begin = regionIn(sections, "centerBegin")
    var end = regionIn(sections, "centerEnd")
    if (!left || !right) return

    root.box = b
    b.x = Qt.binding(function() {
      var x = root.centered(b)
      var maxX = right.x - root.gap - (end ? end.width : 0) - b.width
      var minX = left.x + left.width + root.gap + (begin ? begin.width : 0)
      if (x > maxX) x = maxX
      if (x < minX) x = minX
      return Math.round(x)
    })
  }

  // 外したら (shell.json から消したら) 元の真ん中固定に戻す
  Component.onDestruction: {
    var b = root.box
    if (b) b.x = Qt.binding(function() { return Math.round((b.parent.width - b.width) / 2) })
  }

  // 並びが組み上がってから探す
  Timer {
    interval: 0
    running: true
    onTriggered: root.attach()
  }
}
