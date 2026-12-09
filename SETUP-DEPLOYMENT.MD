## Part 2. Production deployment guide

Recommended platform: a dedicated Linux server (Ubuntu 24.04 LTS or RHEL 9), JDK 17 (Temurin) kept patched, PostgreSQL 16 on the same host or a private subnet, Nginx (or Apache) as the TLS reverse proxy. Windows works too; equivalents are noted.

### 2.1 Build the product

```
./mvnw clean verify -DskipTests
# product: org.idempiere.p2/target/products/org.adempiere.server.product/<os>/<ws>/<arch>
```

Copy that folder to `<IDEMPIERE_HOME>` (for example `/opt/idempiere-server`). Do not run production from the developer checkout.

### 2.2 Database

1. Create a dedicated OS and DB setup:
   ```
   # as postgres superuser
   ALTER USER postgres WITH PASSWORD '<NEW_POSTGRES_PASSWORD>';
   ```
   The `adempiere` role is created by the import. You will change its password in step 4.
2. In `postgresql.conf`: `listen_addresses = 'localhost'` (or the private IP only if the app server is separate), `password_encryption = scram-sha-256`, `ssl = on` when DB and app are on different hosts.
3. In `pg_hba.conf`: only `scram-sha-256`, only from `127.0.0.1/32` or the app server IP. Remove any `trust` lines.
4. Run `setup.sh` (or `console-setup.sh`) with production values (2.4), then `utils/RUN_ImportIdempiere.sh` to load the seed, then `utils/RUN_SyncDB.sh`. Change the DB role password afterwards and rerun setup so the config files match:
   ```
   ALTER USER adempiere WITH PASSWORD '<NEW_ADEMPIERE_DB_PASSWORD>';
   ```
5. Do not reuse the local development DB: it already contains test transactions.

### 2.3 Remove demo mode

The core seed always contains the System tenant and the GardenWorld demo tenant. Core iDempiere has no supported "delete tenant" process, so the safe production pattern is:

1. Log in as `SuperUser` / `System` role, immediately change passwords (2.3.2).
2. Run **Initial Tenant Setup** (System role) to create `<YOUR_COMPANY>` with your own admin user, chart of accounts and calendar.
3. Disable GardenWorld (System role, window *Tenant*): set GardenWorld inactive. Also in window *User*, for every GardenWorld user (`GardenAdmin`, `GardenUser` and the sample contacts), set a long random password, uncheck *Active* and set *Locked*.
4. Optional, after a tested backup: delete GardenWorld data with a community "delete tenant" script or plugin. Test on a copy first; this is destructive.

2.3.2 Default accounts to change (window *User*, or *Change Password* in the user menu):

| Account | Default | Action |
|---|---|---|
| `SuperUser` | `System` | New strong password, enable MFA |
| `System` | `System` | New strong password, or deactivate if you use only SuperUser |
| `GardenAdmin`, `GardenUser` | same as name | Random password, deactivate, lock |
| DB `adempiere` | `adempiere` | 2.2 step 4 |
| DB `postgres` | set locally | 2.2 step 1 |
| Keystore | `myPassword` | 2.4 |

2.3.3 Login hardening (window *System Configurator*, System tenant):

| Key | Production value |
|---|---|
| `USER_PASSWORD_HASH` | `Y` (stores salted hashes; run once, check that logins still work) |
| `USER_LOCKING_MAX_LOGIN_ATTEMPT` | `5` |
| `USER_LOCKING_MAX_ACCOUNT_LOCK_MINUTES` | `15` |
| `USER_LOCKING_MAX_INACTIVE_PERIOD_DAY` | `90` |
| `USER_LOCKING_MAX_PASSWORD_AGE_DAY` | `180` (or per policy) |
| `CHANGE_PASSWORD_MUST_DIFFER` | `Y` |
| `ZK_LOGIN_ALLOW_REMEMBER_ME` | `N` (or `U` for user name only) |
| `ZK_SESSION_TIMEOUT_IN_SECONDS` | `1800` or less |
| `LOGIN_SHOW_RESETPASSWORD` | `Y` only if mail is configured |
| `ZK_MAX_UPLOAD_SIZE` | a sensible limit in KB, for example `10240` |

Also: define a *Password Rule* (window *Password Rule*, then link it on the System tenant) with minimum length 12 and character classes, and enable MFA (*MFA Method*, *MFA Registration*) at least for System and admin roles.

### 2.4 Server configuration (`setup.sh` / `idempiereEnv.properties`)

