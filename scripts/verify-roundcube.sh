#!/bin/bash
##################################################
# verify-roundcube.sh
# Checks the Roundcube + RDS setup.
# Usage: ./verify-roundcube.sh <hostname> <rds-endpoint> <db-user>
# The DB password is prompted for.
##################################################

if [ $# -ne 3 ]; then
    echo "Usage: $0 <hostname> <rds-endpoint> <db-user>"
    exit 1
fi

HOST="$1"
RDS="$2"
DBUSER="$3"
ROOT="/var/www/roundcube"
PASS=0
FAIL=0

check() {
    # check "description" command...
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "[ OK ] $desc"; PASS=$((PASS+1))
    else
        echo "[FAIL] $desc"; FAIL=$((FAIL+1))
    fi
}

echo "##################################################"
echo "# Roundcube + RDS verification"
echo "##################################################"

echo; echo "1. HTTPS only"
check "HTTPS answers on /roundcube/" curl -sk -o /dev/null -f --max-time 10 "https://${HOST}/roundcube/"
check "Plain HTTP (port 80) is blocked" bash -c "! curl -s -o /dev/null --max-time 5 http://${HOST}/"

echo; echo "2. Database"
read -r -s -p "Password for ${DBUSER}: " DBPASS; echo
check "Login to RDS as ${DBUSER}" mysql -h "$RDS" -u "$DBUSER" -p"$DBPASS" -e "SELECT 1"
check "Roundcube tables exist" bash -c "mysql -h '$RDS' -u '$DBUSER' -p'$DBPASS' roundcubemail -e 'SHOW TABLES' | grep -q users"

echo; echo "3. Files"
check "Roundcube directory exists" test -d "$ROOT"
check "config.inc.php exists" test -f "$ROOT/config/config.inc.php"
check "temp/ writable by apache" sudo -u apache test -w "$ROOT/temp"
check "logs/ writable by apache" sudo -u apache test -w "$ROOT/logs"
check "Installer directory removed" test ! -d "$ROOT/installer"

echo; echo "Result: ${PASS} passed, ${FAIL} failed"
[ "$FAIL" -eq 0 ]
