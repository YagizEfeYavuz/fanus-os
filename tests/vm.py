#!/usr/bin/env python3
"""Fanus OS'u sanal makinede açar ve dışarıdan (klavye, fare, ekran) sürer.

  vm.py baslat <klasör> [--iso X] [--uefi|--bios] [--ag] [--ek dosya] [--cekirdek klasör satır]   VM'i arka planda açar
  vm.py ekran  <klasör> <ad>        ekran görüntüsü: <klasör>/<ad>.png
  vm.py tus    <klasör> <tuş>...    ör. ret, tab, ctrl-alt-f3, meta_l-spc
  vm.py yaz    <klasör> <metin>     ABD klavye düzenine göre yazar
  vm.py tikla  <klasör> <x> <y>     yüzde olarak konum (0-100)
  vm.py komut  <klasör> <komut> [saniye]   seri konsolda (--cekirdek ile açıldıysa)
  vm.py durdur <klasör>
"""
import json, os, re, shutil, socket, subprocess, sys, time

def qmp(k, *komutlar):
    s = socket.socket(socket.AF_UNIX); s.settimeout(60); s.connect(f"{k}/qmp"); f = s.makefile("rw")
    def al():
        while True:
            m = json.loads(f.readline())
            if "return" in m: return m["return"]
            if "error" in m: sys.exit(f"QMP: {m['error']['desc']}")
    json.loads(f.readline())
    f.write('{"execute":"qmp_capabilities"}\n'); f.flush(); al()
    r = None
    for ad, arg in komutlar:
        f.write(json.dumps({"execute": ad, "arguments": arg}) + "\n"); f.flush(); r = al()
    s.close(); return r

def tus(k, t): qmp(k, ("send-key", {"keys": [{"type": "qcode", "data": x} for x in t.split("-")], "hold-time": 40})); time.sleep(0.09)

OZEL = {" ": "spc", "+": "shift-equal", "@": "shift-2", "!": "shift-1", "%": "shift-5", "{": "shift-bracket_left", "}": "shift-bracket_right", "[": "bracket_left", "]": "bracket_right", "?": "shift-slash", "\\": "backslash", "\n": "ret", "-": "minus", ".": "dot", "/": "slash", ",": "comma", ";": "semicolon", "=": "equal", "'": "apostrophe",
        "_": "shift-minus", ":": "shift-semicolon", "|": "shift-backslash", ">": "shift-dot", "*": "shift-8", "&": "shift-7", "$": "shift-4",
        '"': "shift-apostrophe", "(": "shift-9", ")": "shift-0", "~": "shift-grave_accent"}

def baslat(k, a):
    os.makedirs(k, exist_ok=True); disk = f"{k}/disk.qcow2"
    if not os.path.exists(disk): subprocess.run(["qemu-img", "create", "-q", "-f", "qcow2", disk, "30G"], check=True)
    c = ["qemu-system-x86_64", "-machine", "q35", "-accel", "kvm" if os.access("/dev/kvm", os.W_OK) else "tcg,thread=multi",
         "-cpu", "Nehalem", "-smp", "4", "-m", "4096", "-vga", "none", "-device", "virtio-vga,xres=%s,yres=%s" % tuple(os.environ.get("FANUS_VM_EKRAN", "1280x800").split("x")), "-display", "none",
         "-device", "qemu-xhci", "-device", "usb-tablet", "-device", "usb-kbd", "-chardev", f"socket,id=s,path={k}/seri,server=on,wait=off,logfile={k}/seri.log", "-serial", "chardev:s",
         "-qmp", f"unix:{k}/qmp,server,nowait", "-drive", f"file={disk},if=virtio,format=qcow2,cache=unsafe",
         "-nic", "user" if "--ag" in a else "none", "-daemonize", "-pidfile", f"{k}/pid"]
    if "--uefi" in a:
        v = f"{k}/vars.fd"
        if not os.path.exists(v): shutil.copy("/usr/share/OVMF/OVMF_VARS_4M.fd", v)
        c += ["-drive", "if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd", "-drive", f"if=pflash,format=raw,file={v}"]
    if "--ek" in a: c += ["-drive", f"file={os.path.abspath(a[a.index('--ek') + 1])},if=virtio,format=raw,readonly=on"]
    if "--iso" in a: c += ["-cdrom", a[a.index("--iso") + 1], "-boot", "d"]
    if "--cekirdek" in a:  # seri konsollu açılış: ISO'nun kendisi değişmez, yalnızca çekirdek satırı farklı
        d = a[a.index("--cekirdek") + 1]; c += ["-kernel", f"{d}/vmlinuz", "-initrd", f"{d}/initrd", "-append", open(f"{d}/satir").read().strip() + " " + a[a.index("--cekirdek") + 2]]
    subprocess.run(c, check=True)

