import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    property string weatherIcon: "?"
    property string temperature: "--"
    property string condition: "Loading..."
    property string cityLabel: Plasmoid.configuration.city

    fullRepresentation: ColumnLayout {
        spacing: 6

        Layout.minimumWidth: 120
        Layout.minimumHeight: 140
        Layout.preferredWidth: 150
        Layout.preferredHeight: 175

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.weatherIcon
            font.pixelSize: 48
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.temperature + "°F"
            font.pixelSize: 32
            font.bold: true
            color: Kirigami.Theme.textColor
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.condition
            font.pixelSize: 13
            color: Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.cityLabel
            font.pixelSize: 11
            color: Kirigami.Theme.disabledTextColor
        }
    }

    function weatherEmoji(code) {
        var c = parseInt(code)
        if (c === 113) return "☀️"
        if (c === 116) return "⛅"
        if (c === 119 || c === 122) return "☁️"
        if (c === 143 || c === 248 || c === 260) return "🌫️"
        if (c === 200 || c === 386 || c === 389 || c === 392 || c === 395) return "⛈️"
        if (c === 179 || c === 182 || c === 185 || c === 227 || c === 230 ||
            c === 281 || c === 284 || (c >= 311 && c <= 338) || c === 350 ||
            (c >= 362 && c <= 377)) return "❄️"
        return "🌧️"
    }

    function fetchWeather() {
        var city = Plasmoid.configuration.city
        if (!city || city.length === 0) return

        var xhr = new XMLHttpRequest()
        xhr.open("GET", "https://wttr.in/" + encodeURIComponent(city) + "?format=j1")
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText)
                    var cur = data.current_condition[0]
                    root.temperature = cur.temp_F
                    root.condition = cur.weatherDesc[0].value
                    root.weatherIcon = weatherEmoji(cur.weatherCode)
                    root.cityLabel = Plasmoid.configuration.city
                } catch (e) { /* retain last values on parse error */ }
            }
        }
        xhr.send()
    }

    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: root.fetchWeather()
    }

    Component.onCompleted: root.fetchWeather()
}
