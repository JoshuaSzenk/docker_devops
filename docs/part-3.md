# Part 3 – Best Practices & Deeper Container Understanding

## Inhaltsverzeichnis

* [1. Deeper understanding of containers](#1-deeper-understanding-of-containers)
* [2. Deplyoment pipelines](#2-deployment-pipelines)
* [3. Using a non-root user](#3-using-a-non-root-user)
* [4. Optimizing the image size](#4-optimizing-the-image-size)
* [5. Multi-host environments](#5-multi-host-environments)

---

## 1. Deeper understanding of containers

### Ziel des Kapitels und offene Themen
Bisher lag der Fokus darauf, Docker praktisch einzusetzen; dabei wurden Best Practices, Prozessverbesserungen und offene Themen wie Image-Wahl, Sicherheit (`root`-Nutzung) oder Multi-Host/Cluster-Betrieb zurückgestellt[cite: 2]. In Part 3 geht es darum, Best Practices und Prozesse zu verbessern, auch wenn das Verteilen auf mehrere physische Rechner den Rahmen der Schulung sprengt[cite: 2].

### Aufbau des `ubuntu`-Images und `scratch`
Das `ubuntu`-Image baut auf offiziellen *rootfs*-Tarballs von Canonical auf und startet im Dockerfile mit `FROM scratch` – einem leeren Basis-Image ohne Inhalt[cite: 2, 3]. Über `ADD` wird das Archiv `ubuntu-bionic-core-cloudimg-amd64-root.tar.gz` hinzugefügt und bei unterstützten Kompressionsformaten automatisch entpackt, ohne dass ein separater Entpackschritt nötig ist[cite: 3].

### Herkunft, Vertrauen und Verifikation
Ein Blick auf Docker Hub und verlinkte Repositories zeigt Build-Schritte (z. B. über Jenkins) und Quellen wie das Repository von Tianon Gravi – ob ein externer Build- und Veröffentlichungsprozess tatsächlich so abläuft, lässt sich von außen nicht sicher prüfen[cite: 2, 3]. Zudem gilt beim Umgang mit fremdem Code und Images grundsätzlich Vorsicht (*„You can't trust code that you did not totally create yourself.“* – Ken Thompson); bei Bedarf lassen sich Prüfsummen (*checksums*) prüfen oder Images selbst bauen, da der Build-Prozess offen ist und „offizielle“ Images nichts Magisches an sich haben[cite: 3].

### Layer-Historie mit `docker image history`
Mit `docker image history --no-trunc ubuntu:18.04` lässt sich die Historie eines heruntergeladenen Images vollständig (ohne Kürzung) anzeigen[cite: 3]. Die Einträge entsprechen den Anweisungen im Dockerfile und helfen nachzuvollziehen, woraus das Image aufgebaut ist[cite: 3].

### Most used commands

| command | explain | shorthand |
| :--- | :--- | :--- |
| `docker image history --no-trunc <image>` | Shows full layer history of an image without truncation | none |

## 2. Deployment pipelines

### Ziel und Ablauf einer Deployment-Pipeline
Eine Deployment-Pipeline automatisiert den Weg von Code-Änderungen im GitHub-Repository bis zum laufenden Container auf einem Zielrechner (lokal, Raspberry Pi oder Cloud-VM wie Hetzner)[cite: 4]. Der Ablauf greift ineinander: GitHub Actions baut bei einem Push auf `master` ein neues Image und lädt es auf Docker Hub hoch, während **Watchtower** auf dem Zielrechner regelmäßig nach neuen Image-Versionen sucht und laufende Container automatisch aktualisiert.

### GitHub Actions Workflow und Secrets
Über einen Workflow in GitHub Actions (z. B. `docker/login-action` und `docker/build-push-action`) wird das Image beim Push auf `master` gebaut, getaggt und zu Docker Hub gepusht[cite: 4]. Damit der Workflow sich anmelden kann, müssen im GitHub-Repository unter *Settings → Secrets* die Zugangsdaten `DOCKERHUB_USERNAME` und `DOCKERHUB_TOKEN` (erstellt in Docker Hub unter *Account Settings → Security*) hinterlegt werden.

### Automatisches Aktualisieren mit Watchtower
Watchtower prüft in festen Abständen (über `WATCHTOWER_POLL_INTERVAL=60` alle 60 Sekunden) auf Änderungen der verwendeten Image-Tags (z. B. `latest` oder `ubuntu:18.04`) und zieht bei einem Update automatisch das neue Image[cite: 5]. Dafür erhält Watchtower über `/var/run/docker.sock:/var/run/docker.sock` Zugriff auf den Docker-Daemon und wird über `docker-compose.yml` mit `docker-compose up` gestartet.

### Sicherheitshinweis und Stolpersteine
Da Watchtower ohne weiteres Eingreifen gepushte Images herunterlädt und startet, hat jeder mit Zugriff auf das entsprechende Docker-Hub-Image potenziell Einfluss auf den Zielrechner[cite: 5]. Außerdem versucht Watchtower standardmäßig, **jeden** laufenden Container auf dem Host zu aktualisieren, sofern man das Verhalten nicht über die Dokumentation einschränkt.

### Most used commands

| command | explain | shorthand |
| :--- | :--- | :--- |
| `docker-compose up` | Starts services defined in `docker-compose.yml` | none |
| `git push` | Pushes commits to remote and triggers GitHub Actions workflow | none |


## 3. Using a non-root user

### Risiko bei `root` und Non-Root-Benutzer
Läuft ein Prozess im Container als `root`, könnte eine Anwendung im theoretischen Ernstfall (etwa durch einen Bug in Docker oder im Kernel) aus dem Container ausbrechen. Um dieses Risiko abzumildern, wird ein eigener Nicht-Root-Benutzer (`appuser`) mit `RUN useradd -m appuser` angelegt und über die `USER`-Direktive (`USER appuser`) aktiviert – ab dieser Anweisung laufen alle folgenden Befehle inklusive `ENTRYPOINT` bzw. `CMD` unter diesem Benutzer.

### Alternative mit `userns-remap`
Wird `root` innerhalb des Containers zwingend benötigt, lässt sich der `root`-Benutzer alternativ über `userns-remap` auf eine hohe, auf dem Host nicht existierende Benutzer-ID abbilden.

### Schreibrechte und Bind Mount (`/usr/videos`)
Im Beispiel mit `youtube-dl` wurde `WORKDIR` auf `/usr/videos` geändert, weil dort die heruntergeladenen Dateien landen sollen[cite: 8]. Startet man den Container ohne Bind Mount auf `/usr/videos`, schlägt das Schreiben mit `Permission denied` (`Errno 13`) fehl, da `appuser` dort keine Schreibrechte hat – abhilfe schaffen `chown` oder das Einbinden eines Verzeichnisses vom Host per Bind Mount, wie es für den vorgesehenen Betrieb gedacht ist.

### Most used commands

| command | explain | shorthand |
| :--- | :--- | :--- |
| `useradd -m <user>` | Creates a new user account with a home directory in the image | none |
| `USER <user>` | Sets the user (and UID/GID) for subsequent instructions and container runtime | none |

## 4. Optimizing the image size

### Warum kleinere Images wichtig sind
Je größer ein Image ist, desto größer ist auch die potenzielle Angriffsfläche (und desto mehr Speicher/Bandbreite wird verbraucht)[cite: 7]. Mit `docker image history <image>` lässt sich nachvollziehen, wie viel Größe einzelne Layer hinzufügen und woher die Megabytes kommen.

### Layer bündeln und Aufräumen im `RUN`-Schritt
* Mehrere `RUN`-Befehle mit `&&` zu einem einzigen Layer zusammenfassen, um Layer-Overhead zu reduzieren (im Beispiel von `209MB` auf `207MB`, wobei der `RUN`-Layer allein zunächst `76.7MB` ausmacht).
* Paketlisten mit `rm -rf /var/lib/apt/lists/*` im selben `RUN`-Schritt löschen – das drückt den `RUN`-Layer auf `45.6MB`[cite: 8].
* Nur zur Installation/Beschaffung genutzte Pakete wie `curl` danach mit `apt-get purge -y --auto-remove curl` wieder entfernen (`34.9MB` `RUN`-Layer).
* **Stolperstein (`ca-certificates`):** `--auto-remove` räumt auch Abhängigkeiten ab, die `curl` mitgebracht hat – darunter `ca-certificates`. Ohne `ca-certificates` schlägt ein HTTPS-Download bei `youtube-dl` mit einem SSL-Zertifikatsfehler (`<urlopen error [SSL: CERTIFICATE_V...`) fehl. Installiert man `ca-certificates` (zieht `openssl` nach) im selben `RUN`-Befehl vor dem `purge` von `curl`, läuft es wieder und das Gesamtimage liegt bei `168MB` (`36.9MB` im `RUN`-Layer)[cite: 9].
* *(Randnotiz:* Paketversionen lassen sich bei Bedarf pinnen, z. B. `curl=1.2.3`, was Reproduzierbarkeit erhöht, aber bei veralteten Paketen Sicherheitsrisiken bergen kann.*)*

### Alpine Linux und Tagging
* Das Ubuntu-Basisimage trägt mit rund `113MB` den größten Teil zur Image-Größe bei; `alpine:3.13` startet bei ca. `4MB` und nutzt `musl` sowie `busybox` statt `glibc` (funktioniert für viele, aber nicht für alle Programme).
* In `Dockerfile.alpine` wird über `apk add --no-cache` installiert und mit `apk del` aufgeräumt; statt `useradd` gibt es dort `adduser -D userapp`.
* Damit sinkt das `youtube-dl`-Image auf ca. `45.1MB` (`39.4MB` `RUN`-Layer).
* Über Tags wie `:alpine-3.13` lassen sich Varianten parallel veröffentlichen, ohne das bisherige Image zu überschreiben; pusht man auf `:latest`, zeigt `:latest` immer nur auf den jeweils zuletzt gepushten Stand (unabhängig von der Basis-Distribution).

### Multi-stage builds und `scratch`
* **Multi-stage builds** trennen Build-Werkzeuge von der Laufzeitumgebung: Im Beispiel baut eine `ruby:3`-Stage (`AS build-stage`) mit `jekyll` die statische Seite (`/usr/app/_site/`), und ein zweites `FROM nginx:1.19-alpine` kopiert nur das Ergebnis per `COPY --from=build-stage` nach `/usr/share/nginx/html`.
* So bleibt das fertige Image deutlich schlanker als das Build-Image, weil Ruby/Jekyll gar nicht erst im finalen Image landen.
* `FROM scratch` beginnt komplett leer ohne alles, was nicht explizit hinzugefügt wird, und ist oft die sicherste Option, wenn die Anwendung eigenständig bzw. gezielt aufgebaut ist.

### Most used commands

| command | explain | shorthand |
| :--- | :--- | :--- |
| `docker image history <image>` | Shows layer sizes and instructions of an image | none |
| `docker build -t <img:tag> -f <file> .` | Builds an image using a specific Dockerfile (e.g. `Dockerfile.alpine`) | none |
| `docker image tag <src> <dst>` | Tags an existing image under an additional repository/tag name | `docker tag` |
| `docker image push <repo:tag>` | Uploads a tagged image to a registry such as Docker Hub | none |

## 5. Multi-host environments

### Wann Docker Compose nicht mehr reicht
Sobald Anwendungen über mehrere Hosts hinweg automatisch deployt, skaliert und verwaltet werden müssen, reicht Docker Compose allein nicht mehr aus.

### Werkzeuge für Multi-Host-Setups
* **Docker swarm mode:** Direkt in Docker eingebaut (`docker swarm`), macht aus mehreren Docker-Hosts einen virtuellen Host und ist der leichteste Einstieg.
* **Docker Swarm (separates Produkt):** Nicht mit *swarm mode* verwechseln; wurde Ende 2019 von Docker getrennt und an Mirantis verkauft. Nach anfänglichen Plänen zur Einstellung wird es ohne festes Enddatum weiterentwickelt.
* **Kubernetes:** De-facto-Standard für große Multi-Host-Umgebungen mit starker Anpassbarkeit und großem Ökosystem, dafür aber steilerer Lernkurve.
* **Wahl nach Größe:** Für kleine Projekte mit 2–3 Hosts lohnt sich Kubernetes oft weniger als in Clustern mit Hunderten Hosts.
* **Einstieg & Betrieb:** Zum Ausprobieren eignen sich `k3s` (schlanke Distribution) und `k3d` (Kubernetes in Containern ohne Kreditlimits); produktiv laufen Cluster meist als Managed Service wie GKE oder Amazon EKS.
