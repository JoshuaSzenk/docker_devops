## Exercises

# Inhaltsverzeichnis – DevOps with Docker (Part 2)

* [Exercise 2.1: Volumes in docker compose](#exercise-21-volumes-in-docker-compose)
* [Exercise 2.2: Webservice with command and ports](#exercise-22-webservices-with-command-and-ports)
* [Exercise 2.3: Project with compose](#exercise-23-project-with-compose)
* [Exercise 2.4: Redis](#exercise-24-redis)
* [Exercise 2.5: Scaling](#exercise-25-scaling)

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
