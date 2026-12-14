#!/bin/bash
##################################################
# create-roundcube-db.sh
# Creates the Roundcube database and user on an RDS MariaDB instance.
# Usage: ./create-roundcube-db.sh <rds-endpoint> <admin-user>
# Passwords are prompted for, never passed on the command line.
##################################################

if [ $# -ne 2 ]; then
    echo "Usage: $0 <rds-endpoint> <admin-user>"
    exit 1
fi

HOST="$1"
ADMIN="$2"
DB="roundcubemail"
DBUSER="roundcube"

# Ask for the Roundcube user's password without echoing it
read -r -s -p "New password for ${DBUSER}: " DBPASS
echo

# Run the SQL as the RDS admin; mysql prompts for the admin password (-p)
mysql -h "$HOST" -u "$ADMIN" -p <<SQL
CREATE DATABASE IF NOT EXISTS ${DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DBUSER}'@'%' IDENTIFIED BY '${DBPASS}';
GRANT ALL PRIVILEGES ON ${DB}.* TO '${DBUSER}'@'%';
FLUSH PRIVILEGES;
SQL

if [ $? -eq 0 ]; then
    echo "Database ${DB} and user ${DBUSER} are ready."
else
    echo "Something failed, see the error above."
    exit 1
fi
