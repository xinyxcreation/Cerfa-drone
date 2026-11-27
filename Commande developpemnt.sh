#!/usr/bin/env bash

# ------------------------------------------------------------
# DOUBLE-CLIC
# ------------------------------------------------------------

if [[ ! -t 0 && -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then

    if command -v konsole >/dev/null 2>&1; then
        exec konsole --hold -e bash "$0"
    elif command -v kgx >/dev/null 2>&1; then
        exec kgx -- bash "$0"
    elif command -v gnome-terminal >/dev/null 2>&1; then
        exec gnome-terminal -- bash "$0"
    elif command -v xterm >/dev/null 2>&1; then
        exec xterm -hold -e bash "$0"
    else
        echo
        echo "❌ Aucun terminal graphique trouvé."
        echo
        exit 1
    fi
fi


# ============================================================
# DEV MANAGER
# ============================================================

while true; do

    clear

    echo
    echo "╔══════════════════════════════════════════════════════════╗"
    echo "║                    DEV MANAGER                          ║"
    echo "╠══════════════════════════════════════════════════════════╣"
    echo "║                                                          ║"
    echo "║  [1] 🚀 Tunnel MariaDB 3307                             ║"
    echo "║  [2] 🟢 Backend                                          ║"
    echo "║  [3] 🌐 Frontend                                         ║"
    echo "║                                                          ║"
    echo "║  [4] 🗄️  MariaDB 3306                                   ║"
    echo "║  [5] 🔐 SSH OVH                                          ║"
    echo "║  [6] 🔐 SSH PWA                                          ║"
    echo "║                                                          ║"
    echo "║  [0] ❌ Quitter                                           ║"
    echo "║                                                          ║"
    echo "╚══════════════════════════════════════════════════════════╝"
    echo

    read -rp "Choix : " choix

    case "$choix" in

        1)
            clear
            echo
            echo "╔══════════════════════════════════════════════════════════╗"
            echo "║                 TUNNEL MARIADB 3307                     ║"
            echo "╚══════════════════════════════════════════════════════════╝"
            echo
            echo "📋 Commande à copier dans un nouvel onglet :"
            echo
            echo "mariadb -h127.0.0.1 -P3307 -uadmin -p"
            echo
            read -rp "Entrée pour revenir au menu..."
            ;;

        2)
            clear
            echo
            echo "╔══════════════════════════════════════════════════════════╗"
            echo "║                       BACKEND                            ║"
            echo "╚══════════════════════════════════════════════════════════╝"
            echo

            echo "🚀 LANCER"
            echo
            echo "cd ~/GitHub/Cerfa-drone/backend && npm run start"
            echo

            echo "♻️  RELANCER"
            echo
            echo "r dans le terminal en cours"
            echo

            echo "🔄 REDÉMARRER"
            echo
            echo "R dans le terminal en cours"
            echo



            echo "──────────────────────────────────────────────────────────"
            echo
            echo "📁 Dossier : ~/GitHub/Cerfa-drone/backend"
            echo
            read -rp "Entrée pour revenir au menu..."
            ;;

        3)
            clear
            echo
            echo "╔══════════════════════════════════════════════════════════╗"
            echo "║                      FRONTEND                            ║"
            echo "╚══════════════════════════════════════════════════════════╝"
            echo
            echo "📋 Commande à copier dans un nouvel onglet :"
            echo
            echo "cd ~/GitHub/Cerfa-drone/frontend && flutter run -d chrome"
            echo
            read -rp "Entrée pour revenir au menu..."
            ;;

        4)
            clear
            echo
            echo "╔══════════════════════════════════════════════════════════╗"
            echo "║                    MARIADB 3306                          ║"
            echo "╚══════════════════════════════════════════════════════════╝"
            echo
            echo "📋 Commande à copier :"
            echo
            echo "mariadb -h127.0.0.1 -P3306 -uadmin -p"
            echo
            read -rp "Entrée pour revenir au menu..."
            ;;

        5)
            clear
            echo
            echo "╔══════════════════════════════════════════════════════════╗"
            echo "║                       SSH OVH                            ║"
            echo "╚══════════════════════════════════════════════════════════╝"
            echo
            echo "📋 Commande à copier :"
            echo
            echo "ssh ovh"
            echo
            read -rp "Entrée pour revenir au menu..."
            ;;

        6)
            clear
            echo
            echo "╔══════════════════════════════════════════════════════════╗"
            echo "║                       SSH PWA                            ║"
            echo "╚══════════════════════════════════════════════════════════╝"
            echo
            echo "📋 Commande à copier :"
            echo
            echo "ssh pwa"
            echo
            read -rp "Entrée pour revenir au menu..."
            ;;

        0)
            clear
            exit 0
            ;;

        *)
            echo
            echo "❌ Choix invalide."
            sleep 1
            ;;

    esac

done
