# 🧰 Admin Toolkit (Linux Bash Automation)

![Status](https://img.shields.io/badge/status-active-brightgreen)
![Version](https://img.shields.io/badge/version-1.0-blue)
![Linux](https://img.shields.io/badge/platform-linux-lightgrey)

Ein kleines, aber leistungsfähiges Bash-Toolkit für Linux-Systemadministration.

Es enthält Werkzeuge zur **Backup-Automatisierung** und **User-Systemanalyse**.

---

# 📌 Features

## 💾 backup.sh

- Rsync-basiertes Backup-System
- Optionaler Delete-Modus (`-d`)
- Dry-Run Unterstützung
- Validierung von Quelle & Ziel
- Logging mit Zeitstempel
- Automatische Log-Rotation (>30 Tage)
- Lockfile-Schutz gegen Parallel-Backups

---

## 👤 usercheck.sh

- Systemweite Benutzeranalyse
- UID / GID / Gruppen
- Home-Verzeichnis & Shell
- sudo-Rechte-Erkennung
- Unterscheidung System- vs. Normaluser
- Logging pro Lauf
- Log-Rotation (>30 Tage)

---

# ⚙️ Installation

```bash
git clone https://github.com/<dein-user>/admin-toolkit.git
cd admin-toolkit
chmod +x *.sh

---

# 🚀 Nutzung

## 💾 Backup Tool
./backup.sh /home/user /media/backup

Mit Delete-Modus:
./backup.sh -d /home/user /media/backup

## 👤 User Check Tool
./usercheck.sh

📊 Beispielausgabe (usercheck.sh)

========================================
User Information
========================================
User:   unknown
UID:    1000
GID:    1000
Groups: sudo users lpadmin ...
Home:   /home/unknown
Shell:  /bin/bash
Sudo:   NEIN
========================================

---

# 🧠 Ziel des Projekts

Dieses Projekt dient als:

Lernprojekt für Bash Scripting
Einstieg in Linux Administration
Beispiel für Automatisierung im Terminal
Grundlage für zukünftige Admin-Tools

## 📁 Projektstruktur
admin-toolkit/
- backup.sh
- usercheck.sh
- README.md
- LICENSE
- .gitignore
- backup_logs/
- usercheck_logs/

---

# 📜 Lizenz

MIT License © 2026 <dein Name>
