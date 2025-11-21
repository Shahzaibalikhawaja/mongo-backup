# MongoDB Backup & Restore Scripts

A simple and secure bash script solution for backing up MongoDB databases from production and restoring them to test environments. All sensitive credentials are stored in `.env` files for safe version control.

## Features

- 🔒 **Secure**: All credentials stored in `.env` (gitignored)
- 🔄 **Dual Environment**: Separate connection strings for production (backup) and test (restore)
- 📦 **Multiple Databases**: Backup/restore multiple databases in one command
- 🗑️ **Flexible Restore**: Toggle between drop-and-replace or merge modes
- 🗜️ **Compressed**: Automatic gzip compression for smaller backup files
- ✅ **Error Handling**: Clear error messages and validation

## Prerequisites

Before using these scripts, you need to install the **MongoDB Database Tools** which include `mongodump` and `mongorestore`.

### Installation

**macOS (using Homebrew):**
```bash
brew tap mongodb/brew
brew install mongodb-database-tools
```

**Linux (Ubuntu/Debian):**
```bash
wget https://fastdl.mongodb.org/tools/db/mongodb-database-tools-ubuntu2004-x86_64-100.12.0.tgz
tar -xzf mongodb-database-tools-*.tgz
sudo cp mongodb-database-tools-*/bin/* /usr/local/bin/
```

**Linux (RHEL/CentOS):**
```bash
wget https://fastdl.mongodb.org/tools/db/mongodb-database-tools-rhel70-x86_64-100.12.0.tgz
tar -xzf mongodb-database-tools-*.tgz
sudo cp mongodb-database-tools-*/bin/* /usr/local/bin/
```

**Windows:**
Download and extract from [MongoDB Database Tools](https://www.mongodb.com/try/download/database-tools)

### Verify Installation

Check that both tools are installed:
```bash
mongodump --version
mongorestore --version
```

You should see version information for both commands.

## Setup

1. **Clone or download this repository**

2. **Install Node.js dependencies** (for dotenv package):
   ```bash
   npm install
   ```

3. **Create your `.env` file**:
   ```bash
   cp .env.example .env
   ```

4. **Configure your `.env` file** with your MongoDB connection strings:
   ```bash
   # Production database (for backups)
   MONGO_URI_BACKUP="mongodb+srv://[username]:[password]@[cluster].mongodb.net"

   # Test database (for restores)
   MONGO_URI_RESTORE="mongodb+srv://[username]:[password]@[cluster].mongodb.net"

   # Database names to backup/restore (space-separated)
   DATABASES="sauced DQS"

   # Drop existing collections before restore (true/false)
   # true = drop and replace, false = merge with existing data
   DROP_ON_RESTORE="true"
   ```
   
   See `.env.example` for the exact format.

## Configuration

### Environment Variables

| Variable | Description | Format |
|----------|-------------|--------|
| `MONGO_URI_BACKUP` | Production MongoDB connection string (where backups are taken from) | `mongodb+srv://[username]:[password]@[cluster].mongodb.net` |
| `MONGO_URI_RESTORE` | Test MongoDB connection string (where backups are restored to) | `mongodb+srv://[username]:[password]@[cluster].mongodb.net` |
| `DATABASES` | Space-separated list of database names to backup/restore | `"sauced DQS otherdb"` |
| `DROP_ON_RESTORE` | Boolean toggle for restore behavior | `"true"` or `"false"` |

### DROP_ON_RESTORE Options

- **`"true"`**: Drops existing collections before restoring (clean restore, replaces all data)
- **`"false"`**: Merges backup data with existing data (preserves existing records)

## Usage

### Making a Backup

Run the backup script to create a backup from your production database:

```bash
./backup-mongo-testdb.sh
```

This will:
1. Connect to your production database (`MONGO_URI_BACKUP`)
2. Dump all databases listed in `DATABASES`
3. Save compressed backups to `restore_this/` folder

**Output:**
```
Dumping sauced...
Dumping DQS...
All done! Backups in /path/to/backup-test/restore_this
```

### Restoring a Backup

Run the restore script to restore backups to your test database:

```bash
./restore-mongo-testdb.sh
```

This will:
1. Look for backups in `restore_this/` folder
2. Connect to your test database (`MONGO_URI_RESTORE`)
3. Restore all databases listed in `DATABASES`
4. Use `--drop` if `DROP_ON_RESTORE="true"`, otherwise merge

**Output:**
```
Restoring sauced...
From: restore_this/sauced/sauced
Mode: Drop and replace (--drop enabled)
✓ Successfully restored sauced
All done! Restored from /path/to/backup-test/restore_this
```

## Workflow Example

1. **Backup production data:**
   ```bash
   ./backup-mongo-testdb.sh
   ```

2. **Restore to test environment:**
   ```bash
   ./restore-mongo-testdb.sh
   ```

3. **Test your changes safely** on the test database without affecting production

## File Structure

```
backup-test/
├── backup-mongo-testdb.sh    # Backup script (production → local)
├── restore-mongo-testdb.sh   # Restore script (local → test)
├── .env                       # Your credentials (gitignored)
├── .env.example               # Template for .env
├── .gitignore                 # Excludes .env and restore_this/
├── restore_this/              # Backup storage folder (gitignored)
│   └── sauced/                # Database backup folder
│       └── sauced/            # Nested structure (collections)
│           ├── users.bson.gz
│           ├── users.metadata.json.gz
│           └── ...
├── package.json
└── README.md
```

## How It Works

### Backup Process
1. Script reads `.env` file for configuration
2. Connects to production MongoDB (`MONGO_URI_BACKUP`)
3. Uses `mongodump` to export each database in `DATABASES`
4. Compresses backups with gzip
5. Saves to `restore_this/` folder

### Restore Process
1. Script reads `.env` file for configuration
2. Looks for backups in `restore_this/` folder
3. Connects to test MongoDB (`MONGO_URI_RESTORE`)
4. Uses `mongorestore` to import each database
5. Applies `--drop` flag if `DROP_ON_RESTORE="true"`
6. Restores all collections and indexes

## Security Notes

- ✅ `.env` file is gitignored - never commit credentials
- ✅ `restore_this/` folder is gitignored - backups stay local
- ✅ Use `.env.example` as a template for others
- ⚠️ Keep your `.env` file secure and never share it publicly

## Troubleshooting

### "mongodump: command not found"
Install MongoDB Database Tools (see Prerequisites section).

### ".env file not found"
Make sure you've created a `.env` file from `.env.example` in the script directory.

### "Error: MONGO_URI_BACKUP not found in .env file"
Check that your `.env` file has the correct variable names and no typos.

### "Error: 'sauced' database backup not found"
Make sure you've run the backup script first, or that the backup files exist in `restore_this/` folder.

### Restore fails on empty database
The script handles empty databases automatically. If `DROP_ON_RESTORE="true"` fails, it will try without `--drop`.

## License

ISC

