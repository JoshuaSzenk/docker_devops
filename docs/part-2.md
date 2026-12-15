# Part 2 – Docker Compose

## Inhaltsverzeichnis

* [1. Migrating to docker compose](#1-migrating-to-docker-compose)
* [2. Docker networking](#chapter-2-docker-networking)

---

## 1. Migrating to docker compose

### Kernpunkte
* **Wozu Docker Compose:** Bündelt CLI-Optionen in einer `docker-compose.yml` und vereinfacht das Verwalten und Starten von Services sowie Multi-Container-Setups.
* **Wichtige Keys in `docker-compose.yml`:**
  * `version`: Syntaxversion (`> 2`, da ältere Versionen stark abweichen; in den Beispielen `'3'` bzw. `'3.5'`).
  * `services`: Definiert die Container-Dienste (z. B. `youtube-dl-ubuntu`, `whoami` oder `backend`).
  * `image`: Ziel-Image (`<username>/<repositoryname>` bzw. fertiges Image wie `jwilder/whoami`).
  * `build`: Pfad (z. B. `.` oder `ubuntu`), Objekt mit `context` und `dockerfile` oder Git-URL.
  * `volumes`: Bind Mounts im Format `location-in-host:location-in-container` (auch ohne absoluten Pfad möglich, z. B. `./:/mydir`).
  * `container_name`: Legt einen festen Containernamen fest (z. B. `youtube-dl`).
  * `ports`: Veröffentlicht/mappt Ports zwischen Host und Container (z. B. `8000:8000`).
  * `environment`: Übergibt Umgebungsvariablen an Container als `VARIABLE=VALUE` oder ohne Wert (`VARIABLE`) aus der Host-Umgebung.
* **HTTP-Services (`whoami`) & Port-Freigabe:**
  * `jwilder/whoami` ist ein einfacher HTTP-Dienst, der die Container-ID (Hostname) zurückgibt.
  * Erst per CLI testen (`docker container run -d -p 8000:8000 jwilder/whoami`, per Browser oder `curl localhost:8000` prüfen) und danach mit `docker container stop` sowie `docker container rm` entfernen, damit Port `8000` nicht blockiert bleibt.
  * Danach dieselbe Konfiguration in `whoami/docker-compose.yml` abbilden und mit `docker-compose up -d` im Hintergrund starten.
* **Befehle:**
  * `docker-compose build` / `docker-compose push`: Baut und pusht definierte Services.
  * `docker-compose run <service> <arg>`: Startet den Service einmalig und übergibt Argumente an den `ENTRYPOINT`.
  * `docker-compose up -d`: Startet Services im Hintergrund (belegt definierte Ports bis zum Stoppen/Entfernen).
  * `curl localhost:8000`: Prüft den laufenden HTTP-Dienst auf Port `8000`[cite: 3, 4, 5, 8].

```bash
docker-compose build
docker-compose push
docker-compose run youtube-dl-ubuntu [https://imgur.com/JY5tHqr](https://imgur.com/JY5tHqr)
docker-compose up -d
curl localhost:8000
```

## Chapter 2: Docker networking 

### Docker networking
* Container in einer gemeinsamen `docker-compose.yml` werden automatisch in ein gemeinsames Netzwerk mit internem DNS gestellt und können sich über ihren Service-/Containernamen erreichen (z. B. `webapp-helper:3000`)[cite: 13].
* Interne Kommunikation über das Docker-Netzwerk erfordert nicht, Ports nach außen (`ports:`) freizugeben – interne Dienste wie Redis oder eine Datenbank sollten aus Sicherheitsgründen nicht unnötig nach außen geöffnet werden[cite: 13].
* Netzwerke lassen sich auch explizit definieren (`networks:`) und über `external: true` mit `name:` über verschiedene `docker-compose.yml`-Dateien hinweg teilen; `default` kann ebenfalls als `external` konfiguriert werden[cite: 14].

```yaml
services:
  db:
    image: postgres:13.2-alpine
    networks:
      - database-network

networks:
  database-network:
    name: database-network
```

```yaml
services:
  db:
    image: backend-image
    networks:
      - database-network

networks:
  database-network:
    external:
      name: database-network
```

```yaml
services:
  db:
    image: backend-image

networks:
  default:
    external:
      name: database-network
```

### Scaling & Reverse Proxy (`nginx-proxy`)
* Mit `--scale <service>=<anzahl>` lassen sich mehrere Instanzen eines Services starten; ein fester Host-Port (`8000:8000`) führt dabei zu einem Port-Konflikt, während nur der Container-Port (`- 8000`) Docker automatisch freie Host-Ports zuweisen lässt[cite: 15].
* Über `docker compose port --index <n> <service> <container_port>` lassen sich die zugewiesenen Host-Ports auslesen[cite: 15].
* Ein `nginx-proxy` mit gemountetem `/var/run/docker.sock:/tmp/docker.sock:ro` leitet Anfragen anhand von `VIRTUAL_HOST` (z. B. `*.colasloth.com` -> `127.0.0.1`) und optional `VIRTUAL_PORT` (falls nicht per `EXPOSE` im Image gesetzt) an die passenden Container bzw. skalierten Instanzen weiter[cite: 16, 17].

```yaml
services:
  whoami:
    image: jwilder/whoami
    environment:
      - VIRTUAL_HOST=whoami.colasloth.com

  hello:
    image: nginx:1.19-alpine
    volumes:
      - ./hello.html:/usr/share/nginx/html/index.html:ro
    environment:
      - VIRTUAL_HOST=hello.colasloth.com

  world:
    image: nginx:1.19-alpine
    volumes:
      - ./world.html:/usr/share/nginx/html/index.html:ro
    environment:
      - VIRTUAL_HOST=world.colasloth.com

  proxy:
    image: jwilder/nginx-proxy
    volumes:
      - /var/run/docker.sock:/tmp/docker.sock:ro
    ports:
      - 80:80
```

```bash
echo "hello" > hello.html
echo "world" > world.html
docker compose up -d --scale whoami=3
docker compose port --index 1 whoami 8000
curl whoami.colasloth.com
curl hello.colasloth.com
curl world.colasloth.com
docker compose down
```