def komut(k, metin, sure=60):
    """Seri konsolda komut çalıştırır, çıktısını ve çıkış kodunu yazar. İlk çağrıda oturum açar."""
    s = socket.socket(socket.AF_UNIX); s.connect(f"{k}/seri"); s.settimeout(1)
    def oku(desen, sn):
        b, son = "", time.time() + sn
        while time.time() < son:
            try: b += s.recv(65536).decode(errors="replace")
            except TimeoutError: pass
            if re.search(desen, b): return b
        return None
    if not os.path.exists(f"{k}/oturum"):
        for _ in range(int(sure / 5)):
            s.sendall(b"\n")
            if oku(r"login: $", 5): break
        else: sys.exit("giriş istemi gelmedi")
        s.sendall(b"fanus\n"); oku(r"\x1b\]133;B|[$#>] $", 40); time.sleep(2)
        s.sendall(b"exec bash --norc --noprofile\n"); oku(r"bash-[0-9.]+[$#] ", 40); time.sleep(1); s.sendall(b"stty -echo cols 200; PS1=; bind 'set enable-bracketed-paste off'; unset PROMPT_COMMAND\n"); time.sleep(2); oku("$^", 2); open(f"{k}/oturum", "w").close()
    s.sendall(f"{{ {metin}\n}} 2>&1; echo \"BIT\"TI:$?\n".encode()); b = oku(r"BITTI:\d+", sure)
    if b is None: sys.exit("süre doldu")
    print(re.sub(r"\x1b\][^\x07\x1b]*(\x07|\x1b\\)|\x1b\[[0-9;?<>=]*[a-zA-Z]|\r", "", b).strip()); sys.exit(0 if b.rstrip().endswith("BITTI:0") else 1)

def main():
    if len(sys.argv) < 3: sys.exit(__doc__)
    is_, k, a = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3:]
    if is_ == "baslat": baslat(k, a)
    elif is_ == "ekran": qmp(k, ("screendump", {"filename": f"{k}/{a[0]}.png", "format": "png"}))
    elif is_ == "tus": [tus(k, t) for t in a]
    elif is_ == "yaz": [tus(k, OZEL.get(h) or (f"shift-{h.lower()}" if h.isupper() else h)) for h in a[0]]
    elif is_ == "tikla":
        x, y = (int(float(v) * 327.67) for v in a[:2])
        qmp(k, ("input-send-event", {"events": [{"type": "abs", "data": {"axis": "x", "value": x}}, {"type": "abs", "data": {"axis": "y", "value": y}}]})); time.sleep(0.4)
        for d in (True, False): qmp(k, ("input-send-event", {"events": [{"type": "btn", "data": {"down": d, "button": "left"}}]})); time.sleep(0.2)
    elif is_ == "komut": komut(k, a[0], int(a[1]) if len(a) > 1 else 60)
    elif is_ == "durdur": qmp(k, ("quit", {}))
    else: sys.exit(__doc__)
main()
