#!/bin/bash
# Laurzya Linux : une seule barre MATE, en bas (style Windows) + commande zya.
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
BIN="$DIR/config/includes.chroot/usr/local/bin"
mkdir -p "$BIN"
cat > "$BIN/laurzya" << 'LAURZYA_BIN_FIN'
#!/bin/bash
# laurzya - gestionnaire de paquets unique pour Laurzya Linux
# (raccourci : zya, ex. « zya update »)
# Usage :
#   laurzya update              -> met a jour le systeme (apt + flatpak)
#   laurzya install <app...>    -> installe (apt, sinon flathub), propose l'epinglage
#   laurzya remove <app...>     -> desinstalle (apt ou flatpak)
#   laurzya search <terme>      -> cherche dans apt et flathub

set -e

CMD="$1"
shift || true

find_desktop_file() {
    local pkg="$1"
    find /usr/share/applications ~/.local/share/applications \
         /var/lib/flatpak/exports/share/applications \
         ~/.local/share/flatpak/exports/share/applications \
         -iname "*${pkg}*.desktop" 2>/dev/null | head -n1
}

pin_app() {
    local desktop_full_path="$1"
    local desktop_name="$(basename "$desktop_full_path")"
    read -r -p "Épingler '${desktop_name}' dans le panneau ? [o/N] " reponse
    case "$reponse" in
        [oO]*)
            if [ ! -f "$desktop_full_path" ]; then
                echo "⚠️ Fichier .desktop introuvable, épinglage impossible."
                return
            fi
            obj_id="launcher-$(printf '%s' "${desktop_name%.desktop}" | tr -c 'a-zA-Z0-9' '-')"
            current=$(dconf read /org/mate/panel/general/object-id-list 2>/dev/null || echo "[]")
            if echo "$current" | grep -q "'${obj_id}'"; then
                echo "Déjà épinglé."
                return
            fi
            pos=$(($(dconf list /org/mate/panel/objects/ 2>/dev/null | grep -c '^launcher-') + 1))

            dconf write "/org/mate/panel/objects/${obj_id}/object-type" "'launcher'"
            dconf write "/org/mate/panel/objects/${obj_id}/toplevel-id" "'bottom'"
            dconf write "/org/mate/panel/objects/${obj_id}/launcher-location" "'${desktop_full_path}'"
            dconf write "/org/mate/panel/objects/${obj_id}/position" "${pos}"
            dconf write "/org/mate/panel/objects/${obj_id}/panel-right-stick" "false"

            if [ "$current" = "[]" ] || [ "$current" = "@as []" ]; then
                new_list="['${obj_id}']"
            else
                new_list=$(echo "$current" | sed "s/\]\$/, '${obj_id}']/")
            fi
            dconf write /org/mate/panel/general/object-id-list "$new_list"

            (mate-panel --replace >/dev/null 2>&1 &) ; disown 2>/dev/null || true
            echo "✅ ${desktop_name} épinglé dans le panneau."
            ;;
        *)
            echo "Ok, pas épinglé."
            ;;
    esac
}