```
ADEMPIERE_APPS_SERVER=127.0.0.1          # only the proxy talks to Jetty
ADEMPIERE_WEB_PORT=8080                  # local only
ADEMPIERE_SSL_PORT=8443                  # local only, or unused behind the proxy
ADEMPIERE_WEB_ALIAS=<erp.example.com>    # public host name
ADEMPIERE_DB_SERVER=localhost
ADEMPIERE_DB_PASSWORD=<NEW_ADEMPIERE_DB_PASSWORD>
ADEMPIERE_DB_SYSTEM=<NEW_POSTGRES_PASSWORD>   # needed only during setup/import; blank it afterwards
ADEMPIERE_KEYSTORE=<IDEMPIERE_HOME>/keystore/<keystore_file>
ADEMPIERE_KEYSTOREPASS=<NEW_KEYSTORE_PASSWORD>
ADEMPIERE_KEYSTOREWEBALIAS=<alias>
ADEMPIERE_KEYSTORECODEALIAS=<alias>
IDEMPIERE_JAVA_OPTIONS=-Xms1G -Xmx4G -XX:+UseG1GC -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=<LOG_DIR> -Djava.security.egd=file:/dev/urandom
ADEMPIERE_MAIL_SERVER=<smtp.example.com>
ADEMPIERE_MAIL_USER=<smtp_user>
ADEMPIERE_MAIL_PASSWORD=<smtp_password>
ADEMPIERE_ADMIN_EMAIL=<ops@example.com>
```

After setup: `chmod 600 idempiereEnv.properties idempiere.properties` and owner `idempiere`.

Hazelcast (`hazelcast.xml`, generated from the template) on a single server:

```xml
<interfaces enabled="true">
    <interface>127.0.0.1</interface>
</interfaces>
```
With a cluster, list only the cluster members' private IPs in `<tcp-ip>` and set a non-default `<cluster-name>`.

### 2.5 HTTPS with a reverse proxy (recommended)

