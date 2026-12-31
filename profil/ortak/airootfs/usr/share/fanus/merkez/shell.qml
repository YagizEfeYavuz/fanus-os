//@ pragma AppId fanus-merkez
// Fanus Merkez: karşılama, güncelleme, eski ana dönüş, masaüstü ekleme.   Açmak için: fanus-merkez [sayfa]
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ShellRoot {
    id: kok

    readonly property bool tr: (Quickshell.env("LC_ALL") || Quickshell.env("LC_MESSAGES") || Quickshell.env("LANG") || "").startsWith("tr")
    function t(a, b) { return tr ? a : b; }
    property string sayfa: Quickshell.env("FANUS_SAYFA") || "basla"
    readonly property string is_: "/usr/lib/fanus/merkez-is"

    // Renkler Fanusshell'le aynı yerden gelir; o yoksa seçilen manzaranınkiler.
    FileView { path: Quickshell.env("HOME") + "/.local/state/fanusshell/colors.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        JsonAdapter { id: r
            property string primary: "#80d5d3"; property string on_primary: "#003736"
            property string primary_container: "#00504f"; property string on_primary_container: "#9cf1ef"
            property string surface: "#0e1514"; property string surface_container: "#1a2121"; property string surface_container_high: "#252b2b"
            property string on_surface: "#dde4e3"; property string on_surface_variant: "#bec9c8"; property string outline_variant: "#3f4948"
            property string tertiary: "#b2c8e8"; property string error: "#ffb4ab" } }

    component Sor: Process { id: s; property string ne; property var veri: null; property bool bakiyor: running
        command: [kok.is_, ne]
        stdout: StdioCollector { onStreamFinished: { try { s.veri = JSON.parse(text); } catch (e) { s.veri = null; } } } }
    Sor { id: genel; ne: "genel"; running: true }
    Sor { id: gunc; ne: "guncelleme"; running: true }
    Sor { id: anlar; ne: "anlar"; running: true }
    Sor { id: masa; ne: "masaustleri"; running: true }
    Sor { id: gor; ne: "gorunum"; running: true }

    // Yetki isteyen işler görünür bir terminalde yapılır: ne çalıştığını görürsün, parolayı sudo sorar.
    // Pencere açıkken bilgisayar kendiliğinden uyumaz; yarım kalan güncelleme sistemi bozabilir.
    function terminalde(baslik, komut) {
        Quickshell.execDetached(["systemd-inhibit", "--what=idle:sleep:handle-lid-switch", "--mode=block", "--who=Fanus Merkez", "--why=" + baslik, "kitty", "--title", baslik, "-o", "remember_window_size=no", "-o", "initial_window_width=860", "-o", "initial_window_height=460", "env", "SUDO_PROMPT=" + t("Parolanı yaz (yazarken görünmez), sonra Enter: ", "Type your password (it stays invisible), then Enter: "), "sh", "-c", komut + "; echo; printf '%s ' \"" + t("Kapatmak için Enter", "Press Enter to close") + "\"; read x"]);
    }

    component Yazi: Text { color: r.on_surface; font.family: "Rubik"; font.pixelSize: 15; wrapMode: Text.WordWrap }
    component Simge: Text { color: r.on_surface; font.family: "Fanus Simgeler"; font.pixelSize: 21 }
    component Dugme: Rectangle { id: d; property string yazi; property bool ana: false; property bool acik: true; signal basildi()
        implicitWidth: y.implicitWidth + 44; implicitHeight: 42; radius: 6; opacity: acik ? 1 : 0.4
        color: ana ? r.primary : (f.containsMouse || activeFocus ? r.surface_container_high : "transparent"); border.width: ana ? 0 : 1; border.color: r.outline_variant
        activeFocusOnTab: true; scale: f.pressed ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: 110 } } Behavior on color { ColorAnimation { duration: 140 } }
        Rectangle { anchors.fill: parent; anchors.margins: -4; radius: 9; color: "transparent"; border.width: d.activeFocus ? 2 : 0; border.color: r.primary }
        Yazi { id: y; anchors.centerIn: parent; text: d.yazi; font.weight: 500; color: d.ana ? r.on_primary : r.on_surface; wrapMode: Text.NoWrap }
        MouseArea { id: f; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (d.acik) d.basildi() }
        Keys.onReturnPressed: if (acik) basildi(); Keys.onSpacePressed: if (acik) basildi() }
    component Tus: Rectangle { property string yazi; implicitWidth: Math.max(34, ty.implicitWidth + 20); implicitHeight: 32; radius: 5; color: r.surface_container_high; border.width: 1; border.color: r.outline_variant
        Rectangle { x: 1; width: parent.width - 2; height: 3; y: parent.height - 3; radius: 2; color: r.outline_variant }
        Yazi { id: ty; anchors.centerIn: parent; anchors.verticalCenterOffset: -1; text: parent.yazi; font.pixelSize: 13; font.weight: 500 } }
    component Cizgi: Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: r.outline_variant }
    component Baslik: ColumnLayout { property string ust; property string alt; spacing: 4; Layout.fillWidth: true; Layout.bottomMargin: 14
        Yazi { text: parent.ust; font.pixelSize: 28; font.weight: 600; Layout.fillWidth: true }
        Yazi { text: parent.alt; color: r.on_surface_variant; Layout.fillWidth: true } }
    component Liste: ListView { Layout.fillWidth: true; Layout.fillHeight: true; clip: true; boundsBehavior: Flickable.StopAtBounds
        add: Transition { NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: 220 } } }

    FloatingWindow {
        title: "Fanus Merkez"; implicitWidth: 900; implicitHeight: 580; color: r.surface_container
        onClosed: Qt.quit()

        Item { anchors.fill: parent; focus: true; Keys.onEscapePressed: Qt.quit()
            Rectangle { id: ray; width: 232; height: parent.height; color: r.primary_container
                Image { source: "/usr/share/pixmaps/fanus.svg"; sourceSize: Qt.size(184, 184); width: 92; height: 92; x: 26; y: 24 }
                Yazi { x: 28; y: 122; text: "Fanus Merkez"; font.pixelSize: 20; font.weight: 600; color: r.on_primary_container }
                Rectangle { x: 14; width: 204; height: 44; radius: 6; color: r.primary; y: 170 + 48 * Math.max(0, ray.sayfalar.findIndex(s => s[0] === kok.sayfa)); Behavior on y { NumberAnimation { duration: 280; easing.type: Easing.OutBack; easing.overshoot: 1.1 } } }
                readonly property var sayfalar: [["basla", 0xF4F00, kok.t("Başlangıç", "Start")], ["guncelle", 0xF4F03, kok.t("Güncelle", "Update")], ["geri", 0xF4F06, kok.t("Geri dön", "Go back")], ["masaustu", 0xF4F02, kok.t("Masaüstü", "Desktop")], ["gorunum", 0xF4F09, kok.t("Görünüm", "Look")], ["hakkinda", 0xF4F08, kok.t("Hakkında", "About")]]
                Repeater { model: ray.sayfalar
                    Item { id: s; required property var modelData; required property int index; x: 14; y: 170 + index * 48; width: 204; height: 44; activeFocusOnTab: true
                        readonly property bool secili: kok.sayfa === modelData[0]; readonly property color renk: secili ? r.on_primary : r.on_primary_container
                        Simge { x: 14; anchors.verticalCenter: parent.verticalCenter; text: String.fromCodePoint(s.modelData[1]); color: s.renk }
                        Yazi { x: 50; anchors.verticalCenter: parent.verticalCenter; text: s.modelData[2]; color: s.renk; font.pixelSize: 16; font.weight: 500 }
                        Rectangle { visible: s.modelData[0] === "guncelle" && (gunc.veri?.paketler.length ?? 0) > 0; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; width: sy.implicitWidth + 14; height: 22; radius: 11; color: s.secili ? r.on_primary : r.primary
                            Yazi { id: sy; anchors.centerIn: parent; text: gunc.veri?.paketler.length ?? ""; font.pixelSize: 12; font.weight: 600; color: s.secili ? r.primary : r.on_primary } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: kok.sayfa = s.modelData[0] }
                        Keys.onReturnPressed: kok.sayfa = modelData[0]; Keys.onSpacePressed: kok.sayfa = modelData[0] } } }

            Loader { id: ic; anchors { left: ray.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 34; leftMargin: 40 }
                sourceComponent: ({ basla: basla, guncelle: guncelle, geri: geri, masaustu: masaustu, gorunum: gorunum, hakkinda: hakkinda })[kok.sayfa] ?? basla
                onLoaded: gelis.restart()
                ParallelAnimation { id: gelis
                    NumberAnimation { target: ic.item; property: "opacity"; from: 0; to: 1; duration: 200 }
                    NumberAnimation { target: ic.item; property: "x"; from: 26; to: 0; duration: 300; easing.type: Easing.OutCubic } } } } }

    readonly property var md: genel.veri?.masaustu ?? null  // bu oturumun masaüstü: ad, kisayol, dugme (masaustleri.json)
    function iki(x) { return typeof x === "string" ? x : t(x[0], x[1]); }
    Component { id: basla; ColumnLayout { spacing: 0
        Baslik { ust: kok.t("Merhaba ", "Hello ") + (genel.veri?.ad ?? ""); alt: kok.md ? kok.t(kok.md.ad + " için altı kısayol günlük işlerin çoğuna yeter.", "Six " + kok.md.ad + " shortcuts cover most of the day.") : genel.bakiyor ? "" : kok.t("Bilgisayarın hazır. Soldan güncelleyebilir, bozulan bir şeyi geri alabilirsin.", "Your computer is ready. Update it or undo a change from the left.") }
        Repeater { model: kok.md?.kisayol ?? []
            ColumnLayout { id: ks; required property var modelData; Layout.fillWidth: true; spacing: 0; Cizgi {}
                RowLayout { Layout.preferredHeight: 50; spacing: 6
                    Item { Layout.preferredWidth: 190; implicitHeight: 32; Row { spacing: 6; Repeater { model: ks.modelData.tus.map(kok.iki); Tus { required property string modelData; yazi: modelData } } } }
                    Yazi { text: kok.t(ks.modelData.tr, ks.modelData.en); font.pixelSize: 16 } } } }
        Item { Layout.fillHeight: true }
        Row { spacing: 12; Repeater { model: kok.md?.dugme ?? []; Dugme { required property var modelData; yazi: kok.t(modelData.tr, modelData.en); onBasildi: Quickshell.execDetached(modelData.komut) } } } } }

    Component { id: guncelle; ColumnLayout { spacing: 0
        readonly property var p: gunc.veri?.paketler ?? []
        Baslik { ust: gunc.bakiyor ? kok.t("Güncellemelere bakılıyor", "Checking for updates") : p.length ? kok.t(p.length + " güncelleme var", p.length + (p.length === 1 ? " update" : " updates")) : gunc.veri?.durum === "guncel" ? kok.t("Sistem güncel", "Up to date") : kok.t("Güncellemelere bakılamadı", "Could not check for updates")
            alt: p.length ? kok.t("Başlamadan önce bir dönüş noktası kaydedilir; sorun çıkarsa geri dönebilirsin.", "A restore point is saved first, so you can go back if something breaks.") : gunc.veri?.durum === "bakilamadi" && !gunc.bakiyor ? kok.t("İnternet bağlantını kontrol et.", "Check your internet connection.") : "" }
        Cizgi { visible: parent.p.length > 0 }
        Liste { model: parent.p; delegate: Item { required property var modelData; width: ListView.view.width; height: 36
                Yazi { anchors.verticalCenter: parent.verticalCenter; width: parent.width * .5; elide: Text.ElideRight; wrapMode: Text.NoWrap; text: modelData.ad; font.weight: 500 }
                Yazi { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter; text: modelData.yeni; color: r.on_surface_variant; font.pixelSize: 14 } } }
        RowLayout { spacing: 12; Layout.topMargin: 14
            Dugme { ana: true; acik: parent.parent.p.length > 0; yazi: kok.t("Güncelle", "Update"); onBasildi: kok.terminalde("Fanus: " + yazi, "sudo sh -c '/usr/lib/fanus/anahtar-onar; exec pacman -Syu'") }
            Dugme { acik: !gunc.bakiyor; yazi: kok.t("Yeniden bak", "Check again"); onBasildi: gunc.running = true } } } }

    Component { id: geri; ColumnLayout { spacing: 0
        readonly property var a: anlar.veri?.anlar ?? []
        readonly property bool gecmis: anlar.veri?.durum === "gecmis"
        Baslik { ust: parent.gecmis ? kok.t("Eski bir güne bakıyorsun", "You are looking at an earlier day") : kok.t("Bir şey bozulduysa geri dön", "Go back if something broke"); alt: parent.gecmis ? kok.t("Bu gün geçici olarak açık: sistemde yaptığın değişiklikler kapanınca gider, ev klasörün gerçek. Burası sağlamsa aşağıdan bu güne kalıcı olarak dön.", "This day is open temporarily: changes to the system are lost when you shut down; your home folder is real. If all is well here, go back to it for good below.") : kok.t("Sistem her güncellemeden önce kendini kaydeder. Dosyaların (ev klasörün) bundan etkilenmez.", "The system saves itself before every update. Your own files (home folder) are not affected.") }
        Cizgi {}
        Liste { model: parent.a; delegate: Item { required property var modelData; width: ListView.view.width; height: 44
                Yazi { width: 170; anchors.verticalCenter: parent.verticalCenter; text: modelData.tarih; color: r.on_surface_variant; font.pixelSize: 14 }
                Yazi { x: 180; width: parent.width - 190; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; wrapMode: Text.NoWrap; text: modelData.aciklama || kok.t("Dönüş noktası", "Restore point"); font.weight: 500 } }
            Yazi { anchors.centerIn: parent; visible: parent.count === 0 && !anlar.bakiyor && anlar.veri?.durum !== "gecmis"; color: r.on_surface_variant; text: anlar.veri?.durum === "tamam" ? kok.t("Henüz kayıtlı bir nokta yok.", "Nothing saved yet.") : kok.t("Dönüş noktalarına bakılamadı.", "Could not read the restore points.") } }
        RowLayout { spacing: 12; Layout.topMargin: 14
            Dugme { ana: true; acik: parent.parent.a.length > 0 || parent.parent.gecmis; yazi: parent.parent.gecmis ? kok.t("Bu güne kalıcı dön", "Go back to this day for good") : kok.t("Bir noktaya dön", "Go back to a point"); onBasildi: kok.terminalde("Fanus: " + yazi, "if command -v limine-snapper-restore >/dev/null; then sudo limine-snapper-restore; else sudo /usr/lib/fanus/geri-don; fi") }
            Dugme { visible: !parent.parent.gecmis; yazi: kok.t("Şimdi kaydet", "Save now"); onBasildi: { kaydet.running = true; } }
            Process { id: kaydet; command: ["snapper", "-c", "root", "create", "-d", kok.t("Elle kaydedildi", "Saved by hand")]; onExited: anlar.running = true } } } }

    Component { id: masaustu; ColumnLayout { spacing: 0
        Baslik { ust: kok.t("Başka bir masaüstü dene", "Try another desktop"); alt: kok.t("Kurulan masaüstünü giriş ekranında sol alttan seçersin. Şimdiki masaüstün silinmez.", "Pick it at the lower left of the login screen. Your current desktop stays.") }
        Liste { model: masa.veri?.masaustleri ?? []; delegate: Item { required property var modelData; width: ListView.view.width; height: 52
                Cizgi { width: parent.width }
                Yazi { x: 2; anchors.verticalCenter: parent.verticalCenter; text: modelData.ad; font.pixelSize: 16; font.weight: 500 }
                Yazi { visible: modelData.kurulu; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: kok.t("Kurulu", "Installed"); color: r.primary }
                Dugme { visible: !modelData.kurulu; implicitHeight: 34; anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter; yazi: kok.t("Kur", "Install")
                    onBasildi: kok.terminalde("Fanus: " + modelData.ad, "sudo /usr/lib/fanus/masaustu-kur " + modelData.id + " " + (masa.veri?.manzara ?? "derin") + " " + Quickshell.env("USER")) } } } } }

    Component { id: gorunum; ColumnLayout { id: gs; spacing: 0
        property string secili: gor.veri?.masaustu ?? ""
        Process { id: uygula; onExited: gor.running = true }
        Baslik { ust: kok.t("Bir manzara seç", "Pick a view"); alt: (genel.veri?.hyprland ?? true) ? kok.t("Tıkladığın manzara ve renkleri masaüstüne hemen uygulanır. Açılış ve giriş ekranı için aşağıdaki düğmeye bas.", "The view you click and its colours are applied right away. Use the button below for the boot and login screens.") : kok.t("Tıkladığın manzara masaüstüne ve terminale hemen uygulanır; pencere renkleri değişmez. Açılış ve giriş ekranı için aşağıdaki düğmeye bas.", "The view you click is applied to the desktop and the terminal right away; window colours stay. Use the button below for the boot and login screens.") }
        GridLayout { columns: 3; columnSpacing: 14; rowSpacing: 12; Layout.fillWidth: true
            Repeater { model: gor.veri?.manzaralar ?? []
                ColumnLayout { id: mk; required property var modelData; readonly property bool sec: gs.secili === modelData.id; spacing: 6; Layout.fillWidth: true; Layout.preferredWidth: 1; activeFocusOnTab: true
                    function al() { gs.secili = modelData.id; uygula.command = ["/usr/lib/fanus/manzara", modelData.id]; uygula.running = true; }
                    Item { Layout.fillWidth: true; implicitHeight: width * 9 / 16; scale: mf.pressed ? 0.97 : 1; Behavior on scale { NumberAnimation { duration: 110 } }
                        Rectangle { anchors.fill: parent; anchors.margins: -5; radius: 8; color: "transparent"; border.width: mk.sec || mk.activeFocus ? 3 : 0; border.color: r.primary }
                        Image { anchors.fill: parent; source: "file:///usr/share/backgrounds/fanus/" + mk.modelData.id + ".jpg"; sourceSize: Qt.size(400, 225); asynchronous: true; fillMode: Image.PreserveAspectCrop }
                        MouseArea { id: mf; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: mk.al() } }
                    Yazi { text: kok.t(mk.modelData.ad[0], mk.modelData.ad[1]); font.weight: 500; color: mk.sec ? r.primary : r.on_surface }
                    Keys.onReturnPressed: al(); Keys.onSpacePressed: al() } } }
        Item { Layout.fillHeight: true }
        Dugme { ana: true; acik: gs.secili !== "" && gs.secili !== (gor.veri?.sistem ?? ""); yazi: kok.t("Açılışa ve giriş ekranına da uygula", "Apply to boot and login too")
            onBasildi: kok.terminalde("Fanus: " + yazi, "sudo /usr/lib/fanus/manzara-sistem " + gs.secili) } } }

    Component { id: hakkinda; ColumnLayout { spacing: 0
        Baslik { ust: "Fanus OS"; alt: kok.t("Arch Linux tabanlı. Çekirdeği ve bazı araçları CachyOS deposundan gelir.", "Based on Arch Linux. The kernel and some tools come from the CachyOS repository.") }
        Repeater { model: [[0xF4F01, kok.t("Çekirdek", "Kernel"), genel.veri?.cekirdek ?? ""], [0xF4F02, kok.t("Masaüstü", "Desktop"), (kok.md?.ad ?? "") + (genel.veri?.hyprland && genel.veri?.fanusshell ? ", Fanusshell " + genel.veri.fanusshell : "")], [0xF4F03, kok.t("Kurulu paket", "Packages"), String(genel.veri?.paket ?? "")]]
            ColumnLayout { required property var modelData; Layout.fillWidth: true; spacing: 0; Cizgi {}
                RowLayout { Layout.preferredHeight: 48; spacing: 14; Simge { text: String.fromCodePoint(modelData[0]); color: r.primary }
                    Yazi { text: modelData[1]; Layout.preferredWidth: 150; color: r.on_surface_variant } Yazi { text: modelData[2]; font.weight: 500 } } } }
        Cizgi {}
        Item { Layout.fillHeight: true }
        RowLayout { spacing: 12
            Dugme { yazi: "Fanusshell"; onBasildi: Qt.openUrlExternally("https://github.com/YagizEfeYavuz/Fanusshell") }
            Dugme { yazi: "Arch Linux"; onBasildi: Qt.openUrlExternally("https://archlinux.org") }
            Dugme { yazi: "CachyOS"; onBasildi: Qt.openUrlExternally("https://cachyos.org") } } } }
}