case "$CMD" in
    update)
        echo "🔄 Mise à jour du système..."
        if command -v flatpak >/dev/null 2>&1; then
            flatpak update -y || true
        fi
        sudo apt update && sudo apt full-upgrade -y
        echo "✅ Système à jour."
        ;;

    install)
        if [ $# -eq 0 ]; then
            echo "Usage: laurzya install <nom_application>"
            echo "Exemple: laurzya install google chrome"
            exit 1
        fi
        # Tous les mots tapes sont fusionnes en UNE recherche (permet "google chrome",
        # "visual studio code", etc. au lieu d'etre lus comme plusieurs paquets separes)
        QUERY="$*"
        echo "📦 Recherche de '${QUERY}'..."

        # 1) Flathub EN PRIORITE (apps isolees, mises a jour independantes du
        #    systeme, coherent avec Debian stable comme base fixe)
        # Colonnes flatpak search: Nom \t Description \t ID application \t Version \t Branches \t Remotes
        flatpak_match=""
        flatpak_name=""
        if command -v flatpak >/dev/null 2>&1; then
            flatpak_line=$(flatpak search "$QUERY" 2>/dev/null | head -n1)
            flatpak_name=$(echo "$flatpak_line" | awk -F'\t' '{print $1}')
            flatpak_match=$(echo "$flatpak_line" | awk -F'\t' '{print $3}')
        fi

        # 2) apt en repli (correspondance exacte du nom, puis recherche sur le
        #    nom des paquets, puis recherche large nom+description)
        if apt-cache show "$QUERY" >/dev/null 2>&1; then
            apt_match="$QUERY"
        else
            apt_match=$(apt-cache search --names-only $QUERY 2>/dev/null \
                | awk '{print $1, length($1)}' | sort -k2 -n | head -n1 | awk '{print $1}')
            if [ -z "$apt_match" ]; then
                apt_match=$(apt-cache search $QUERY 2>/dev/null \
                    | awk '{print $1, length($1)}' | sort -k2 -n | head -n1 | awk '{print $1}')
            fi
        fi

        if [ -n "$flatpak_match" ]; then
            read -r -p "Installer '${flatpak_name}' (Flathub) ? [O/n] " rep
            case "$rep" in
                [nN]*)
                    if [ -n "$apt_match" ]; then
                        read -r -p "Installer '${apt_match}' (dépôt système) à la place ? [O/n] " rep2
                        case "$rep2" in
                            [nN]*) echo "Annulé." ; exit 0 ;;
                            *) sudo apt install -y "$apt_match" ;;
                        esac
                    else
                        echo "Annulé."; exit 0
                    fi
                    ;;
                *)
                    flatpak install -y flathub "$flatpak_match"
                    ;;
            esac
        elif [ -n "$apt_match" ]; then
            read -r -p "Installer '${apt_match}' (dépôt système) ? [O/n] " rep
            case "$rep" in
                [nN]*) echo "Annulé."; exit 0 ;;
                *) sudo apt install -y "$apt_match" ;;
            esac
        else
            echo "❌ Rien trouvé pour '${QUERY}' (ni apt, ni Flathub). Vérifie l'orthographe."
            exit 1
        fi

        desktop=$(find_desktop_file "$1")
        if [ -n "$desktop" ]; then
            pin_app "$desktop"
        fi
        ;;

    remove)
        if [ $# -eq 0 ]; then
            echo "Usage: laurzya remove <nom_application>"
            exit 1
        fi
        for pkg in "$@"; do
            sudo apt remove -y "$pkg" 2>/dev/null || flatpak uninstall -y "$pkg" 2>/dev/null || echo "❌ '${pkg}' non trouvé installé."
        done
        ;;

    search)
        if [ $# -eq 0 ]; then
            echo "Usage: laurzya search <terme>"
            exit 1
        fi
        if command -v flatpak >/dev/null 2>&1; then
            echo "--- Flathub ---"
            flatpak search "$*"
        fi
        echo "--- Dépôts système ---"
        apt-cache search "$*"
        ;;

    update-log)
        if [ -f /var/lib/laurzya/last-update-summary ]; then
            echo "Derniere mise a jour automatique :"
            cat /var/lib/laurzya/last-update-summary
        else
            echo "Aucune mise a jour automatique n'a encore eu lieu."
        fi
        echo ""
        echo "Journal detaille (20 dernieres lignes) :"
        tail -20 /var/log/laurzya-update.log 2>/dev/null || echo "Pas de journal pour le moment."
        ;;

    *)
        echo "Laurzya Linux - gestionnaire de paquets"
        echo "Raccourci : « zya » marche partout a la place de « laurzya » (ex. : zya update)"
        echo "Usage :"
        echo "  laurzya update"
        echo "  laurzya install <app>"
        echo "  laurzya remove <app>"
        echo "  laurzya search <terme>"
        echo "  laurzya update-log     (voir la derniere mise a jour automatique)"
        ;;
esac
LAURZYA_BIN_FIN
chmod 755 "$BIN/laurzya"
cat > "$BIN/zya" << 'LAURZYA_BIN_FIN'
#!/bin/sh
# zya : raccourci de la commande laurzya (ex. : zya update, zya install vlc)
exec /usr/local/bin/laurzya "$@"
LAURZYA_BIN_FIN
chmod 755 "$BIN/zya"
bash -n "$BIN/laurzya"
echo ">>> Commande zya ajoutee (zya update = laurzya update)"
command -v tmux >/dev/null || apt-get install -y tmux </dev/null >/dev/null
tmux kill-session -t barre 2>/dev/null || true
tmux new-session -d -s barre "cd '$DIR' && ./build.sh; echo; echo 'Appuie sur Entree pour fermer'; read x"
echo ""
echo ">>> Fabrication de l'ISO lancee en arriere-plan (30 a 90 minutes)."
echo "    Pour la regarder :   sudo tmux attach -t barre     (pour la quitter sans l'arreter : Ctrl+B puis D)"
echo "    L'ISO arrivera dans  /srv/laurzya-iso/output/"
