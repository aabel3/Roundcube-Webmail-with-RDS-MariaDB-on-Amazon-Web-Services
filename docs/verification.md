# Verification

Run `scripts/verify-roundcube.sh <hostname> <rds-endpoint> roundcube` for the automated version, or check by hand:

| # | Check | Command / action | Expected | Screenshot |
|---|---|---|---|---|
| 1 | Web directories | `mount \| grep home && ls -lad /var/www && ls -la /var/www/ /home/www/` | `/home` on its own volume; `html` and `roundcube` present | `01-directories.png` |
| 2 | HTTPS works | Browse to `https://email.<userid>.<domain>` | Test page loads over HTTPS | `02-https-site.png` |
| 3 | HTTP blocked | Browse to `http://email.<userid>.<domain>` | `ERR_CONNECTION_TIMED_OUT` | `03-http-blocked.png` |
| 4 | DB and grants | `SHOW CREATE DATABASE`, `SHOW CREATE USER`, `SHOW GRANTS` | DB exists; user has `ALL PRIVILEGES` on `roundcubemail.*` | `04-database-grants.png` |
| 5 | Installer checks | `/roundcube/installer/` step 1 | PHP version and required extensions OK | `05-installer-environment.png` |
| 6 | Installer DB/IMAP | step 2 | MySQL, `roundcubemail`, `roundcube`, `localhost:143`, auto_create_user ticked | `06-installer-database.png` |
| 7 | Error log | `date && tail /var/log/httpd/ssl_error_log` | Date shown, no new errors | `07-ssl-error-log.png` |
| 8 | Mail received | Log in to Roundcube | Test message visible in Inbox | `08-email-received.png` |
| 9 | Bonus | See the demo notes | Second test message received | `09-bonus.png` |

## Port 80 is closed on purpose

Because the EC2 security group does not allow port 80, the browser times out instead of showing a redirect or an error page. That timeout is the evidence that access is HTTPS only.
