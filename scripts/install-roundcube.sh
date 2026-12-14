#!/bin/bash
##################################################
# install-roundcube.sh
# Downloads the Roundcube "Complete" package and unpacks it to /var/www/roundcube.
# Usage: sudo ./install-roundcube.sh <version>   e.g. 1.6.17
# Check https://roundcube.net/download/ for the current version.
##################################################

if [ $# -ne 1 ]; then
    echo "Usage: $0 <version>"
    exit 1
fi

VERSION="$1"
URL="https://github.com/roundcube/roundcubemail/releases/download/${VERSION}/roundcubemail-${VERSION}-complete.tar.gz"
DEST="/var/www/roundcube"
TMP=$(mktemp -d)

# Download the Complete package (includes the vendor/ dependencies)
curl -fL -o "${TMP}/roundcube.tar.gz" "$URL" || { echo "Download failed: $URL"; exit 1; }

# Unpack and move into place
tar -xzf "${TMP}/roundcube.tar.gz" -C "$TMP"
mkdir -p "$DEST"
cp -a "${TMP}/roundcubemail-${VERSION}/." "$DEST/"

# Only temp/ and logs/ need to be writable by the web server
chown -R apache:apache "$DEST/temp" "$DEST/logs"

# Allow Apache to write there under SELinux
chcon -R -t httpd_sys_rw_content_t "$DEST/temp" "$DEST/logs" 2>/dev/null

rm -rf "$TMP"
echo "Roundcube ${VERSION} installed to ${DEST}"
echo "Next: browse to https://<your-host>/roundcube/installer/"
