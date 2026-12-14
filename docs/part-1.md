# Part 1 – Docker Basics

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
