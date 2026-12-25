import QtQuick
import Quickshell
import qs.Ui

// Omarchy は外部サービスにはロック状態を公開せず，バー経由で通知する．
BarWidget {
  moduleName: "sabaku.fcitx-lock"
  visible: false

  readonly property bool sessionLocked: !!(bar && bar.sessionLocked)

  function deactivateFcitxIfLocked() {
    if (sessionLocked) Quickshell.execDetached(["fcitx5-remote", "-c"])
  }

  onSessionLockedChanged: deactivateFcitxIfLocked()

  // 生成時点で既にロック済みだと変化通知が来ないため，初期状態も判定する．
  Component.onCompleted: deactivateFcitxIfLocked()
}