Nginx example (certificate from Let's Encrypt via certbot, or your CA):

```nginx
server {
    listen 80;
    server_name <erp.example.com>;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl http2;
    server_name <erp.example.com>;

    ssl_certificate     /etc/letsencrypt/live/<erp.example.com>/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/<erp.example.com>/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;

    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Content-Type-Options nosniff always;
    add_header Referrer-Policy strict-origin-when-cross-origin always;
    add_header X-Frame-Options SAMEORIGIN always;

    client_max_body_size 20m;
    proxy_read_timeout 600s;

    # admin and integration endpoints: office/VPN only, or deny entirely
    location ~ ^/(idempiereMonitor|server|osgi|ADInterface) {
        allow <ADMIN_NETWORK_CIDR>;
        deny all;
        proxy_pass http://127.0.0.1:8080;
        include /etc/nginx/idempiere_proxy_params;
    }

    location / {
        proxy_pass http://127.0.0.1:8080;
        include /etc/nginx/idempiere_proxy_params;
    }
}
```

`/etc/nginx/idempiere_proxy_params`:

```
proxy_http_version 1.1;
proxy_set_header Host $host;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto https;
proxy_set_header X-Forwarded-Host $host;
proxy_set_header Upgrade $http_upgrade;
proxy_set_header Connection "upgrade";
```

iDempiere already loads `jetty-http-forwarded.xml`, so it honours `X-Forwarded-*` and builds correct `https://` URLs. If you do not use web services, also stop the `org.idempiere.webservices` bundle or remove it from the product.

Without a proxy (not recommended): import your CA certificate and key into the keystore (`keytool -importkeystore` from a PKCS12 file), set `ADEMPIERE_SSL_PORT=443` (needs `CAP_NET_BIND_SERVICE` or port redirect), and close 8080.

### 2.6 Firewall and ports

| Port | Service | Production |
|---|---|---|
| 443 | Nginx HTTPS | Open to users |
| 80 | Nginx redirect | Open (redirect only) |
| 22 | SSH | Admin network only, key auth, no root login |
| 8080 / 8443 | Jetty | Bound to 127.0.0.1, closed in firewall |
| 4554 | JDWP debug | Never started; closed |
| 12612 | OSGi telnet console | Localhost only or removed; closed |
| 5701-5800 | Hazelcast | Closed (or cluster subnet only) |
| 5432 | PostgreSQL | Closed (or app server IP only) |
| 61616 | ActiveMQ (replication) | Closed unless used |

Ubuntu example:

```
ufw default deny incoming
ufw allow from <ADMIN_NETWORK_CIDR> to any port 22 proto tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw enable
```

Windows: allow only 443 and 80 inbound in Windows Defender Firewall and block 8080, 8443, 4554, 12612, 5701-5800 and 5432.

To remove the OSGi console entirely, delete the `-Dosgi.console=...` line from `idempiere-server.sh` (or `.bat`) on the server copy.

### 2.7 Run as a service

Linux (systemd), unit `/etc/systemd/system/idempiere.service`:

```ini
[Unit]
Description=iDempiere ERP
After=network.target postgresql.service

[Service]
Type=simple
User=idempiere
Group=idempiere
WorkingDirectory=<IDEMPIERE_HOME>
Environment=JAVA_HOME=<JAVA_HOME>
ExecStart=<IDEMPIERE_HOME>/idempiere-server.sh
SuccessExitStatus=143
Restart=on-failure
RestartSec=10
LimitNOFILE=65536
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full
ProtectHome=true
ReadWritePaths=<IDEMPIERE_HOME> <LOG_DIR> <ATTACHMENT_DIR>

[Install]
WantedBy=multi-user.target
```

```
useradd --system --home <IDEMPIERE_HOME> --shell /usr/sbin/nologin idempiere
chown -R idempiere:idempiere <IDEMPIERE_HOME>
systemctl daemon-reload && systemctl enable --now idempiere
```

The repo also ships init scripts in `utils/unix/` (`idempiere_Debian.sh`, `idempiere_RedHat.sh`). Note `ExecStart` has no `debug` argument.

Windows: wrap `idempiere-server.bat` with a service wrapper (for example WinSW or NSSM), run it under a dedicated low-privilege local account, not your own user, and set automatic restart.

### 2.8 Backups

- Nightly logical dump, kept off the server and encrypted:
  ```
  pg_dump -Fc -U adempiere -h localhost idempiere > <BACKUP_DIR>/idempiere_$(date +%F).dump
  ```
  or `utils/RUN_DBExport.sh`. Use a `~/.pgpass` file (mode 600) instead of a password on the command line.
- For point-in-time recovery, enable WAL archiving (`archive_mode = on`) or use pgBackRest.
- Also back up: `<IDEMPIERE_HOME>/idempiereEnv.properties`, `idempiere.properties`, `hazelcast.xml`, the keystore, `jettyhome/etc/*.xml`, the attachment and archive store if you store them on the file system, and any custom plugins.
- Retention example: 7 daily, 4 weekly, 12 monthly.
- Test a restore into a separate database at least monthly.

### 2.9 Java and OS hardening

- JDK 17 LTS from a maintained vendor, updated every quarterly CPU release. Keep only the JDK needed.
- OS: automatic security updates (`unattended-upgrades` or `dnf-automatic`), no other public services, SSH keys only, `fail2ban` on SSH and optionally on the Nginx login path.
- Run iDempiere as the dedicated `idempiere` user, never as root or Administrator.
- File permissions: config files and keystore `600`, the rest of `<IDEMPIERE_HOME>` read-only for others.
- Remove developer leftovers from the server: no Eclipse workspace, no `.git`, no test bundles (`org.idempiere.test*`), no sample `RUN_*Dev.sh` scripts.
- Disable bundles you do not use (Felix web console, web services, replication/ActiveMQ) to shrink the attack surface.
- Role security: do not give users the System or `*Admin` roles; keep *Pack In*, *Report & Process* upload, *Attachment* of report files and *Script* (Groovy/rule) windows to System administrators only, since those features can run code on the server.

### 2.10 Logging and monitoring

- System Configurator / *Server* settings: trace level `WARNING` in production (`INFO` only while diagnosing). Never `ALL` or `FINEST`, which logs SQL and parameter values.
- Logs live in `<IDEMPIERE_HOME>/log`. Rotate them (`logrotate`, keep 30 days) and ship to a central system if you have one.
- Enable *Change Log* for sensitive tables (users, roles, bank accounts, prices) and keep *Session* audit (`AD_Session`) for login history.
- Nginx access and error logs: keep them and watch for repeated failed logins.
- Monitor: HTTPS availability, disk space, PostgreSQL connections, JVM heap, and backup job success. `/idempiereMonitor` gives server status but must stay behind the admin IP restriction.

### 2.11 Go-live checklist

- [ ] Production build copied to `<IDEMPIERE_HOME>`, no developer files
- [ ] New `postgres`, `adempiere`, keystore, `SuperUser`, `System` passwords; `ADEMPIERE_DB_SYSTEM` blanked after setup
- [ ] Own tenant created; GardenWorld tenant and users inactive and locked
- [ ] Password policy, account locking, password hashing, MFA for admins
- [ ] Jetty bound to 127.0.0.1; Nginx with real certificate, HSTS, HTTP to HTTPS redirect
- [ ] `/idempiereMonitor`, `/server`, `/osgi`, `/ADInterface` restricted or disabled
- [ ] Firewall allows only 80, 443 and admin SSH
- [ ] No `debug` start; OSGi console removed or localhost only; Hazelcast bound locally
- [ ] Runs as a service under a dedicated account, restarts on failure
- [ ] Nightly encrypted off-site backup, restore tested
- [ ] Log level WARNING, log rotation, monitoring alerts
- [ ] Subscribed to iDempiere security announcements; plan to rebase on upstream `release-13` for library fixes

---

Sources: [iDempiere Vulnerability Management](https://wiki.idempiere.org/en/Vulnerability_Management), [Jetty security reports](https://jetty.org/security.html), [CVE-2025-10492 JasperReports](https://advisories.gitlab.com/maven/net.sf.jasperreports/jasperreports/CVE-2025-10492/), [CVE-2026-107726 Hazelcast](https://advisories.gitlab.com/maven/com.hazelcast/hazelcast/CVE-2026-107726/), [Apache CXF advisories](https://cxf.apache.org/security-advisories), [CVE-2025-48924 commons-lang3](https://advisories.gitlab.com/maven/org.apache.commons/commons-lang3/CVE-2025-48924/).
