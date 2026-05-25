import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_city: cityField.text

    QQC2.TextField {
        id: cityField
        Kirigami.FormData.label: "City:"
        placeholderText: "e.g. Denver"
    }
}
