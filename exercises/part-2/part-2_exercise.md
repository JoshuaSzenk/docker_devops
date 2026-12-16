## Exercises

# Inhaltsverzeichnis – DevOps with Docker (Part 2)

* [Exercise 2.1: Volumes in docker compose](#exercise-21-volumes-in-docker-compose)
* [Exercise 2.2: Webservice with command and ports](#exercise-22-webservices-with-command-and-ports)
* [Exercise 2.3: Project with compose](#exercise-23-project-with-compose)
* [Exercise 2.4: Redis](#exercise-24-redis)
* [Exercise 2.5: Scaling](#exercise-25-scaling)
* [Exercise 2.6: Database for Example Backend](#exercise-26-database-for-example-backend)
* [Exercise 2.7 – Kurkkumopo](#exercise-27--kurkkumopo)
* [Exercise 2.8 – Reverse Proxy mit Nginx (`frontend`, `backend`, `nginx`)](#exercise-28--reverse-proxy-mit-nginx-frontend-backend-nginx)
* [Exercise 2.9: Persistent Database Storage with Bind Mount](#exercise-29-persistent-database-storage-with-bind-mount)
* [Exercise 2.10: Reverse Proxy with Nginx, Frontend, and Backend](#exercise-210-reverse-proxy-with-nginx-frontend-and-backend)
* [Exercise 2.11: Containers in development](#exercise-211-containers-in-development)

---


## Exercise 2.1: Volumes in docker compose

### Aufgabe
* Eine `docker-compose.yml` für `devopsdockeruh/simple-web-service` erstellen, die Logs per Bind Mount aus `/usr/src/app/text.log` ins lokale Dateisystem schreibt.
* Sicherstellen, dass `docker-compose up` (bzw. `docker compose up`) direkt funktioniert, wenn die Log-Datei existiert.

### Befehle & Konfiguration
```yaml
services:
  simple-web-service:
    image: devopsdockeruh/simple-web-service
    volumes:
      - ./text.log:/usr/src/app/text.log
```

```bash
mkdir -p exercises/part-2/ex-2-1 && cd exercises/part-2/ex-2-1
touch text.log
docker compose up
# Nach dem Testen mit Ctrl + C stoppen:
docker compose down
```

### Konsolenausgabe
```text
[+] up 3/3
 ✔ Network ex-2-1_default              Created                                                                   0.0s
 ✔ Container ex-2-1-simple-web-service-1  Created                                                                   0.0s
Attaching to simple-web-service-1
simple-web-service-1  | Starting log output
simple-web-service-1  | Wrote text to /usr/src/app/text.log
simple-web-service-1  | Wrote text to /usr/src/app/text.log
```

In `text.log` erscheinen fortlaufend UTC-Zeitstempel sowie die `Secret message` (`You can find the source code here: https://github.com/docker-hy`).


## Exercise 2.2: Webservice with command and ports

### Aufgabe
* Eine `docker-compose.yml` für `devopsdockeruh/simple-web-service` erstellen, die den Webservice mit `command: server` und Port-Mapping startet.
* Sicherstellen, dass der Dienst im Browser erreichbar ist und per `docker compose up` funktioniert.

### Befehle & Konfiguration
```yaml
services:
  simple-web-service:
    image: devopsdockeruh/simple-web-service
    command: server
    ports:
      - 8081:8080 # 8081 als Host-Port, weil 8080 auf dem Host bereits belegt war
```

```bash
mkdir -p exercises/part-2/ex-2-2 && cd exercises/part-2/ex-2-2
docker compose up
# Nach dem Testen im Browser (http://localhost:8081) mit Ctrl + C stoppen:
docker compose down
```

### Konsolenausgabe & Browser-Antwort
```text
[+] up 3/3
 ✔ Network ex-2-2_default              Created                                                                   0.0s
 ✔ Container ex-2-2-simple-web-service-1  Created                                                                   0.0s
 ! simple-web-service                  The requested image's platform ...                                        0.0s
Attaching to simple-web-service-1
simple-web-service-1  | [GIN-debug] [WARNING] Running in "release" mode. Switch to "debug" mode in order to save output.
simple-web-service-1  | [GIN-debug] Listening and serving HTTP on :8080
```

```json
{"message":"You connected to the following path: /","path":"/"}
```

## Exercise 2.3: Project with compose

### Aufgabe
* Frontend (`example-frontend` aus `ex-1-12`) und Backend (`example-backend` aus `ex-1-13`) aus Teil 1 in einer einzigen `docker-compose.yml` zusammenfassen.
* Sicherstellen, dass beide Services per `docker compose up` bauen und starten.

### Befehle & Konfiguration
```yaml
services:
  backend:
    build: ../../part-1/ex-1-13/example-backend
    ports:
      - 8081:8080 # 8081 als Host-Port, da 8080 auf dem Host belegt ist

  frontend:
    build: ../../part-1/ex-1-12/example-frontend
    ports:
      - 5000:5000
```

```bash
mkdir -p exercises/part-2/ex-2-3 && cd exercises/part-2/ex-2-3
docker compose up
# Nach dem Testen mit Ctrl + C stoppen:
docker compose down
```

### Konsolenausgabe
```text
[+] up 5/5
 ✔ Image ex-2-3-backend                Built
 ✔ Image ex-2-3-frontend               Built
 ✔ Network ex-2-3_default              Created
 ✔ Container ex-2-3-frontend-1         Created
 ✔ Container ex-2-3-backend-1          Created
Attaching to backend-1, frontend-1
backend-1   | [GIN-debug] Listening and serving HTTP on :8080
frontend-1  | INFO  Accepting connections at http://localhost:5000
```

## Exercise 2.4: Redis

### Aufgabe & Ergebnis
* Redis als Cache zum Backend hinzugefügt (`REDIS_HOST=redis`), ohne `ports:` für Redis nach außen freizugeben.
* Persistentes Volume (`redis-data:/data`) und `restart: unless-stopped` für den `redis`-Service konfiguriert.
* Nach dem Freigeben von Port `8080` (`docker stop 789`) und dem Start über `8080:8080` erschien im Frontend `Nice! The exercise is complete!`.

### Konfiguration & Befehle
```yaml
services:
  backend:
    build: ../../part-1/ex-1-13/example-backend
    ports:
      - 8080:8080
    environment:
      - REDIS_HOST=redis

  frontend:
    build: ../../part-1/ex-1-12/example-frontend
    ports:
      - 5000:5000

  redis:
    image: redis:alpine
    volumes:
      - redis-data:/data
    restart: unless-stopped

volumes:
  redis-data:
```

```bash
cd ~/git/docker_devops/exercises/part-2/ex-2-4
docker stop 789
docker compose up -d
# Nach dem Testen aufräumen:
docker compose down
```

### Ergebnis
```text
Exercise 2.4: Nice! The exercise is complete!
```

## Exercise 2.5: Scaling

### Aufgabe & Ergebnis
* Projekt `scaling-exercise` aus `material-applications` nach `ex-2-5` geklont und mit Docker Compose gestartet (`load-balancer` auf Port `80`, `calculator` auf Port `3000`, `compute` mit `VIRTUAL_HOST=compute.localtest.me`).
* Den `compute`-Service auf `10` Instanzen (`--scale compute=10`) skaliert.
* Auf macOS `127.0.0.1 compute.localtest.me` in `/etc/hosts` ergänzt, damit der Load Balancer die Anfragen über `compute.localtest.me` auflösen konnte.
* Test unter `http://localhost:3000` erfolgreich abgeschlossen (Responses-Balken vor Ablauf des Timers gefüllt).

### Befehle
```bash
cd ~/git/docker_devops/exercises/part-2
git clone [https://github.com/docker-hy/material-applications.git](https://github.com/docker-hy/material-applications.git) temp-scaling
mv temp-scaling/scaling-exercise ./ex-2-5
rm -rf temp-scaling
cd ex-2-5

# Stack starten & compute auf 10 Instanzen skalieren
docker compose up -d --scale compute=10

# Lokale DNS-Auflösung für compute.localtest.me auf macOS setzen
echo "127.0.0.1 compute.localtest.me" | sudo tee -a /etc/hosts

# Nach erfolgreichem Test aufräumen
docker compose down
```

### Ergebnis
```text
Container calculator Running (0.0.0.0:3000->3000/tcp)
Container load-balancer Running (0.0.0.0:80->80/tcp)
Container ex-2-5-compute-1 .. ex-2-5-compute-10 Running (3000/tcp)
Test unter http://localhost:3000 bestanden (Responses-Balken erfolgreich gefüllt)
```

## Exercise 2.6: Database for Example Backend

### Aufgabe & Ergebnis
* PostgreSQL (`postgres:13.2-alpine`) per `docker-compose.yml` im Ordner `ex-2-6` mit dem Beispiel-Backend (`ex-1-13/example-backend`) verbunden (`POSTGRES_HOST=db`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DATABASE`, Port `8080:8080`, `restart: unless-stopped`).
* Benanntes Volume `pgdata` auf `/var/lib/postgresql/data` gemountet, damit Nachrichten über `docker compose down` und `docker compose up -d` hinaus persistent bleiben.
* `/ping` mit `pong` geprüft sowie Nachrichten per `POST /messages` (`{"body":"..."}`) gespeichert, abgerufen und nach einem Stack-Neustart verifiziert.
* Stack zum Schluss sauber mit `docker compose down` beendet (Volume `pgdata` bleibt erhalten).

### Befehle
```bash
mkdir -p ~/git/docker_devops/exercises/part-2/ex-2-6
cd ~/git/docker_devops/exercises/part-2/ex-2-6

cat << 'EOF' > docker-compose.yml
services:
  db:
    image: postgres:13.2-alpine
    restart: unless-stopped
    environment:
      POSTGRES_PASSWORD: example
      POSTGRES_USER: postgres
      POSTGRES_DB: postgres
    volumes:
      - pgdata:/var/lib/postgresql/data

  backend:
    build: ../../part-1/ex-1-13/example-backend
    ports:
      - "8080:8080"
    environment:
      POSTGRES_HOST: db
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: example
      POSTGRES_DATABASE: postgres
    depends_on:
      - db

volumes:
  pgdata:
EOF

# Stack bauen, starten und Endpunkte / Persistenz testen
docker compose up -d --build
curl -s http://localhost:8080/ping
curl -s -X POST -H "Content-Type: application/json" -d '{"body":"persistenz test"}' http://localhost:8080/messages
curl -s http://localhost:8080/messages
docker compose down
docker compose up -d
curl -s http://localhost:8080/messages

# Laufende Container stoppen
docker compose down
```

# Exercise 2.7 – Kurkkumopo

## Ziel der Aufgabe
Orchestrierung der drei Kurkkumopo-Services (`training`, `backend` und `frontend`) über Docker Compose mit einem gemeinsamen Volume für das trainierte Modell sowie `platform: linux/amd64` für den Betrieb auf Apple Silicon.

## Architektur & Services
* **training (`./training`)**: Lädt die Trainingsdaten (`cucumber.csv` / `moped.csv`), bereitet Bilder vor, trainiert das Modell und legt es unter `/src/model` ab.
* **backend (`./backend`)**: Flask-Service auf Port `5000`, der das Modell aus `./model/model` (`/src/model`) lädt und Vorhersagen bereitstellt.
* **frontend (`./frontend`)**: Baut die Web-Oberfläche und liefert sie auf Port `3000` aus.
* **model-volume**: Named Volume (`model-volume:/src/model`), über das `training` und `backend` den Modellordner teilen.

## `docker-compose.yml`
```yaml
services:
  training:
    build: ./training
    platform: linux/amd64
    volumes:
      - model-volume:/src/model

  backend:
    build: ./backend
    platform: linux/amd64
    ports:
      - "5000:5000"
    volumes:
      - model-volume:/src/model
    depends_on:
      - training

  frontend:
    build: ./frontend
    platform: linux/amd64
    ports:
      - "3000:3000"
    depends_on:
      - backend

volumes:
  model-volume:

```

# Exercise 2.8 – Reverse Proxy mit Nginx (`frontend`, `backend`, `nginx`)

## Ziel & Architektur
In Exercise 2.8 läuft das mehrteilige Setup aus **Frontend**, **Backend** und **Nginx** über Docker Compose hinter einem Reverse Proxy auf Port **80**:
- `/` leitet an den `frontend`-Container auf Port `3000` weiter.
- `/api/` leitet an den `backend`-Container auf Port `5000` weiter.

---

## Wichtige Anpassungen & Fixes auf Apple Silicon

1. **Nginx-Konfiguration (`nginx.conf`)**
   - Nginx auf Port `80` lauschen lassen und Requests für `/` auf `http://frontend:3000/` sowie `/api/` auf `http://backend:5000/` proxen.
   - Auf sauber abgeschlossene Zeilen mit einfachem `;` achten (kein escaped `\;`).

2. **Frontend (`frontend/Dockerfile`)**
   - Nutzt `node:12.16.2` für den Build (`npm ci && npm run build`).
   - Installiert `serve@13.0.2` statt einer neueren Version, um `ERR_REQUIRE_ESM` unter Node 12 zu vermeiden, und startet den Server auf Port `3000`.

3. **Backend (`backend/Dockerfile` & `backend/app.py`)**
   - Nutzt `python:3.6.7-slim` mit `archive.debian.org` (Stretch) und `Acquire::Check-Valid-Until "false"` sowie `--allow-unauthenticated` für `apt-get`, damit veraltete Stretch-Repositories sauber installiert werden können.
   - Pinnt TensorFlow und TensorFlow-Estimator auf `1.14.0` für die Python-3.6-Kompatibilität.
   - Legt `./model` an und passt `backend/app.py` so an, dass Flask auch ohne vorab geladenes Modell startet (statt dauerhaft in der Warteschleife zu blockieren).

---

## Starten & Überprüfen

```bash
cd ~/git/docker_devops/exercises/part-2/ex-2-8
docker compose up -d --build
docker compose ps
curl -i -s http://localhost/api/ping
```

# Exercise 2.9: Persistent Database Storage with Bind Mount

## Ziel der Aufgabe
In Exercise 2.9 wird die PostgreSQL-Datenbank aus dem Compose-Setup über einen **Bind Mount** (`./database:/var/lib/postgresql/data`) an ein lokales Verzeichnis im Projektordner gebunden. Dadurch bleiben Datenbankdaten über `docker compose down` und `docker compose up -d` erhalten, gehen aber verloren, wenn der lokale `./database`-Ordner gelöscht wird.

## Umsetzung in `docker-compose.yml`
Im Verzeichnis `exercises/part-2/ex-2-9` wurde eine `docker-compose.yml` mit zwei Services angelegt:

* `db`: Verwendet das Image `postgres:13.2-alpine`, setzt die Umgebungsvariablen (`POSTGRES_PASSWORD`, `POSTGRES_USER`, `POSTGRES_DB`) und bindet `/var/lib/postgresql/data` als `./database` auf dem Host ein.
* `backend`: Baut den Service aus `../../part-1/ex-1-13/example-backend`, legt Port `8080:8080` offen, erhält die Verbindungsdaten zu `db` (`POSTGRES_HOST: db`) und wartet über `depends_on` auf `db`.

```yaml
services:
  db:
    image: postgres:13.2-alpine
    restart: unless-stopped
    volumes:
      - ./database:/var/lib/postgresql/data
    environment:
      POSTGRES_PASSWORD: example
      POSTGRES_USER: postgres
      POSTGRES_DB: postgres

  backend:
    build: ../../part-1/ex-1-13/example-backend
    ports:
      - "8080:8080"
    environment:
      POSTGRES_HOST: db
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: example
      POSTGRES_DATABASE: postgres
    depends_on:
      - db
```
# Exercise 2.10: Reverse Proxy with Nginx, Frontend, and Backend

## Ziel der Aufgabe
In Exercise 2.10 werden React-Frontend, Flask-Backend und ein Nginx-Reverse-Proxy über Docker Compose zu einem gemeinsamen Setup verbunden. Nginx lauscht auf Port `80`, liefert das Frontend über `/` aus und leitet API-Anfragen unter `/api/` an den `backend`-Service weiter, während das Modell über ein Volume (`./model:/src/model`) bereitgestellt wird.

## Umsetzung in `docker-compose.yml` und `nginx.conf`
Im Verzeichnis `exercises/part-2/ex-2-10` wurden `docker-compose.yml` und `nginx.conf` angelegt und mit einem unter `./model/model` abgelegten Keras-Modell (`128x128x3` -> Sigmoid) verknüpft, da die externen Bild-URLs aus dem Trainings-Image nicht mehr verfügbar waren:

* `frontend`: Baut den Service aus `./frontend` (`linux/amd64`) und stellt Port `3000` innerhalb des Compose-Netzwerks bereit.
* `backend`: Baut den Service aus `./backend` (`linux/amd64`), stellt Port `5000` bereit und bindet `./model` als Volume nach `/src/model` ein, damit `./model/model` beim Start geladen werden kann.
* `nginx`: Verwendet `nginx:alpine`, veröffentlicht Port `80:80`, bindet `./nginx.conf` schreibgeschützt nach `/etc/nginx/nginx.conf` ein und startet nach `frontend` sowie `backend`.

```yaml
services:
  frontend:
    build: ./frontend
    platform: linux/amd64
    expose:
      - "3000"

  backend:
    build: ./backend
    platform: linux/amd64
    volumes:
      - ./model:/src/model
    expose:
      - "5000"

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
    depends_on:
      - frontend
      - backend
```

## Exercise 2.11: Containers in development

### Ziel der Aufgabe
In Exercise 2.11 wird ein kleines eigenes Entwicklungsprojekt (`ex-2-11`) mit einem Container aufgesetzt, bei dem das lokale Verzeichnis per Bind Mount (`./:/app`) eingebunden wird, damit Änderungen am Code ohne erneutes Bauen des Images direkt im Container wirksam sind.

### Umsetzung in `app.py` und `docker-compose.yml`
Im Verzeichnis `exercises/part-2/ex-2-11` wurden ein Python-Skript (`app.py`) mit ungepufferter Ausgabe (`flush=True`) und eine `docker-compose.yml` angelegt:

* `dev-app`: Verwendet `python:3.11-slim`, setzt `/app` als `working_dir`, startet `python -u app.py` und bindet `./` als Volume nach `/app` ein.

```python
import time

while True:
    print("Dev-Container läuft – Version 1", flush=True)
    time.sleep(5)
```

```yaml
services:
  dev-app:
    image: python:3.11-slim
    working_dir: /app
    command: python -u app.py
    volumes:
      - ./:/app
```

### Starten, Testen & Beenden
```bash
cd ~/git/docker_devops/exercises/part-2/ex-2-11
docker compose up -d
docker compose logs -f
# Mit Ctrl + C die Logs verlassen und danach sauber stoppen:
docker compose down
```
