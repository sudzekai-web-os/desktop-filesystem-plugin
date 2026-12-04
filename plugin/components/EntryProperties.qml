import QtQuick
import QtQuick.Layouts
import linctrl_desktop

ColumnLayout {
    id: root
    required property var entry
    required property var info
    property var security: null
    property bool busy: false
    property string securityError: ""
    spacing: 12
    function date(value) {
        return value ? String(value).slice(0, 19).replace("T", " ") + " UTC" : "—";
    }

    AppCard {
        Layout.fillWidth: true
        contentItem: ColumnLayout {
            spacing: 10
            AppSubHeading { text: "Общие сведения" }
            PropertyRow { label: "Имя"; value: root.info?.name ?? root.entry?.name }
            PropertyRow { label: "Путь"; value: root.info?.fullName ?? root.entry?.path }
            PropertyRow { label: "Тип"; value: root.entry?.directory ? "Папка" : root.info?.extension || "Файл" }
            PropertyRow { label: "Размер"; value: root.info ? (root.info.length ?? 0) + " Б" : "—" }
            PropertyRow { visible: !!root.entry?.directory; label: "Файлов"; value: root.info?.filesCount }
            PropertyRow { visible: !!root.entry?.directory; label: "Папок"; value: root.info?.directoriesCount }
            PropertyRow { label: "Атрибуты"; value: root.info?.attributes }
        }
    }
    AppCard {
        Layout.fillWidth: true
        contentItem: ColumnLayout {
            spacing: 10
            AppSubHeading { text: "Даты" }
            PropertyRow { label: "Создан"; value: root.date(root.info?.creationTimeUtc) }
            PropertyRow { label: "Изменён"; value: root.date(root.info?.lastWriteTimeUtc) }
            PropertyRow { label: "Последний доступ"; value: root.date(root.info?.lastAccessTimeUtc) }
        }
    }
    AppCard {
        Layout.fillWidth: true
        contentItem: AccessProperties {
            security: root.security
            busy: root.busy
            error: root.securityError
        }
    }
}
