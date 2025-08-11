```markdown
# 🔐 Backup Script with Logging & Remote Transfer

A simple, configurable **Bash backup tool** that creates a compressed local backup and transfers it to a remote server via `rsync`.  
Features detailed logging, color-coded terminal output, and a clean separation of configuration from logic.

---

## ✨ Features

- 📦 **Full or incremental backups** (set in `backup.conf`).
- 💾 **Local archiving** before transfer for safer backups.
- 🌍 **Automatic remote directory creation** on the destination server.
- 📜 **Detailed logs** for every run.
- 🎨 **Color-coded output** for readability.
- ⚙ **All settings stored in `backup.conf`** — no need to modify the script.

---

## ⚙️ Setup

### 1️⃣ Clone the repository
```bash
git clone https://github.com/yourusername/backup.git
cd backup
````

### 2️⃣ Copy and edit the config file

```bash
cp config/backup.conf.example config/backup.conf
nano config/backup.conf
```

**Example:**

```bash
# Remote server info
remote_user="username"
remote_ip="192.168.1.100"
remote_target="/home/username/backup"

# Backup details
backup_type="full"
local_target_name="/etc"
local_target_directory="etc"
local_path="$HOME/.backups"

# Colors
RED="\033[0;31m"
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
BLUE="\033[0;34m"
NC="\033[0m"
```

### 3️⃣ Make the script executable

```bash
chmod +x backup.sh
```


---

## 🚀 Usage

Run the script:

```bash
./backup.sh
```

The script will:

1. Create the logs directory if missing.
2. Generate a `.tar.gz` archive of your target folder.
3. Check if the remote server is reachable.
4. Ensure the remote backup directory exists.
5. Transfer the backup using `rsync`.
6. Store logs in the `logs/` directory.

---

## 📜 Logs

* All logs are stored in the `logs/` directory.
* Filenames follow the format:

  ```
  backup_YY-MM-DD_atHH-MM.log
  ```

---

## 📋 Requirements

* `bash`
* `tar`
* `rsync`
* `ssh`
* SSH key-based authentication for passwordless transfer (recommended).

---

## 📜 License

This project is licensed under the MIT License.


