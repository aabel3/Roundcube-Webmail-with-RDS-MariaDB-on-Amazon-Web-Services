# Topology

![Topology](images/topology.svg)

| Component | Role | Port |
|---|---|---|
| Browser | Connects over HTTPS only | 443 |
| EC2 `email` | Apache (mod_ssl) + PHP-FPM + Roundcube; Postfix/Dovecot for mail | 443, 143 (local) |
| RDS MariaDB | Stores Roundcube users, contacts, settings | 3306 |

## Traffic flow

1. The browser requests `https://email.<userid>.<domain>/roundcube/`.
2. Apache terminates TLS and passes `.php` files to PHP-FPM through `proxy_fcgi`.
3. Roundcube authenticates the user against the local IMAP server (`localhost:143`).
4. Roundcube reads and writes its own data in the `roundcubemail` database on RDS.

## Security groups

| Security group | Inbound rule |
|---|---|
| EC2 | 443 from anywhere, 22 from your IP only. Port 80 is closed. |
| RDS | 3306 from the EC2 security group only |

Mail itself stays on the EC2 instance; only Roundcube's application data lives in RDS.
