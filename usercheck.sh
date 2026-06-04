#!/bin/bash

# ============================================================
# usercheck.sh - Linux User Inventory & Audit Tool
# ============================================================
#
# Beschreibung:
# Dieses Skript analysiert alle lokalen Benutzer eines Linux-
# Systems und gibt strukturierte Informationen aus, darunter:
#
# - Benutzername
# - UID / GID
# - Primäre und sekundäre Gruppen
# - Home-Verzeichnis
# - Login-Shell
# - sudo-Berechtigungen
#
# Zusätzlich erstellt das Skript ein Logfile pro Lauf und
# speichert die Ergebnisse zur späteren Auswertung.
#
# Funktionen:
# - Systemweite Benutzeranalyse (/etc/passwd)
# - Erkennung von normalen und System-Usern
# - Prüfung von sudo-Rechten
# - Strukturierte Terminal-Ausgabe
# - Logging mit Zeitstempel
# - automatische Log-Rotation (>30 Tage)
#
# Autor: <dein Name>
# Version: 1.0
# Datum: 2026-06-04
#
# ============================================================

# ----------------------------
# Logging Setup
# ----------------------------

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOGDIR="$SCRIPT_DIR/usercheck_logs"

if [[ ! -d "$LOGDIR" ]]; then
    mkdir -p "$LOGDIR"
fi

# Timestamp für eindeutige Logs
TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
LOGFILE="$LOGDIR/usercheck_$TIMESTAMP.log"

# ----------------------------
# Alte Logs löschen (>30 Tage)
# ----------------------------

find "$LOGDIR" -name "*.log" -mtime +30 -delete

# ----------------------------
# User Verarbeitung
# ----------------------------

process_user() {

    USER="$1"

    # ----------------------------
    # User Existenz prüfen
    # ----------------------------

    if ! id "$USER" &>/dev/null; then
        echo "FEHLER: Benutzer '$USER' existiert nicht."
        exit 1
    fi

    # ----------------------------
    # User Informationen
    # ----------------------------

    UID_VAL=$(id -u "$USER")
    GID_VAL=$(id -g "$USER")
    USER_GROUPS=$(id -nG "$USER")
    HOME_DIR=$(getent passwd "$USER" | cut -d: -f6)
    SHELL_BIN=$(getent passwd "$USER" | cut -d: -f7)

    # ----------------------------
    # Sudo Rechte prüfen
    # ----------------------------

    if [[ "$USER" == "root" ]]; then
        SUDO_ACCESS="NICHT ERFORDERLICH (root)"
    elif echo "$USER_GROUPS" | grep -qw sudo; then
        SUDO_ACCESS="JA"
    else
        SUDO_ACCESS="NEIN"
    fi

    # ----------------------------
    # Ausgabe
    # ----------------------------

    echo ""
    echo "========================================"
    echo "User Information"
    echo "========================================"
    echo "User:       $USER"
    echo "UID:        $UID_VAL"
    echo "GID:        $GID_VAL"
    echo "Groups:     $USER_GROUPS"
    echo "Home:       $HOME_DIR"
    echo "Shell:      $SHELL_BIN"
    echo "Sudo:       $SUDO_ACCESS"
    echo "========================================"

    # ----------------------------
    # Logging Output
    # ----------------------------

    {
        echo "========================================"
        echo "UserCheck Log"
        echo "Date:       $(date)"
        echo "User:       $USER"
        echo "UID:        $UID_VAL"
        echo "GID:        $GID_VAL"
        echo "Groups:     $USER_GROUPS"
        echo "Home:       $HOME_DIR"
        echo "Shell:      $SHELL_BIN"
        echo "Sudo:       $SUDO_ACCESS"
        echo "========================================"
        echo ""
    } >> "$LOGFILE"
}

# ----------------------------
# Hauptloop: alle User
# ----------------------------

while IFS=: read -r name _ uid _ _ _ _; do
    if [[ "$uid" -ge 1000 || "$uid" -eq 0 ]]; then
        process_user "$name"
    fi
done < /etc/passwd
