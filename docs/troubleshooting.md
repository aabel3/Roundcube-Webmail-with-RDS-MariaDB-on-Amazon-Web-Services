# Troubleshooting

## `AH01909: server certificate does NOT include an ID which matches the server name`

Seen repeatedly in `ssl_error_log` (screenshot 07). Apache fell back to the EC2 public hostname because the SSL virtual host has no `ServerName`. Add `ServerName email.<userid>.<domain>` to the `<VirtualHost *:443>` block and reload Apache. Use a certificate whose name matches, or expect a browser warning.

## `proxy_fcgi:error (70007) The timeout specified has expired`

Logged against a Roundcube request (screenshot 07, during login). PHP-FPM did not answer in time. Check `systemctl status php-fpm`, that the socket path in `SetHandler` matches the PHP-FPM pool, and whether the IMAP server (`localhost:143`) is responding, since login waits on it.

## The test page shows "Hello" but no date

That means PHP is not being executed. Make sure PHP-FPM is running and the `<FilesMatch \.php$>` handler is in the virtual host.

## Roundcube installer shows NOT AVAILABLE for LDAP, GD, Imagick

These are optional. Install `php-ldap`, `php-gd` or `php-pecl-imagick` only if you need the features.

## Cannot connect to the database from the installer

- RDS security group must allow 3306 from the EC2 security group.
- Use the full RDS endpoint as the server name.
- The user must exist as `'roundcube'@'%'`, not only `@localhost`.
- Confirm with `mysql -h <rds-endpoint> -u roundcube -p roundcubemail`.

## Blank page or 500 error after the installer

Check `/var/log/httpd/ssl_error_log` and Roundcube's `logs/errors.log`. With SELinux enabled, `temp/` and `logs/` need the `httpd_sys_rw_content_t` context.

## Site only works under `/roundcube/`

The document root still serves the test page. If your task needs the root URL to open Roundcube, set `DocumentRoot` to `/var/www/roundcube` or add a redirect from `/` to `/roundcube/`.
