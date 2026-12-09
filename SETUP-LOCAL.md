# Local development setup for iDempiere (Windows)

This guide explains how to build iDempiere from source on a Windows machine and how to set up its database and run the server. It covers three ways of working:

- **Manual / command line:** build with Maven and run the packaged server. No IDE needed.
- **Eclipse:** the IDE the project is built around, with one-click run and debug.
- **VS Code:** edit in VS Code, build and run from the command line, and attach the Java debugger.

All three share the same prerequisites, build and database steps (sections 1 to 5).

> Placeholders used in this guide:
>
> | Placeholder | Meaning |
> |---|---|
> | `<REPO_ROOT>` | Folder where you cloned the iDempiere repository |
> | `<JDK_HOME>` | JDK 17 install folder, e.g. `C:\Program Files\Java\jdk-17` |
> | `<PG_BIN>` | PostgreSQL `bin` folder, e.g. `C:\Program Files\PostgreSQL\16\bin` |
> | `<PG_DATA>` | PostgreSQL data folder, e.g. `C:\Program Files\PostgreSQL\16\data` |
> | `<POSTGRES_PASSWORD>` | Password of the PostgreSQL superuser `postgres` |
> | `<DB_NAME>` | iDempiere database name (default `idempiere`) |
> | `<DB_USER>` | iDempiere database user (default `adempiere`) |
> | `<DB_PASSWORD>` | Password you choose for `<DB_USER>` |
> | `<SERVER_DIR>` | `<REPO_ROOT>\org.idempiere.p2\target\products\org.adempiere.server.product\win32\win32\x86_64` (exists after the build) |

---

## 1. Requirements

| Item | Needed | Notes |
|---|---|---|
| OS | Windows 10/11 64-bit | Linux and macOS work too; the commands differ |
| RAM | 8 GB minimum, 16 GB recommended | Close heavy apps during the first build |
| Disk | About 5 GB free for the build plus the Maven cache | The first build downloads a few GB |
| JDK | **17** (a full JDK, not a JRE) | The scripts need `jar.exe`, which only comes with a JDK |
| Maven | Nothing to install | The repo includes its own copy (`mvnw.cmd`) |
| PostgreSQL | 14 or newer | Oracle is also supported but not covered here |
| Git | Any recent version | Git for Windows also provides **Git Bash**, which some steps need |
| Eclipse (optional) | 2024-03 or newer, *Enterprise Java and Web Developers* package | See section 6 |
| VS Code (optional) | Recent version, with the *Extension Pack for Java* | See section 8 |

Check what you have:

```powershell
java -version
javac -version
git --version
& "<PG_BIN>\psql.exe" --version
Get-Service *postgres*
```

## 2. Environment variables

Set these for your user (System Properties > Environment Variables, or PowerShell below). Then **open a new terminal**, because existing windows keep the old values.

```powershell
[Environment]::SetEnvironmentVariable('JAVA_HOME', '<JDK_HOME>', 'User')
```

Then add these two folders to your user `Path`:

- `%JAVA_HOME%\bin`
- `<PG_BIN>`

> Editing `Path` from a script can silently turn `%JAVA_HOME%`-style entries into plain text. The safest way is the Environment Variables dialog (Edit > New).

Verify in a new terminal:

```powershell
echo $env:JAVA_HOME
where.exe psql
where.exe jar
```

## 3. Get the code

```powershell
git clone https://github.com/idempiere/idempiere.git <REPO_ROOT>
cd <REPO_ROOT>
```

## 4. Build

From `<REPO_ROOT>`:

```powershell
.\mvnw.cmd verify
```

