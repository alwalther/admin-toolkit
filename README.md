# 🛠️ Linux Admin Toolkit

Ein einfaches, aber erweiterbares Linux-Toolkit für Systemadministration und Backups.

Dieses Projekt enthält Shell-Skripte zur Automatisierung typischer Admin-Aufgaben, insbesondere Dateisicherungen mit `rsync`.

---

## 📦 Inhalt

- `backup.sh` – rsync-basiertes Backup-Skript mit Logging, Prüfungen und optionalem Delete-Modus

---

## 🚀 Features

### backup.sh

- 📁 Backup von Verzeichnissen mit `rsync`
- 🧩 Optionaler Spiegelmodus (`-d`)
- 🧪 Speicherplatzprüfung vor dem Backup
- ⚠️ Validierung von SOURCE und TARGET
- 🧠 verständliche Fehlermeldungen
- 📝 Automatisches Logging mit Zeitstempel
- 📂 Log-Rotation (älter als 30 Tage wird gelöscht)
- 🔒 Schutz vor parallelen Backups (Lockfile)

---

## 🧾 Nutzung

### Grundsyntax

```bash
./backup.sh [-d] <SOURCE> <TARGET>
