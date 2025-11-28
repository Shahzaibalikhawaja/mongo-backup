#!/usr/bin/env bash

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || { echo "Cannot cd to script directory"; exit 1; }

# Load environment variables from .env file
if [ -f .env ]; then
  export $(grep -v '^#' .env | xargs)
else
  echo "Error: .env file not found in $SCRIPT_DIR"
  echo "Please create a .env file with MONGO_URI_BACKUP variable"
  exit 1
fi

# Check if MONGO_URI_BACKUP is set
if [ -z "$MONGO_URI_BACKUP" ]; then
  echo "Error: MONGO_URI_BACKUP not found in .env file"
  exit 1
fi

# Check if DATABASES is set
if [ -z "$DATABASES" ]; then
  echo "Error: DATABASES not found in .env file"
  exit 1
fi

# Convert space-separated DATABASES string to array
read -ra DBS <<< "$DATABASES"

# Use restore_this folder in the same directory as the script
BACKUP_DIR="restore_this"
mkdir -p "$BACKUP_DIR"

# Clear existing backups in restore_this (optional - remove if you want to keep old backups)
# rm -rf "$BACKUP_DIR"/*

for DB in "${DBS[@]}"; do
  echo "Dumping $DB..."
  mongodump \
    --uri="$MONGO_URI_BACKUP" \
    --db="$DB" \
    --gzip \
    --out="$BACKUP_DIR/$DB"
done

echo "All done! Backups in $SCRIPT_DIR/$BACKUP_DIR"