- The first run downloads all dependencies and can take 20 to 60 minutes, depending on your connection. Later builds are much faster. Add `-o` to build offline once everything is cached.
- The build also **downloads the seed database** (`Adempiere_pg.jar`) into `org.adempiere.server-feature\data\seed\`.
- The result is a runnable server in `<SERVER_DIR>`.
- Success ends with `BUILD SUCCESS` after all modules (about 62).
- After switching branches, use `.\mvnw.cmd clean verify`.

To follow a long build in another window:

```powershell
.\mvnw.cmd verify -B *> build.log
# in another window:
Get-Content build.log -Tail 20 -Wait
```

> ⚠️ **Windows gotcha: locked jar.** If the build fails near the end with
> `The process cannot access the file because it is being used by another process` on a file under `%USERPROFILE%\.m2\repository`, it's a temporary file lock, usually antivirus or the search indexer. Just run the build again. You can also exclude `%USERPROFILE%\.m2` from real-time scanning.

## 5. Database setup

### 5.1 Know your `postgres` password

You need the password of the PostgreSQL superuser `postgres` (it was chosen when PostgreSQL was installed). Test it:

```powershell
psql -U postgres -h localhost -c "select version();"
```

If it says `password authentication failed`, reset it:

- **Using pgAdmin:** Login/Group Roles > `postgres` > Properties > Definition > Password.
- **Without the old password (needs an admin terminal):**
  1. Back up `<PG_DATA>\pg_hba.conf`.
  2. In that file, change the method at the end of the `host all all 127.0.0.1/32` and `host all all ::1/128` lines from `scram-sha-256` to `trust`.
  3. Restart the service: `Restart-Service postgresql-x64-16` (use your version's service name).
  4. Run `psql -U postgres -h localhost -c "ALTER USER postgres PASSWORD '<POSTGRES_PASSWORD>';"`
  5. **Restore the original `pg_hba.conf`** and restart the service again. Never leave `trust` in place.

### 5.2 Generate the connection configuration

Run the console setup from the built server folder, in a normal PowerShell or cmd window (it asks questions interactively):

```powershell
cd <SERVER_DIR>
.\console-setup-alt.bat
```

Press **Enter** to accept the defaults, except for:

| Prompt | Answer |
|---|---|
| Database Name | `<DB_NAME>` (default `idempiere`) |
| Database User | `<DB_USER>` (default `adempiere`) |
| Database Password | `<DB_PASSWORD>`, a new password for the iDempiere DB user |
| Database System User Password | `<POSTGRES_PASSWORD>` |
| Web Port / SSL | Defaults 8080 / 8443. Change them if those ports are taken |

You can ignore a `JAVA_HOME is not set` warning if the window was opened before you set the variable.

It writes two files into `<SERVER_DIR>`:

- `idempiere.properties`, the connection settings
- `idempiereEnv.properties`, the environment, including the system password

Copy both to `<REPO_ROOT>`. The import script and Eclipse read them from there:

```powershell
Copy-Item <SERVER_DIR>\idempiere.properties, <SERVER_DIR>\idempiereEnv.properties <REPO_ROOT>\
```

> 🔒 These files contain passwords. They are listed in `.gitignore`. Never commit them, never use `git add -f` on them, and don't paste them into chats or tickets.

### 5.3 Windows fixes before importing

The import script is a bash script written for Linux. On Windows, two fixes are needed.

**a) Line endings.** The setup writes the properties files with Windows (CRLF) line endings, and bash then reads a stray carriage return as part of values. Convert the copies in `<REPO_ROOT>` to LF:

```powershell
cd <REPO_ROOT>
foreach ($f in 'idempiere.properties','idempiereEnv.properties') {
  $p = Join-Path $PWD $f
  [IO.File]::WriteAllText($p, [IO.File]::ReadAllText($p).Replace("`r`n","`n"))
}
```

**b) System password lookup (`.idpass`).** `org.adempiere.server-feature/utils.unix/getVar.sh` searches `idempiereEnv.properties` for `ADEMPIERE_DB_SYSTEM` without anchoring the match, so it also matches `ADEMPIERE_DB_SYSTEM_USER`. The result is a two-line "password", and every step fails with `password authentication failed for user "postgres"`. The workaround is to provide a `.idpass` file, which `getVar.sh` reads first. Values in it are base64-encoded. Create it in `<REPO_ROOT>` from **Git Bash**:

```bash
cd <REPO_ROOT>
printf 'ADEMPIERE_DB_SYSTEM=%s\n' "$(printf '%s' '<POSTGRES_PASSWORD>' | base64)" > .idpass
# check (should print your postgres password; don't share the output):
org.adempiere.server-feature/utils.unix/getVar.sh ADEMPIERE_DB_SYSTEM
```

`.idpass` is also in `.gitignore`. Keep it out of commits.

### 5.4 Import the seed and apply migrations

From **Git Bash** in `<REPO_ROOT>`, with Java and PostgreSQL on the `PATH`:

```bash
cd <REPO_ROOT>
export JAVA_HOME="/c/Program Files/Java/jdk-17"          # your <JDK_HOME>, in Git Bash path form
export PATH="$JAVA_HOME/bin:/c/Program Files/PostgreSQL/16/bin:$PATH"   # your <PG_BIN>
bash RUN_ImportIdempiereDev.sh
```

It pauses once ("Press enter to continue"). Then it:

1. drops and re-creates `<DB_USER>` and `<DB_NAME>` (on a fresh machine, the "does not exist" errors from the drop are expected),
2. loads the seed (`Adempiere_pg.dmp`),
3. runs `RUN_SyncDBDev.sh` to apply every migration script in `migration/` not yet applied.

**Check the output.** The script can end normally even when every step failed, so look for:

- ✅ Many `CREATE TABLE` / `ALTER TABLE` lines, then `Applying ./iD<version>/postgresql/...sql` lines.
- ✅ Two errors about `commutator operator` / `operator does not exist: interval adempiere.- numeric` while loading the seed. These are known and harmless.
- ❌ Any `password authentication failed` means a password problem. Recheck 5.1 and 5.3.

Later, after pulling new commits that contain migration scripts, apply only the new scripts with:

```bash
bash RUN_SyncDBDev.sh
```

---

## 6. Path A: Eclipse

### 6.1 Eclipse package

Use **Eclipse IDE for Enterprise Java and Web Developers**, 2024-03 or newer. If you use *Eclipse IDE for Java Developers*, install **m2e PDE** (Help > Install New Software, from `https://download.eclipse.org/releases/latest`), or the projects won't compile.

