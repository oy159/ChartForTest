import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import "components" as Components

ApplicationWindow {
    id: root
    visible: true
    width: 1200
    height:800
    minimumWidth: 1200
    minimumHeight: 800
    title: "UI"
    // 去除系统标题栏与边框，但保留普通窗口类型以出现在任务栏
    // flags: Qt.Window | Qt.FramelessWindowHint

    // 动画窗口打开状态（用于控制右上角关闭按钮动画）
    // 动画窗口打开状态（自动聚合，避免逐个枚举）
    property bool anyAnimatedWindowOpen: theme.anyAnimatedWindowOpen

    FontLoader {
        id: iconFont
        source: "qrc:/new/prefix1/fonts/fontawesome-free-6.7.2-desktop/otfs/Font Awesome 6 Free-Solid-900.otf"
    }

    Components.ETheme {
        id: theme
    }

    color: theme.primaryColor

    // 全局：无边框窗口缩放边距
    readonly property int resizeMargin: 6



    Components.EAlertDialog {
        id: exitDialog
        title: "要退出应用吗？"
        message: "退出将关闭所有窗口。"
        cancelText: "取消"
        confirmText: "退出"
        dismissOnOverlay: false
        onConfirm: root.close()
    }

}