# Roundcube Webmail with RDS MariaDB on AWS

![Platform](https://img.shields.io/badge/Platform-AWS-orange) ![Compute](https://img.shields.io/badge/Compute-EC2%20%2B%20Apache%20%2B%20PHP--FPM-blue) ![Database](https://img.shields.io/badge/Database-RDS%20MariaDB-green)

Install the Roundcube webmail client on an **Amazon Web Services (AWS)** EC2 instance, served over HTTPS only, with its data stored in an Amazon RDS MariaDB database instead of on the web server.

**Last updated:** December 14, 2026

---

## 📚 Project Objectives

- Run Apache with HTTPS only and PHP through PHP-FPM
- Create a MariaDB database and a least-privilege user on RDS
- Install Roundcube (Complete package) and configure it with the web installer
- Connect Roundcube to the local IMAP server and read received mail
- Restrict access with security groups (443 open, 80 closed, 3306 only from the web server)

---

## 🗺️ Network Topology

![Topology](docs/images/topology.svg)

See [docs/topology.md](docs/topology.md) for the traffic flow and security group rules.

---

## 📂 Repository Layout

```
.
├── README.md
├── configs/        Example Apache vhost and Roundcube config (placeholders only)
├── demo/           Demo walkthrough
├── docs/           setup, topology, verification, troubleshooting, images/
├── screenshots/    Redacted evidence screenshots
└── scripts/        create-roundcube-db.sh, install-roundcube.sh, verify-roundcube.sh
```

---

## 🧰 Requirements

- AWS account with permission to create EC2 and RDS resources
- EC2 instance (CentOS/RHEL family) with Postfix and Dovecot already working
- RDS MariaDB instance in the same VPC
- A DNS name such as `email.<userid>.<domain>` and a TLS certificate for it
- Packages: `httpd`, `mod_ssl`, `php-fpm`, `php-mysqlnd` and the PHP extensions Roundcube lists in its installer

---

## ⚙️ Setup

Full steps are in [docs/setup.md](docs/setup.md). In short:

```bash
# 1. Create the database and user on RDS (prompts for passwords)
./scripts/create-roundcube-db.sh <rds-endpoint> <admin-user>

# 2. Install the Roundcube Complete package
sudo ./scripts/install-roundcube.sh <version>

# 3. Browse to https://email.<userid>.<domain>/roundcube/installer/ and fill in the form
# 4. Remove the installer when done
sudo rm -rf /var/www/roundcube/installer
```

---

## 🖥️ Configuration

| Setting | Value |
|---|---|
| Database type | MySQL (MariaDB 11.4 on RDS) |
| Database name | `roundcubemail` (utf8mb4 / utf8mb4_unicode_ci) |
| Database user | `roundcube`@`%` with `ALL PRIVILEGES` on `roundcubemail.*` |
| IMAP host | `localhost:143` |
| auto_create_user | enabled |
| Access | HTTPS (443) only |

Examples: [configs/apache-ssl-roundcube.conf.example](configs/apache-ssl-roundcube.conf.example), [configs/config.inc.php.example](configs/config.inc.php.example).

---

## ✅ Usage & Verification

```bash
./scripts/verify-roundcube.sh <hostname> <rds-endpoint> roundcube
```

The script checks HTTPS, that port 80 is blocked, the database login and tables, file permissions, and that the installer directory is gone. Manual checks are listed in [docs/verification.md](docs/verification.md).

---

## 🖼️ Screenshots

Identifying details (domain, RDS endpoint, passwords, hashes, IP addresses, names) are blacked out.

| # | Screenshot | File |
|---|---|---|
| 1 | Web directories and `/home` mount | `screenshots/01-directories.png` |
| 2 | Test page over HTTPS | `screenshots/02-https-site.png` |
| 3 | HTTP blocked (connection timed out) | `screenshots/03-http-blocked.png` |
| 4 | Database, user and grants on RDS | `screenshots/04-database-grants.png` |
| 5 | Roundcube installer environment check | `screenshots/05-installer-environment.png` |
| 6 | Installer database and IMAP settings | `screenshots/06-installer-database.png` |
| 7 | `ssl_error_log` | `screenshots/07-ssl-error-log.png` |
| 8 | Received email in Roundcube | `screenshots/08-email-received.png` |
| 9 | Second test message (bonus) | `screenshots/09-bonus.png` |

---

## 🔍 How It Works

Apache terminates TLS and sends `.php` files to PHP-FPM. Roundcube logs users in against the local IMAP server and keeps its own users, contacts and settings in the RDS database. The RDS security group accepts connections only from the web server's security group.

---


## 💰 Cost & Cleanup

EC2 and RDS instances bill while they run. When finished, stop or terminate the EC2 instance, delete the RDS instance (take a snapshot first if you want to keep the data), and remove any unused Elastic IPs.

---

## 🔐 Security Notes

- HTTPS only; port 80 is not opened in the security group.
- Remove `installer/` after setup and keep `enable_installer` false.
- The Roundcube DB user only has rights on its own database.
- Never commit `config.inc.php`; it holds the DB password and DES key (see `.gitignore`).
- Enter the MySQL password at the `-p` prompt, not on the command line.
- Troubleshooting for the warnings seen in the logs: [docs/troubleshooting.md](docs/troubleshooting.md).

---

## 📖 References

- [Roundcube download page](https://roundcube.net/download/)
- [Roundcube installation wiki](https://github.com/roundcube/roundcubemail/wiki/Installation)
- [Amazon RDS for MariaDB](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_MariaDB.html)