### 6.2 Workspace preferences

1. Start Eclipse with `<REPO_ROOT>` as the workspace (any folder works, but this is the usual choice).
2. Turn off **Project > Build Automatically**.
3. Go to **Window > Preferences**:
   - **General > Workspace:** Text file encoding **UTF-8**, New text file line delimiter **Unix**.
   - **Java > Installed JREs:** Add > Standard VM > `<JDK_HOME>`. Tick it as the default.
   - **Java > Compiler:** compliance level **17**.

### 6.3 Import the projects

1. **File > Import > Maven > Existing Maven Projects**.
2. Browse to `<REPO_ROOT>`.
3. **Untick any project under a `.claude\worktrees\` folder** (or any other nested copy of the repo). Otherwise every project is imported twice and nothing resolves.
4. Click Finish. If Eclipse changes tracked files during the import, you can revert them with right-click > **Replace With > HEAD Revision**.

### 6.4 Target platform

1. Open `org.idempiere.p2.targetplatform/org.idempiere.p2.targetplatform.mirror.target`. This uses the libraries the Maven build already downloaded (section 4).
2. Click **Set as Active Target Platform** and wait.
3. Turn **Project > Build Automatically** back on.
4. If errors remain: select all projects > right-click > **Maven > Update Project** > OK.
5. Close the target editor. Leaving it open can make Eclipse behave oddly after a restart.

> Alternative: `org.idempiere.p2.targetplatform.target` downloads the same libraries plus their sources from remote sites. It's slower, but useful if you want to step into library code.

### 6.5 Configure (once)

**Run > Run Configurations > Eclipse Application > `install.app`** > Run, then fill in:

- **iDempiere Home:** `<REPO_ROOT>`
- **DB Already Exists:** ticked
- **Database Name / User / Password:** `<DB_NAME>` / `<DB_USER>` / `<DB_PASSWORD>`
- **DB Admin Password:** `<POSTGRES_PASSWORD>`, or leave it empty because the DB exists
- **Web Port / SSL:** free ports (default 8080 / 8443)

(`install.console.app` does the same in the Console view.)

### 6.6 Run and debug

**Run > Run Configurations > Eclipse Application > `server.product`**:

- **Run** to start the server, **Debug** to use breakpoints.
- Open `http://localhost:8080/webui/` or `https://localhost:8443/webui/`.

Other useful launch configs in the repo: `org.idempiere.test/idempiere.unit.test.launch` (unit tests), `org.adempiere.server-feature/RUN_SyncDBDev.sh.launch` (apply migrations), `org.adempiere.base-feature/model.generator.launch` (generate model classes).

---

## 7. Path B: manual (command line only)

After sections 1 to 5:

```powershell
cd <SERVER_DIR>
.\idempiere-server.bat
```

- Wait until the log stops scrolling (about 1 minute). Then open `http://localhost:8080/webui/`.
- Stop the server with **Ctrl+C** in that window. If it's running without a window:
  ```powershell
  Get-NetTCPConnection -LocalPort 8080 -State Listen | % { Stop-Process -Id $_.OwningProcess }
  ```
