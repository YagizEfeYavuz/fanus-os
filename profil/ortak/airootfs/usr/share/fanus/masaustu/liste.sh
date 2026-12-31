# Hyprland dışındaki masaüstleri: paketler, giriş ekranındaki oturum dosyası, tür
# tür: gtk (dconf), kde, qt, xfce, wl (Wayland pencere yöneticisi), x11 (X11 pencere yöneticisi), cosmic
declare -A PAKET OTURUM TUR
WL="waybar fuzzel mako swaybg swayidle swaylock xdg-desktop-portal-wlr xdg-desktop-portal-gtk"
X11="polybar rofi picom feh dunst xss-lock i3lock xorg-xrandr maim xclip xorg-xrandr xorg-setxkbmap"
GVFS="gvfs gvfs-mtp file-roller"

PAKET[gnome]="gdm gst-plugin-pipewire gst-plugins-good gnome-shell gnome-shell-extension-dash-to-dock gnome-control-center gnome-session gnome-text-editor gnome-calculator gnome-system-monitor gnome-disk-utility gnome-tweaks gnome-shell-extensions loupe ptyxis xdg-desktop-portal-gnome $GVFS"
OTURUM[gnome]=gnome TUR[gnome]=gtk
PAKET[kde]="plasma-desktop plasma-nm plasma-pa plasma-systemmonitor bluedevil powerdevil kscreen kinfocenter konsole dolphin kate gwenview spectacle ark kcalc kde-gtk-config breeze-gtk xdg-desktop-portal-kde"
OTURUM[kde]=plasma TUR[kde]=kde
PAKET[cosmic]="cosmic-session cosmic-comp cosmic-panel cosmic-applets cosmic-app-library cosmic-launcher cosmic-files cosmic-settings cosmic-settings-daemon cosmic-terminal cosmic-text-editor cosmic-bg cosmic-osd cosmic-notifications cosmic-workspaces cosmic-screenshot cosmic-icon-theme xdg-desktop-portal-cosmic"
OTURUM[cosmic]=cosmic TUR[cosmic]=cosmic
PAKET[cinnamon]="cinnamon cinnamon-translations nemo-fileroller gnome-terminal xed xreader gnome-calculator $GVFS"
OTURUM[cinnamon]=cinnamon TUR[cinnamon]=gtk
PAKET[budgie]="budgie-desktop budgie-session budgie-control-center budgie-desktop-view nemo nemo-fileroller gnome-text-editor gnome-calculator $GVFS"
OTURUM[budgie]=budgie-desktop TUR[budgie]=gtk
PAKET[xfce]="xfce4 xfce4-screensaver xfce4-notifyd xfce4-pulseaudio-plugin xfce4-screenshooter xfce4-taskmanager xfce4-whiskermenu-plugin thunar-archive-plugin mousepad ristretto network-manager-applet blueman $GVFS"
OTURUM[xfce]=xfce TUR[xfce]=xfce
PAKET[mate]="mate mate-terminal mate-utils mate-screensaver pluma eom atril engrampa mate-calc mate-system-monitor mate-media mate-power-manager network-manager-applet blueman gvfs gvfs-mtp"
OTURUM[mate]=mate TUR[mate]=gtk
PAKET[lxqt]="lxqt xss-lock i3lock xorg-xrandr featherpad pavucontrol-qt network-manager-applet lxqt-archiver oxygen-icons gvfs gvfs-mtp"
OTURUM[lxqt]=lxqt TUR[lxqt]=qt
PAKET[lxde]="lxde-common xss-lock i3lock xorg-xrandr lxsession lxpanel lxterminal lxappearance lxtask lxrandr lxinput openbox pcmanfm gpicview mousepad network-manager-applet notification-daemon $GVFS"
OTURUM[lxde]=LXDE TUR[lxde]=gtk2
PAKET[niri]="niri $WL xwayland-satellite xdg-desktop-portal-gnome"
OTURUM[niri]=niri TUR[niri]=wl
PAKET[umbriel]="umbriel xdg-desktop-portal-umbriel $WL"
OTURUM[umbriel]=umbriel TUR[umbriel]=wl
PAKET[mango]="mangowm $WL"
OTURUM[mango]=mango TUR[mango]=wl
PAKET[sway]="sway $WL"
OTURUM[sway]=sway TUR[sway]=wl
PAKET[wayfire]="wayfire $WL"
OTURUM[wayfire]=wayfire TUR[wayfire]=wl
PAKET[i3]="i3-wm $X11"
OTURUM[i3]=i3 TUR[i3]=x11
PAKET[qtile]="qtile $X11"
OTURUM[qtile]=qtile TUR[qtile]=x11
