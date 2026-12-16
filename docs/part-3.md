# Part 3 – Best Practices & Deeper Container Understanding

## Inhaltsverzeichnis

* [1. Deeper understanding of containers](#1-deeper-understanding-of-containers)
* [2. Deplyoment pipelines](#2-deployment-pipelines)
* [3. Using a non-root user](#3-using-a-non-root-user)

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
Läuft ein Prozess im Container als `root`, könnte eine Anwendung im theoretischen Ernstfall (etwa durch einen Bug in Docker oder im Kernel) aus dem Container ausbrechen. Um dieses Risiko abzumildern, wird ein eigener Nicht-Root-Benutzer (`appuser`) mit `RUN useradd -m appuser` angelegt und über die `USER`-Direktive (`USER appuser`) aktiviert – ab dieser Anweisung laufen alle folgenden Befehle inklusive `ENTRYPOINT` bzw. `CMD` unter diesem Benutzer[cite: 8].

### Alternative mit `userns-remap`
Wird `root` innerhalb des Containers zwingend benötigt, lässt sich der `root`-Benutzer alternativ über `userns-remap` auf eine hohe, auf dem Host nicht existierende Benutzer-ID abbilden[cite: 8].

### Schreibrechte und Bind Mount (`/usr/videos`)
Im Beispiel mit `youtube-dl` wurde `WORKDIR` auf `/usr/videos` geändert, weil dort die heruntergeladenen Dateien landen sollen[cite: 8]. Startet man den Container ohne Bind Mount auf `/usr/videos`, schlägt das Schreiben mit `Permission denied` (`Errno 13`) fehl, da `appuser` dort keine Schreibrechte hat – abhilfe schaffen `chown` oder das Einbinden eines Verzeichnisses vom Host per Bind Mount, wie es für den vorgesehenen Betrieb gedacht ist[cite: 8, 9].

### Most used commands

| command | explain | shorthand |
| :--- | :--- | :--- |
| `useradd -m <user>` | Creates a new user account with a home directory in the image | none |
| `USER <user>` | Sets the user (and UID/GID) for subsequent instructions and container runtime | none |
