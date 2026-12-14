# Setup Guide

Placeholders used below: `<userid>`, `<domain>`, `<rds-endpoint>`, `<strong-password>`.

## Part 1: AWS networking

1. **EC2 instance (`email`)**: a CentOS/RHEL-family instance with Postfix and Dovecot already running (IMAP on port 143).
2. **EC2 security group**: allow **443** from anywhere and **22** from your own IP only. Do **not** open port 80.
3. **RDS MariaDB instance**: create it in the same VPC, note the admin user and endpoint.
4. **RDS security group**: allow **3306** with the EC2 instance's security group as the source (not a CIDR range).

## Part 2: Create the database and user

On the EC2 instance, with the `mysql` client installed:

```bash
./scripts/create-roundcube-db.sh <rds-endpoint> <admin-user>
```

This creates database `roundcubemail` (utf8mb4 / utf8mb4_unicode_ci) and user `roundcube`@`%` with `ALL PRIVILEGES` on that database only. Check it afterwards:

```sql
SHOW CREATE DATABASE roundcubemail;
SHOW GRANTS FOR 'roundcube'@'%';
```

Tip: run `mysql -u <admin-user> -p -h <rds-endpoint>` and type the password at the prompt rather than after `-p`, so it never lands in shell history or a screenshot.

## Part 3: Web server and PHP

```bash
sudo dnf install httpd mod_ssl php-fpm php-mysqlnd php-xml php-mbstring php-intl php-json php-pdo
sudo systemctl enable --now httpd php-fpm
```

Test PHP with a one-line page in the document root that prints the date. The Apache SSL virtual host is in [`configs/apache-ssl-roundcube.conf.example`](../configs/apache-ssl-roundcube.conf.example). Set `ServerName` to your site name.

## Part 4: Install Roundcube

```bash
sudo ./scripts/install-roundcube.sh <version>
```

Use the **Complete** package from <https://roundcube.net/download/>. The script puts it in `/var/www/roundcube`.

## Part 5: Run the web installer

Open `https://email.<userid>.<domain>/roundcube/installer/` and:

1. **Check environment**: everything required must show OK (LDAP, GD, Imagick are optional).
2. **Create config**:
   - Database type `MySQL`, server `<rds-endpoint>`, name `roundcubemail`, user `roundcube`, password `<strong-password>`
   - IMAP host `localhost:143`
   - Tick **auto_create_user**
3. Save the generated `config.inc.php` into `/var/www/roundcube/config/`.
4. **Test config**: use the DB, SMTP and IMAP tests, then initialise the database.

See [`configs/config.inc.php.example`](../configs/config.inc.php.example).

## Part 6: Lock it down

```bash
sudo rm -rf /var/www/roundcube/installer
```

Roundcube's own INSTALL notes say to remove the installer directory once the config is created and tested.

## Part 7: Test

Send a message to the Linux user (for example from the command line or another mail client), log in to Roundcube with that username and its password, and confirm the message appears in the Inbox. Then run [`scripts/verify-roundcube.sh`](../scripts/verify-roundcube.sh).
