# Part 2 – Docker Compose

## Inhaltsverzeichnis

* [1. Migrating to docker compose](#1-migrating-to-docker-compose)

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
