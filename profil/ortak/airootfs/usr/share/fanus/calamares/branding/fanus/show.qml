import QtQuick
import calamares.slideshow 1.0

Presentation {
    id: show
    readonly property bool tr: Qt.locale().name.startsWith("tr")
    Timer { interval: 9000; running: show.activatedInCalamares; repeat: true; onTriggered: show.goToNextSlide() }
    component Kare: Slide {
        id: kare
        property string baslik
        property string metin
        Rectangle { anchors.fill: parent; color: "#17141c" }
        Column {
            anchors.centerIn: parent; spacing: 14; width: parent.width * 0.7
            Image { source: "logo.svg"; width: 120; height: 120; sourceSize: Qt.size(240, 240); anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: kare.baslik; color: "#e6e0e9"; font.pixelSize: 26; font.family: "Rubik"; font.weight: 600; width: parent.width; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter }
            Text { text: kare.metin; color: "#cac4d0"; font.pixelSize: 16; font.family: "Rubik"; width: parent.width; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter }
        }
    }
    Kare { baslik: show.tr ? "Uygulamalar için Süper + Boşluk" : "Super + Space opens your apps"; metin: show.tr ? "Bütün kısayollar Süper + F1 ile açılır." : "Super + F1 lists every shortcut." }
    Kare { baslik: show.tr ? "Renkler duvar kâğıdından gelir" : "Colours come from your wallpaper"; metin: show.tr ? "Süper + I ile ayarları aç, resmi değiştir, arayüz ona uysun." : "Press Super + I, change the picture and the interface follows." }
    Kare { baslik: show.tr ? "Bir güncelleme sorun çıkarırsa" : "If an update goes wrong"; metin: show.tr ? "Açılış menüsündeki Snapshots satırından önceki haline dönebilirsin." : "Pick an earlier state under Snapshots in the boot menu." }
}
