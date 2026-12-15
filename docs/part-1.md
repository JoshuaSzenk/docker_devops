# Part 1 – Docker Basics

## Inhaltsverzeichnis

* [1. Definitions and basic concepts](#1-definitions-and-basic-concepts)
* [2. Running and stopping containers](#2-running-and-stopping-containers)
* [3. In-depth dive to images](#3-in-depth-dive-to-images)
* [4. Defining start conditions for the container](#4-defining-start-conditions-for-the-container)
* [5. Interacting with the container via volumes and ports](#5-interacting-with-the-container-via-volumes-and-ports)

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

## 4. Defining start conditions for the container

**Kurzfassung:** Statt Änderungen direkt ins `Dockerfile` zu raten, werden Befehle zuerst interaktiv im Container getestet, anschließend mit `WORKDIR`, `ENV`, `ENTRYPOINT` und `CMD` sauber ins Image gegossen und erzeugte Dateien bei Bedarf mit `docker diff` sowie `docker cp` aus dem Container geholt.

### Kernkonzepte

* **Interaktives Austesten vor dem Build:** Mit `docker run -it ubuntu:18.04` lassen sich Pakete (`curl`, `python`), Rechte (`chmod a+rx`) und Fehler direkt testen, bevor sie ins `Dockerfile` wandern.
* **Umgebungsvariable & Arbeitsverzeichnis:** `ENV LC_ALL=C.UTF-8` speichert die Locale dauerhaft im Image (vermeidet Encoding-Warnungen), und `WORKDIR /mydir` legt das Arbeitsverzeichnis (z. B. für Downloads) fest.
* **`ENTRYPOINT` vs. `CMD`:** `ENTRYPOINT` bestimmt das Hauptprogramm, das beim Start ausgeführt wird; `CMD` liefert Standard-Argumente dafür (und lässt sich bei `docker run` leicht überschreiben).
* **Exec-Form vs. Shell-Form:** Die Exec-Form (`["prog", "arg"]`) führt den Befehl direkt aus, während die Shell-Form (`prog arg`) den Befehl über `/bin/sh -c` ausführt.
* **Dateien aus dem Container holen:** Mit `docker container ls -a --last 3` Container prüfen, mit `docker diff <name>` Änderungen sehen und mit `docker cp "<name>:/pfad/datei" .` Dateien lokal kopieren (langfristig aber noch nicht die ideale Lösung, weil Daten sonst im Container liegen).

```dockerfile
FROM ubuntu:18.04
# FROM: Basis-Image für den Container.

WORKDIR /mydir
# WORKDIR: Setzt /mydir als Arbeitsverzeichnis und Ziel für Downloads.

RUN apt-get update && apt-get install -y curl python && curl -L [https://yt-dl.org/downloads/latest/youtube-dl](https://yt-dl.org/downloads/latest/youtube-dl) -o /usr/local/bin/youtube-dl && chmod a+rx /usr/local/bin/youtube-dl
# RUN: Installiert Abhängigkeiten und youtube-dl samt Ausführungsrechten im Image.

ENV LC_ALL=C.UTF-8
# ENV: Setzt die Zeichenkodierung/Locale dauerhaft in der Container-Umgebung.

ENTRYPOINT ["/usr/local/bin/youtube-dl"]
# ENTRYPOINT: Legt youtube-dl als festes Hauptprogramm fest, an das Argumente aus CMD oder "docker run" angehängt werden.
```

```bash
docker build -t youtube-dl .
# docker build: Baut das Image mit dem Tag "youtube-dl" aus dem aktuellen Ordner.

docker run youtube-dl [https://imgur.com/JY5tHqr](https://imgur.com/JY5tHqr)
# docker run: Führt ENTRYPOINT mit der übergebenen URL als Argument aus.

docker container ls -a --last 3
# docker container ls -a --last 3: Zeigt die letzten 3 Container inklusive gestoppter Container an.

docker diff determined_elion
# docker diff: Zeigt hinzugefügte (A) und geänderte (C) Dateien im Container-Dateisystem.

docker cp "determined_elion:/mydir/Imgur-JY5tHqr.mp4" .
# docker cp: Kopiert die Datei aus dem Container in das aktuelle Verzeichnis auf dem Host.
```

## 5. Interacting with the container via volumes and ports

**Kurzfassung:** Mit Volumes/Bind Mounts (`-v`) bleiben Daten aus Containern dauerhaft auf dem Host erhalten und lassen sich teilen; mit `EXPOSE` und `-p` werden Container-Ports für Verbindungen erreichbar gemacht.

### Kernkonzepte

* **Bind Mounts (`-v`):** Verknüpft ein Verzeichnis oder eine Datei vom Host mit einem Pfad im Container, damit Dateien nach dem Stoppen des Containers nicht verloren gehen und Änderungen sofort sichtbar sind.
* **Einzelne Datei einbinden:** Über `-v $(pwd)/material.md:/mydir/material.md` lässt sich gezielt eine Datei mounten (fehlt eine Ziel-Datei, entsteht ein Ordner).
* **`localhost` / `127.0.0.1`:** Zeigt immer auf das eigene Ziel – im Container auf den Container selbst, auf dem Host auf den eigenen Rechner.
* **`EXPOSE` vs. `-p`:** `EXPOSE <port>` gibt im `Dockerfile` an, welchen Port die Anwendung nutzt; `-p <host-port>:<container-port>` veröffentlicht den Port wirklich nach außen (ohne Host-Port vergibt Docker einen freien Port, z. B. `-p 4567 app-in-port`, auch mit `/udp` möglich).
* **Port-Sicherheit:** `-p 3456:3000` öffnet den Port standardmäßig über `0.0.0.0`; `-p 127.0.0.1:3456:3000` erlaubt Zugriffe nur lokal von deinem eigenen Rechner.

```dockerfile
EXPOSE 8080
# EXPOSE: Dokumentiert im Dockerfile, dass die Anwendung im Container auf Port 8080 lauscht.
```

```bash
docker run -v "$(pwd):/mydir" youtube-dl [https://imgur.com/JY5tHqr](https://imgur.com/JY5tHqr)
# docker run -v: Bindet das aktuelle Host-Verzeichnis als /mydir in den Container ein, damit Downloads auf dem Host bleiben.

docker run -p 4567 app-in-port
# docker run -p <container-port>: Veröffentlicht Container-Port 4567 und lässt Docker automatisch einen freien Host-Port wählen.

docker run -p 127.0.0.1:3456:3000 app-in-port
# docker run -p 127.0.0.1:...: Leitet Host-Port 3456 nur lokal (127.0.0.1) auf Container-Port 3000 weiter statt auf alle Schnittstellen (0.0.0.0).
```

## Kurzzusammenfassung: Part 1

* **Images & Container:** Images sind unveränderliche Layer-Vorlagen (`docker build`), Container sind laufende oder gestoppte Instanzen davon (`docker run`).
* **Steuerung & Logs:** `-it` (interaktiv + Terminal), `-d` (Hintergrund), `--rm` (automatisch löschen nach Ende); `docker logs -f` für Logs, `docker exec -it ... bash` für eine zusätzliche Shell, `docker stop` / `docker kill` / `docker rm` zum Beenden und Aufräumen.
* **Eigene Images (`Dockerfile`):** Erst interaktiv testen, dann reproduzierbar mit `FROM`, `WORKDIR`, `COPY`, `RUN`, `ENV`, `ENTRYPOINT` und `CMD` bauen; feste Tags statt `latest` verwenden.
* **Volumes & Ports:** Bind Mounts (`-v`) sichern und teilen Dateien auf dem Host; `EXPOSE` dokumentiert Ports, `-p` veröffentlicht sie (mit `127.0.0.1:...` nur lokal erreichbar).