- Logs are in `<SERVER_DIR>\log\`.
- After changing code, rebuild (`.\mvnw.cmd verify` in `<REPO_ROOT>`) and restart the server. A rebuild regenerates `<SERVER_DIR>`, so if the server stops finding its configuration, run `console-setup-alt.bat` again or copy `idempiere.properties` and `idempiereEnv.properties` back into it.

---

## 8. Path C: VS Code

VS Code works well for editing and debugging. It doesn't have Eclipse's PDE tooling, so you build with Maven and **attach** the debugger to a running server.

### 8.1 Extensions

- **Extension Pack for Java** (Microsoft). It includes Language Support for Java, the Debugger for Java and Maven support.

Open `<REPO_ROOT>` as the folder. The Java language server imports the Maven projects. Some OSGi-specific imports may show warnings in the editor, because the Tycho/OSGi target platform isn't fully understood outside Eclipse. **Use the Maven build as the source of truth for compile errors.**

In `.vscode/settings.json`, point the Java tooling at JDK 17:

```json
{
  "java.jdt.ls.java.home": "<JDK_HOME>",
  "java.configuration.runtimes": [
    { "name": "JavaSE-17", "path": "<JDK_HOME>", "default": true }
  ]
}
```

### 8.2 Build

In the VS Code terminal:

```powershell
.\mvnw.cmd verify -o
```

Optional `.vscode/tasks.json`, which makes Ctrl+Shift+B build:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "iDempiere: build",
      "type": "shell",
      "command": ".\\mvnw.cmd verify -o",
      "group": { "kind": "build", "isDefault": true },
      "problemMatcher": []
    }
  ]
}
```

### 8.3 Run the server with debugging enabled

On Windows, `idempiere-server.bat` has no `debug` argument, but it appends any existing `VMOPTS` to the Java command line. Start it with the JDWP agent enabled:

```powershell
cd <SERVER_DIR>
$env:VMOPTS = "-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=127.0.0.1:4554"
.\idempiere-server.bat
```

(In cmd: `set "VMOPTS=-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=127.0.0.1:4554"` then `idempiere-server.bat`.)

### 8.4 Attach the debugger

Add `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "java",
      "name": "Attach to iDempiere (4554)",
      "request": "attach",
      "hostName": "localhost",
      "port": 4554
    }
  ]
}
```

Press **F5** with this configuration. Breakpoints in your source files are hit as long as the running server was built from the same code. After you change code, rebuild and restart the server; hot code replace only works for small changes inside method bodies.

---

## 9. First login

| Purpose | User | Password |
|---|---|---|
| Demo company (GardenWorld) admin | `GardenAdmin` | `GardenAdmin` |
| Demo company user | `GardenUser` | `GardenUser` |
| System administrator | `SuperUser` | `System` |

These are the public demo accounts from the seed database. Change them on any machine others can reach.

---

## 10. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Build fails: `The process cannot access the file because it is being used by another process` | Temporary lock on a file in `.m2` (antivirus/indexer) | Run the build again |
| Build is very slow on the first run | Downloading several GB from Maven Central | Wait. Later runs use the cache (`-o` for offline) |
| Import: `password authentication failed for user "postgres"` | Wrong `postgres` password, CRLF line endings, or the `getVar.sh` matching problem | Sections 5.1 and 5.3 |
| Import: `password authentication failed for user "adempiere"` | Follows from the error above (the user was never created) | Fix the `postgres` error, re-run the import |
| Import ends normally but nothing was imported | The script doesn't stop on errors | Read the output and check for `CREATE TABLE` lines |
| `'idempiere-server.bat' is not recognized` | Command run from the wrong folder | `cd <SERVER_DIR>` first |
| Server log: `Could not initialise Hikari Datasource` | Database unreachable or wrong credentials in `<SERVER_DIR>\idempiere.properties` | Check that PostgreSQL is running, that the import finished, and the DB password |
| Port 8080/8443 already in use | Another server, or Eclipse and the manual server running at once | Stop the other one, or choose other ports in the setup |
| Eclipse shows every project twice / unresolved bundles | A nested copy of the repo (e.g. `.claude\worktrees\...`) was imported | Remove the duplicates, re-import only from `<REPO_ROOT>` |
| Eclipse compile errors after import | Target platform not set, or the wrong Eclipse package | Section 6.4, or install m2e PDE (6.1) |
| `psql` / `jar` not found in scripts | `PATH` not updated, or an old terminal | Section 2, then open a new terminal |

## References

- Official dev setup guide: https://docs.idempiere.org/docs/basic-installation/installing-for-development/manual-install
- Building without Eclipse: https://docs.idempiere.org/docs/basic-installation/installing-for-development/manual-install/building-idempiere-without-eclipse
- Contributing to core: https://docs.idempiere.org/docs/basic-development/contributing-to-core/contributing-to-idempiere
