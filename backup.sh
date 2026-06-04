#!/bin/bash
#
# ============================================================
# backup.sh – Einfaches rsync Backup Tool für Linux
# ============================================================
#
# Beschreibung:
#   Dieses Skript erstellt Dateisicherungen mit rsync.
#   Es unterstützt optionale Löschung von entfernten Dateien
#   (--delete) sowie strukturierte Logs mit Zeitstempeln.
#
# Funktionen:
#   - Backup von Verzeichnissen mit rsync
#   - Optionaler Delete-Modus (-d)
#   - Speicherplatzprüfung vor dem Backup
#   - Automatisches Logging mit Zeitstempel
#   - Log-Rotation (Löschen alter Logs >30 Tage)
#   - Schutz vor parallelen Backups (Locking)
#
# Aufruf:
#   backup.sh [-d] <SOURCE> <TARGET>
#
# Beispiele:
#   ./backup.sh /home/user /mnt/backup
#   ./backup.sh -d /home/user /mnt/backup
#
# Hinweis:
#   - SOURCE und TARGET müssen Verzeichnisse sein
#   - TARGET muss beschreibbar sein
#   - Bei -d werden gelöschte Dateien auch im Ziel entfernt
#
# Autor: Alexander Walther
# Version: 1.0
# Datum: 2026-06-03
#
# ============================================================


LOCKFILE="/tmp/backup.lock"
cleanup() {
    echo "Abbruch erkannt – räume Lockfile auf..."
    rm -f "$LOCKFILE"
    exit 1
}
trap cleanup SIGINT SIGTERM EXIT

DELETE_MODE=false

# ----------------------------
# Parameter prüfen
# ----------------------------

if [[ "$1" == "-d" ]]; then
    DELETE_MODE=true
    SOURCE="$2"
    TARGET="$3"
else
    SOURCE="$1"
    TARGET="$2"
fi

# ----------------------------
# Usage Check
# ----------------------------

if [[ -z "$SOURCE" || -z "$TARGET" ]]; then
    echo "Usage: $0 [-d] <SOURCE> <TARGET>"
    exit 1
fi

# ----------------------------
# Lockfile prüfen
# ----------------------------

if [[ -e "$LOCKFILE" ]]; then
    echo "FEHLER: Backup läuft bereits (Lockfile vorhanden: $LOCKFILE)"
    exit 1
fi

# Lock setzen
echo $$ > "$LOCKFILE"

# ----------------------------
# Logging Setup
# ----------------------------

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

LOGDIR="$SCRIPT_DIR/backup_logs"
if [[ ! -d "$LOGDIR" ]]; then
    mkdir -p "$LOGDIR"
fi

# Timestamp für eindeutige Logs
TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')

LOGFILE="$LOGDIR/backup_$TIMESTAMP.log"

# ----------------------------
# Alte Logs löschen (>30 Tage)
# ----------------------------

find "$LOGDIR" -name "*.log" -mtime +30 -delete

# ----------------------------
# Quelle prüfen
# ----------------------------

if [[ ! -d "$SOURCE" ]]; then
    echo "FEHLER: Quelle ist kein Verzeichnis: $SOURCE"
    exit 1
fi

if [[ ! -r "$SOURCE" ]]; then
    echo "FEHLER: Quelle ist nicht lesbar: $SOURCE"
    exit 1
fi

# ----------------------------
# Ziel prüfen
# ----------------------------

if [[ ! -d "$TARGET" ]]; then
    echo "FEHLER: Ziel ist kein Verzeichnis: $TARGET"
    exit 1
fi

if [[ ! -w "$TARGET" ]]; then
    echo "FEHLER: Ziel ist nicht beschreibbar: $TARGET"
    exit 1
fi

# ----------------------------
# Header schreiben
# ----------------------------

echo "========================================" | tee -a "$LOGFILE"
echo "Backup gestartet: $(date)" | tee -a "$LOGFILE"
echo "Quelle: $SOURCE" | tee -a "$LOGFILE"
echo "Ziel:   $TARGET" | tee -a "$LOGFILE"
echo "Delete Mode: $DELETE_MODE" | tee -a "$LOGFILE"
echo "Logfile: $LOGFILE" | tee -a "$LOGFILE"

# ----------------------------
# Speicherplatz prüfen
# ----------------------------

SOURCE_SIZE=$(du -sk "$SOURCE" | awk '{print $1}')
FREE_SPACE=$(df -Pk "$TARGET" | awk 'NR==2 {print $4}')

REQUIRED_SPACE=$(( SOURCE_SIZE + SOURCE_SIZE / 10 ))

echo "Quellgröße:           ${SOURCE_SIZE} KB" | tee -a "$LOGFILE"
echo "Freier Speicherplatz: ${FREE_SPACE} KB" | tee -a "$LOGFILE"
echo "Benötigt (inkl. 10% Reserve): ${REQUIRED_SPACE} KB" | tee -a "$LOGFILE"

if [[ $FREE_SPACE -lt $REQUIRED_SPACE ]]; then
    echo "FEHLER: Nicht genügend Speicherplatz vorhanden." | tee -a "$LOGFILE"
    exit 1
fi

echo "Speicherplatzprüfung erfolgreich"

RSYNC_OPTS="-avh"

if [[ "$DELETE_MODE" == true ]]; then
    RSYNC_OPTS="$RSYNC_OPTS --delete"
    echo "DELETE MODE aktiviert (--delete)"
else
    echo "DELETE MODE deaktiviert"
fi

echo "###################################" | tee -a "$LOGFILE"
echo | tee -a "$LOGFILE"
echo "Starte Backup..."

rsync $RSYNC_OPTS "$SOURCE" "$TARGET/" 2>&1 | tee -a "$LOGFILE"
STATUS=${PIPESTATUS[0]}

if [[ $STATUS -eq 0 ]]; then
    echo "Backup erfolgreich"
else
    echo "Backup fehlgeschlagen (Exit-Code: $STATUS)"
fi

# ----------------------------
# Lock entfernen
# ----------------------------

rm -f "$LOCKFILE"
