# Part 1 – Docker Basics

## Inhaltsverzeichnis

* [1. Definitions and basic concepts](#1-definitions-and-basic-concepts)
* [2. Running and stopping containers](#2-running-and-stopping-containers)
* [3. In-depth dive to images](#3-in-depth-dive-to-images)

---

## 1. Definitions and basic concepts

### DevOps und Kursfokus
DevOps verbindet Entwicklung (*Dev*) und Betrieb (*Ops*): Release, Konfiguration und Monitoring liegen näher am Entwicklerteam, mit Fokus auf Zusammenarbeit, CI, Qualitätssicherung und automatisiertem Deployment. In der Schulung geht es ums Verpacken, Ausliefern und Konfigurieren bestehender Anwendungen (inkl. Docker, Redis und Postgres), nicht ums Neuentwickeln von Software.

### Docker und Vorteile von Containern
Docker verpackt Anwendungen samt Abhängigkeiten in isolierte Container. Das reduziert *"works on my machine"*-Probleme, trennt unterschiedliche Laufzeitumgebungen voneinander, erleichtert lokale Dienste und hilft beim Skalieren.

### Container vs. Virtual Machines
VMs bringen über einen Hypervisor ein eigenes Gast-Betriebssystem mit, während Container den Kernel des Host-Systems über Docker teilen – dadurch sind sie schlanker und fast so schnell wie nativ. Da Docker auf Linux-Kerneln basiert, laufen macOS und Windows über zusätzliche Hilfslösungen im Hintergrund; VMs selbst sind im Kurs kein Thema.

### Erster Container mit `docker container run`
Mit `docker container run hello-world` kontaktiert der Docker-Client den Docker-Daemon, lädt das Image bei Bedarf von Docker Hub herunter, erzeugt einen Container daraus und gibt dessen Ausgabe aus. Ist das Image schon lokal vorhanden, wird der Download übersprungen; beim Laden aus dem Internet gilt es grundsätzlich, Quellen und ausgeführte Befehle im Blick zu behalten.

### Images, Container und Dockerfile
Ein Image ist eine unveränderliche (*immutable*) Datei aus Layers, die über ein `Dockerfile` (`FROM`, `RUN`, `CMD`) und `docker image build` gebaut wird[cite: 8]. Ein Container ist eine isolierte Instanz eines Images und kann über definierte Methoden (z. B. TCP/UDP) kommunizieren.

### Lebenszyklus, Löschen und Aufräumen
Mit `-d` startet ein Container *detached* im Hintergrund. Vor dem Löschen eines Images (`docker image rm`) müssen zugehörige Container entfernt sein (`docker container rm`, ggf. per ID-Präfix, Name oder `--force` bei laufenden Containern; vorher stoppen mit `docker container stop`). Zum Aufräumen dienen `docker container prune`, `docker image prune` und `docker system prune`.

### Most used commands

| command | explain | shorthand |
| :--- | :--- | :--- |
| `docker image ls` | Lists all images | `docker images` |
| `docker image rm <image>` | Removes an image | `docker rmi` |
| `docker image pull <image>` | Pulls image from a docker registry | `docker pull` |
| `docker container ls -a` | Lists all containers | `docker ps -a` |
| `docker container run <image>` | Runs a container from an image | `docker run` |
| `docker container rm <container>` | Removes a container | `docker rm` |
| `docker container stop <container>` | Stops a container | `docker stop` |
| `docker container exec <container>` | Executes a command inside the container | `docker exec` |

Für alle Befehle lässt sich bei Containern ID oder Name und bei Images ebenfalls der Name/die ID verwenden; Kurzformen (*shorthands*) können ebenfalls genutzt werden.

## 2. Running and stopping containers

### Wichtige Flags beim Starten (`docker run`)
* **`-t` (TTY):** Erstellt ein Pseudo-Terminal für den Container.
* **`-i` (Interactive):** Leitet `STDIN` (deine Tastatureingaben) an den Container weiter – kombiniert meistens als **`-it`**.
* **`-d` (Detached):** Startet den Container im Hintergrund.
* **`--name <name>`:** Vergibt einen festen Namen, um den Container leichter anzusprechen.
* **`--rm`:** Löscht den Container automatisch, sobald er beendet wird (verhindert Datenmüll; danach kein `docker start` mehr möglich).

### Logs, Anhängen und Befehle im Container
* **Logs verfolgen:** `docker logs -f <container>` zeigt laufende Ausgaben live an.
* **Anhängen (`attach`):** `docker attach <container>` verbindet dich mit dem Hauptprozess (`STDOUT`). Mit `Ctrl + C` beendest du den Prozess (und stoppst den Container), außer du nutzt `--no-stdin` oder löst dich sauber mit `Ctrl + P` dann `Ctrl + Q`.
* **Neuen Prozess starten (`exec`):** `docker exec -it <container> bash` öffnet eine zusätzliche Shell im laufenden Container, ohne den Hauptprozess zu stören.

### Pausieren, Stoppen, Killen und Löschen
* **`docker pause <container>` / `docker unpause <container>`:** Friert Prozesse temporär ein und setzt sie fort, ohne den Container zu stoppen.
* **`docker stop <container>`:** Sendet erst `SIGTERM` und nach einer Wartezeit `SIGKILL`.
* **`docker kill <container>`:** Beendet den Container sofort per `SIGKILL` (schneller, wenn ein Prozess auf `SIGTERM` nicht reagiert).
* **`docker rm <container>`:** Löscht einen gestoppten Container (`docker rm --force` entspricht `kill` + `rm` in einem Schritt).

### Befehlsübersicht

| Befehl | Was er macht |
| :--- | :--- |
| `docker run -it ubuntu` | Startet interaktiv einen Ubuntu-Container mit Terminal (`TTY` + `STDIN`) und öffnet eine Shell. |
| `docker run -d -it --name looper ubuntu sh -c 'while true; do date; sleep 1; done'` | Startet im Hintergrund (`-d`) interaktiv (`-it`) den benannten Container `looper`, der jede Sekunde das Datum ausgibt. |
| `docker logs -f looper` | Zeigt die Ausgaben (`STDOUT`) von `looper` live an und folgt neuen Zeilen (`-f`). |
| `docker pause looper` | Friert die laufenden Prozesse in `looper` vorübergehend ein, ohne den Container zu beenden. |
| `docker unpause looper` | Setzt die eingefrorenen Prozesse in `looper` wieder fort. |
| `docker attach --no-stdin looper` | Hängt sich an den Hauptprozess von `looper`, ohne `STDIN` zu verbinden (schützt bei `Ctrl + C` vor ungewolltem Stoppen). |
| `docker exec -it looper bash` | Startet eine zusätzliche Bash-Shell in `looper`, während der Hauptprozess weiterläuft. |
| `docker kill looper` | Beendet `looper` sofort per `SIGKILL` ohne lange Wartezeit. |
| `docker rm looper` | Löscht den gestoppten Container `looper`. |
| `docker run -d --rm -it --name looper-it ubuntu sh -c 'while true; do date; sleep 1; done'` | Startet `looper-it` im Hintergrund und löscht den Container nach dem Beenden automatisch (`--rm`). |

## 3. In-depth dive to images

### Registries, Tags & Layers
* Standardmäßig zieht Docker Images vom Docker Hub (`docker.io/library/<image>:<tag>`), alternativ auch von anderen Registries wie `quay.io` (ggf. mit explizitem Tag).
* Mit `docker search` lassen sich Images auf dem Docker Hub finden und u. a. anhand von `OFFICIAL` (`[OK]`) oder `AUTOMATED` (`[OK]`) einschätzen.
* Tags (`:18.04`, `:latest`, `:v2`) versionieren Images; `docker tag` setzt lokal zusätzliche Namen/Tags auf dasselbe Image, `docker images` listet lokale Images auf.
* Images bestehen aus Layers, die parallel geladen werden und den Build-Cache nutzen.

### Eigene Images bauen (`Dockerfile`)
* Feste Basis-Versionen (z. B. `alpine:3.13`) verhindern unerwartete Breaking Changes und helfen beim Nachverfolgen von Sicherheitslücken.
* Zentrale Anweisungen: `FROM` (Basis-Image), `WORKDIR` (Arbeitsverzeichnis), `COPY` (Dateien kopieren), `RUN` (Befehl beim Build ausführen, z. B. `chmod +x` oder `touch`), `CMD` (Standardbefehl beim Starten, überschreibbar bei `docker run`)
* `docker cp`, `docker diff` (`A` = added, `D` = deleted, `C` = changed) und `docker commit` zeigen Container-Änderungen – im Alltag sind Änderungen im `Dockerfile` aber nachhaltiger und versionskontrollierbar.

### Wichtige Befehle
```bash
docker search hello-world                      # Sucht auf dem Docker Hub
docker pull quay.io/nordstrom/hello-world:2.0  # Lädt Image von anderer Registry mit Tag
docker tag ubuntu:18.04 fav_distro:bionic      # Setzt lokal einen zusätzlichen Tag
docker images                                  # Zeigt lokale Images inkl. Größe[cite: 8]

chmod +x hello.sh && ./hello.sh              # Macht Skript ausführbar und testet es lokal
docker build . -t hello-docker                 # Baut Image aus Dockerfile im aktuellen Ordner
docker run hello-docker                        # Startet Container mit CMD aus Dockerfile
docker run -it hello-docker sh                 # Überschreibt CMD mit interaktiver sh-Shell
docker cp ./additional.txt <container>:/usr/src/app/  # Kopiert Datei in Container
docker diff <container>                        # Zeigt Dateisystem-Änderungen (A/D/C)
docker commit <container> hello-docker-additional     # Macht aus Container ein neues Image
docker build . -t hello-docker:v2 && docker run hello-docker:v2 ls  # Baut v2 und prüft Dateien
```