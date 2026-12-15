# Part 2 – Docker Compose

**Kurzfassung:** Mit `docker-compose.yml` werden CLI-Optionen, Builds, Volumes, Ports und Umgebungsvariablen für Container-Services gebündelt und zentral gestartet.

## Inhaltsverzeichnis

* [1. Migrating to docker compose](#1-migrating-to-docker-compose)
* [2. Web services in docker-compose](#2-web-services-in-docker-compose)

---

## 1. Migrating to docker compose

### Kernpunkte
* **Wozu Docker Compose:** Bündelt CLI-Optionen in einer `docker-compose.yml` und vereinfacht das Verwalten und Starten von Services sowie Multi-Container-Setups.
* **Wichtige Keys in `docker-compose.yml`:**
  * `version`: Syntaxversion (`> 2`, da ältere Versionen stark abweichen; in den Beispielen `'3'` bzw. `'3.5'`).
  * `services`: Definiert die Container-Dienste (z. B. `youtube-dl-ubuntu`).
  * `image`: Ziel-Image im Format `<username>/<repositoryname>`.
  * `build`: Pfad (z. B. `.` oder `ubuntu`), Objekt mit `context` und `dockerfile` oder Git-URL.
  * `volumes`: Bind Mounts im Format `location-in-host:location-in-container` (auch ohne absoluten Pfad möglich, z. B. `./:/mydir`).
  * `container_name`: Legt einen festen Containernamen fest (z. B. `youtube-dl`).
* **Befehle:**
  * `docker-compose build` / `docker-compose push`: Baut und pusht definierte Services.
  * `docker-compose run <service> <arg>`: Startet den Service einmalig und übergibt Argumente an den `ENTRYPOINT`[cite: 3, 4].

```yaml
volumes:
  - ./:/mydir
