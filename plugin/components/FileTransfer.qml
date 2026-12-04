import QtQuick
import QtQuick.Dialogs
import linctrl_desktop
import "../api"
import "../ExplorerPaths.js" as Paths

Item {
    id: root
    property var webClient: null

    property string error: ""
    property var ownerWindow: null
    readonly property bool busy: request.busy
    signal imported()

    function importInto(directory) {
        error = ""
        openFile.directory = directory
        openFile.open()
    }

    function exportFile(path, name) {
        error = ""
        saveFile.path = path
        saveFile.title = "Экспорт «" + name + "»"
        saveFile.open()
    }

    AppRequest { webClient: root.webClient; id: request }

    FileDialog {
        id: openFile
        parentWindow: root.ownerWindow
        property string directory: ""
        title: "Импорт файла"
        fileMode: FileDialog.OpenFile

        onAccepted: {
            if (typeof File.readLocalFile !== "function") {
                root.error = "Для импорта файлов обновите сборку LinCtrl Desktop.";
                return;
            }
            const file = File.readLocalFile(selectedFile)
            if (file.error) {
                root.error = file.error
                return
            }

            const path = Paths.child(directory, file.name)
            if (!path) {
                root.error = "Имя файла невозможно использовать на сервере."
                return
            }

            request.send("POST", "/filesystem/files/import", { path, content: file.content }, () => root.imported())
        }
    }

    FileDialog {
        id: saveFile
        parentWindow: root.ownerWindow
        property string path: ""
        fileMode: FileDialog.SaveFile

        onAccepted: {
            if (typeof File.saveLocalFile !== "function") {
                root.error = "Для экспорта файлов обновите сборку LinCtrl Desktop.";
                return;
            }
            const destination = selectedFile
            request.send("GET", "/filesystem/files/export?path=" + encodeURIComponent(path), {},
                content => root.error = File.saveLocalFile(destination, content))
        }
    }

    Connections {
        target: request
        function onErrorChanged() { root.error = request.error }
    }
}
