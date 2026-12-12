#!/bin/bash
# Laurzya Linux : une seule barre MATE, en bas (style Windows).
# Met a jour le hook 0550 du dossier de fabrication puis relance la fabrication de l'ISO.
# Usage (sur le SERVEUR) :  wget -qO- <adresse>/barre-en-bas.sh | sudo bash
set -e
[ "$(id -u)" = 0 ] || { echo "Lance-moi avec sudo"; exit 1; }
DIR=""
for d in /srv/laurzya-iso/laurzya-linux-build /srv/laurzya-iso; do
  [ -f "$d/build.sh" ] && [ -d "$d/config/hooks/normal" ] && { DIR="$d"; break; }
done
[ -n "$DIR" ] || { echo "ERREUR : dossier de fabrication introuvable dans /srv/laurzya-iso"; exit 1; }
HOOK="$DIR/config/hooks/normal/0550-panel-mate.hook.chroot"
[ -f "$HOOK" ] && cp "$HOOK" "$HOOK.ancien"
cat > "$HOOK" << 'LAURZYA_HOOK_FIN'
#!/bin/sh
set -e
# UNE SEULE barre MATE, EN BAS (style Windows) :
#   a gauche : menu, Dossier personnel, Chrome, Writer, VLC, puis les fenetres ouvertes ;
#   a droite : zone de notification, horloge, "Afficher le bureau" tout au bout.
# Deux methodes qui decrivent la MEME barre :
#   1. base dconf systeme "laurzya" (lue par toutes les sessions) ;
#   2. disposition officielle /usr/share/mate-panel/layouts/laurzya.layout
#      + default-layout='laurzya' (methode Ubuntu MATE / Mint) : sert si la
#      base dconf n'est pas lue, et quand on reinitialise le panneau
#      (mate-panel --reset) -> on retrouve aussi une seule barre en bas,
#      jamais la disposition MATE d'origine (une barre en haut + une en bas).

apt-get install -y dconf-cli

# --- 1. dconf systeme -------------------------------------------------------
# INDISPENSABLE : sans ce profil, la base "laurzya" n'est jamais lue.
mkdir -p /etc/dconf/profile
cat > /etc/dconf/profile/user << 'PROFILE'
user-db:user
system-db:laurzya
PROFILE

mkdir -p /etc/dconf/db/laurzya.d
cat > /etc/dconf/db/laurzya.d/01-panel << 'PANEL'
[org/mate/panel/general]
default-layout='laurzya'
toplevel-id-list=['bottom']
object-id-list=['main-menu', 'launcher-caja', 'launcher-chrome', 'launcher-writer', 'launcher-vlc', 'window-list', 'notification-area', 'clock-applet', 'show-desktop']

[org/mate/panel/toplevels/bottom]
orientation='bottom'
expand=true
size=34

[org/mate/panel/objects/main-menu]
object-type='menu'
toplevel-id='bottom'
position=0
panel-right-stick=false

[org/mate/panel/objects/launcher-caja]
object-type='launcher'
toplevel-id='bottom'
launcher-location='/usr/share/applications/caja-browser.desktop'
position=10
panel-right-stick=false

[org/mate/panel/objects/launcher-chrome]
object-type='launcher'
toplevel-id='bottom'
launcher-location='/usr/share/applications/google-chrome.desktop'
position=20
panel-right-stick=false

[org/mate/panel/objects/launcher-writer]
object-type='launcher'
toplevel-id='bottom'
launcher-location='/usr/share/applications/libreoffice-writer.desktop'
position=30
panel-right-stick=false

[org/mate/panel/objects/launcher-vlc]
object-type='launcher'
toplevel-id='bottom'
launcher-location='/usr/share/applications/vlc.desktop'
position=40
panel-right-stick=false

[org/mate/panel/objects/window-list]
object-type='applet'
applet-iid='WnckletFactory::WindowListApplet'
toplevel-id='bottom'
position=50
panel-right-stick=false

[org/mate/panel/objects/notification-area]
object-type='applet'
applet-iid='NotificationAreaAppletFactory::NotificationArea'
toplevel-id='bottom'
position=20
panel-right-stick=true

[org/mate/panel/objects/clock-applet]
object-type='applet'
applet-iid='ClockAppletFactory::ClockApplet'
toplevel-id='bottom'
position=10
panel-right-stick=true

[org/mate/panel/objects/show-desktop]
object-type='applet'
applet-iid='WnckletFactory::ShowDesktopApplet'
toplevel-id='bottom'
position=0
panel-right-stick=true
PANEL

dconf update

# --- 2. disposition officielle mate-panel (meme barre) ----------------------
mkdir -p /usr/share/mate-panel/layouts
cat > /usr/share/mate-panel/layouts/laurzya.layout << 'LAYOUT'
[Toplevel bottom]
expand=true
orientation=bottom
size=34

[Object main-menu]
object-type=menu
toplevel-id=bottom
position=0

[Object launcher-caja]
object-type=launcher
launcher-location=/usr/share/applications/caja-browser.desktop
toplevel-id=bottom
position=10

[Object launcher-chrome]
object-type=launcher
launcher-location=/usr/share/applications/google-chrome.desktop
toplevel-id=bottom
position=20

[Object launcher-writer]
object-type=launcher
launcher-location=/usr/share/applications/libreoffice-writer.desktop
toplevel-id=bottom
position=30

[Object launcher-vlc]
object-type=launcher
launcher-location=/usr/share/applications/vlc.desktop
toplevel-id=bottom
position=40

[Object window-list]
object-type=applet
applet-iid=WnckletFactory::WindowListApplet
toplevel-id=bottom
position=50

[Object notification-area]
object-type=applet
applet-iid=NotificationAreaAppletFactory::NotificationArea
toplevel-id=bottom
position=20
panel-right-stick=true

[Object clock-applet]
object-type=applet
applet-iid=ClockAppletFactory::ClockApplet
toplevel-id=bottom
position=10
panel-right-stick=true

[Object show-desktop]
object-type=applet
applet-iid=WnckletFactory::ShowDesktopApplet
toplevel-id=bottom
position=0
panel-right-stick=true
LAYOUT

cat > /usr/share/glib-2.0/schemas/98_laurzya-panel.gschema.override << 'OVERRIDE'
[org.mate.panel]
default-layout='laurzya'
OVERRIDE
glib-compile-schemas /usr/share/glib-2.0/schemas/

echo ">>> Barre MATE : une seule, en bas (menu, lanceurs, fenetres, notifications, horloge)."
LAURZYA_HOOK_FIN
chmod 755 "$HOOK"
sh -n "$HOOK"
echo ">>> Barre en bas : reglage mis a jour dans $HOOK"
command -v tmux >/dev/null || apt-get install -y tmux </dev/null >/dev/null
tmux kill-session -t barre 2>/dev/null || true
tmux new-session -d -s barre "cd '$DIR' && ./build.sh; echo; echo 'Appuie sur Entree pour fermer'; read x"
echo ""
echo ">>> Fabrication de l'ISO lancee en arriere-plan (30 a 90 minutes)."
echo "    Pour la regarder :   sudo tmux attach -t barre     (pour la quitter sans l'arreter : Ctrl+B puis D)"
echo "    L'ISO arrivera dans  /srv/laurzya-iso/output/"
