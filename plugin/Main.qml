import QtQuick
import QtQuick.Layouts
import linctrl_desktop
import "pages"

ColumnLayout {
    id: root
    property var serverRoot: null
    readonly property var webClient: serverRoot?.webClient ?? null
    readonly property var server: ApplicationService.currentServer
    readonly property string token: server?.session.jwt ?? ""
    readonly property string address: server?.address ?? ""
    property bool ready: false
    spacing: 12
    function reset() {
        ready = false;
        Qt.callLater(function() { root.ready = root.token.length > 0; });
    }
    onServerChanged: reset()
    onTokenChanged: reset()
    onAddressChanged: reset()
    Component.onCompleted: reset()
    AppHeading { Layout.fillWidth: true; text: "Файловая система" }
    AppText { visible: !root.ready; text: "Войдите на сервер, чтобы открыть файловую систему." }
    Loader {
        active: root.ready
        Layout.fillWidth: true
        Layout.fillHeight: true
        sourceComponent: Explorer { webClient: root.webClient }
    }
}
