#!/usr/bin/env bash

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || { echo "Cannot cd to script directory"; exit 1; }

# Load environment variables from .env file
if [ -f .env ]; then
  export $(grep -v '^#' .env | xargs)
else
  echo "Error: .env file not found in $SCRIPT_DIR"
  echo "Please create a .env file with MONGO_URI_RESTORE variable"
  exit 1
fi

# Check if MONGO_URI_RESTORE is set
if [ -z "$MONGO_URI_RESTORE" ]; then
  echo "Error: MONGO_URI_RESTORE not found in .env file"
  exit 1
fi

# Check if DATABASES is set
if [ -z "$DATABASES" ]; then
  echo "Error: DATABASES not found in .env file"
  exit 1
fi

# Check if DROP_ON_RESTORE is set, default to false if not
if [ -z "$DROP_ON_RESTORE" ]; then
  DROP_ON_RESTORE="false"
fi

# Convert space-separated DATABASES string to array
read -ra DBS <<< "$DATABASES"

# Use restore_this folder in the same directory as the script
BACKUP_DIR="restore_this"

# Check if restore_this directory exists
if [ ! -d "$BACKUP_DIR" ]; then
  echo "Error: 'restore_this' directory not found in $SCRIPT_DIR"
  echo "Please create a 'restore_this' folder and place your backup inside it"
  exit 1
fi

for DB in "${DBS[@]}"; do
  # Look for database in the backup
  DB_DIR="$BACKUP_DIR/$DB"
  
  # Handle nested structure (e.g., sauced/sauced/)
  ACTUAL_BACKUP_PATH="$DB_DIR"
  if [ -d "$DB_DIR/$DB" ]; then
    ACTUAL_BACKUP_PATH="$DB_DIR/$DB"
  fi
  
  # Check if database backup exists
  if [ ! -d "$ACTUAL_BACKUP_PATH" ]; then
    echo "Error: '$DB' database backup not found in $BACKUP_DIR"
    echo "Expected path: $ACTUAL_BACKUP_PATH"
    continue
  fi
  
  echo "Restoring $DB..."
  echo "From: $ACTUAL_BACKUP_PATH"
  
  # Set restore mode message
  if [ "$DROP_ON_RESTORE" = "true" ]; then
    echo "Mode: Drop and replace (--drop enabled)"
    mongorestore \
      --uri="$MONGO_URI_RESTORE" \
      --db="$DB" \
      --gzip \
      --drop \
      --dir="$ACTUAL_BACKUP_PATH"
  else
    echo "Mode: Merge with existing data (--drop disabled)"
    mongorestore \
      --uri="$MONGO_URI_RESTORE" \
      --db="$DB" \
      --gzip \
      --dir="$ACTUAL_BACKUP_PATH"
  fi
  
  if [ $? -eq 0 ]; then
    echo "✓ Successfully restored $DB"
  else
    echo "✗ Failed to restore $DB"
    exit 1
  fi
done

echo "All done! Restored from $SCRIPT_DIR/$BACKUP_DIR"

