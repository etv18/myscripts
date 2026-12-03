#!/bin/bash

DATE=$(date +%Y-%m-%d_%H-%M-%S)
MY_BACKUP_NAME="be_aware_backup_$DATE.sql.gz"
ALICE_BACKUP_NAME="alice_be_aware_backup_$DATE.sql.gz"
REMOTE="gdrive:mysql-backups"
# ===============================================
# CREATE BACKUPS AND UPLOAD THEM

# My db backup
/usr/bin/mysqldump \
	--databases be_aware \
	--single-transaction \
	--quick \
	--no-tablespaces \
	--set-gtid-purged=OFF \
| /bin/gzip \
| /usr/bin/rclone rcat $REMOTE/$MY_BACKUP_NAME


# Alice db backup
/usr/bin/mysqldump \
	--databases alice_be_aware \
	--single-transaction \
	--quick \
	--no-tablespaces \
	--set-gtid-purged=OFF \
| /bin/gzip \
| /usr/bin/rclone rcat $REMOTE/$ALICE_BACKUP_NAME

#==================================================

# Delete backups older than 2 days
/usr/bin/rclone delete $REMOTE --min-age 2d

# (Optional) Remove empty folders
/usr/bin/rclone rmdirs $REMOTE

echo "==========================================================================="
echo " Backup completed: $MY_BACKUP_NAME"
echo " Backup completed: $ALICE_BACKUP_NAME"
echo "==========================================================================="

