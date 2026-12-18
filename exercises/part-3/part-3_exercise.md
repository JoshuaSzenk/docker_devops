## Exercises

# Inhaltsverzeichnis – DevOps with Docker (Part 3)

* [Exercise 3.1: A deployment pipeline to Heroku](#exercise-31-a-deployment-pipeline-to-heroku)
* [Exercise 3.2: Building images inside of a container](#exercise-32-building-images-inside-of-a-container)
* [Exercise 3.3: Non-root user for Frontend and Backend](#exercise-33-non-root-user-for-frontend-and-backend)
* [Exercise 3.4: Image size optimization for Frontend and Backend](#exercise-34-image-size-optimization-for-frontend-and-backend)
* [Exercise 3.5: Alpine variants for Frontend and Backend](#exercise-35-alpine-variants-for-frontend-and-backend)
* [Exercise 3.6: Multi-stage builds for Frontend and Backend](#exercise-36-multi-stage-builds-for-frontend-and-backend)
* [Exercise 3.7: Optimizing an existing Dockerfile](#exercise-37-optimizing-an-existing-dockerfile-ex-1-11)
* [Exercise 3.8: Kubernetes](#exercise-38-kubernetes)

---

## Exercise 3.1: A deployment pipeline to Heroku

### Aufgabe & Hinweis
* Eine automatisierte Deployment-Pipeline mit GitHub, GitHub Actions und Heroku für eine containerisierte Webanwendung aufbauen.
* In diesem Durchlauf bewusst übersprungen, da keine Registrierung/Einrichtung auf Heroku vorgenommen werden soll (alternativ lassen sich Images über GitHub Actions auf Docker Hub pushen).

### Befehle & Konfiguration
```yaml
name: Deploy Container to Heroku

on:
  push:
    branches:
      - main

jobs:
  deploy:
    runs-on: ubuntu-latest
    env:
      HEROKU_API_KEY: ${{ secrets.HEROKU_API_KEY }}
      HEROKU_APP_NAME: ${{ secrets.HEROKU_APP_NAME }}
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Install Heroku CLI
        run: curl [https://cli-assets.heroku.com/install.sh](https://cli-assets.heroku.com/install.sh) | sh

      - name: Login to Heroku Container Registry
        run: heroku container:login

      - name: Push and release container to Heroku
        run: |
          heroku container:push web --app "$HEROKU_APP_NAME"
          heroku container:release web --app "$HEROKU_APP_NAME"
```

## Exercise 3.2: Building images inside of a container

### Aufgabe & Ergebnis
* Einen eigenen Build-Service als Container (`my-builder`) gebaut, der über den gemounteten `/var/run/docker.sock` des Hosts ein GitHub-Repository klont, das `Dockerfile` im Root baut und das Image optional auf Docker Hub pusht.
* `build.sh` und `Dockerfile` in `exercises/part-3/ex-3-2` angelegt, damit der Build-Prozess reproduzierbar und ohne manuelle Schritte im Container läuft.
* `DOCKER_HOST=unix:///var/run/docker.sock` und `DOCKER_BUILDKIT=0` in `build.sh` gesetzt und auf den Mount von `$HOME/.docker` verzichtet, weil Docker im Container sonst auf den macOS-Socket (`~/.docker/run/docker.sock`) zugreifen wollte und das `buildx`-Plugin fehlte.
* `git clone --depth 1` genutzt, um nur den aktuellen Stand schnell zu laden, und `.git` vor dem Build gelöscht, damit unnötige Git-Dateien nicht in den Build-Kontext wandern.
* Den Testlauf mit `https://github.com/docker-hy/docker-hy.github.io.git` und dem Ziel-Image `joshuaszenk/coursepage:test` erfolgreich durchgeführt (`Successfully built 0e4e197042d7`).

### Befehle
```bash
mkdir -p ~/git/docker_devops/exercises/part-3/ex-3-2
cd ~/git/docker_devops/exercises/part-3/ex-3-2

cat << 'EOF' > build.sh
#!/usr/bin/env bash
set -euo pipefail

export DOCKER_HOST=unix:///var/run/docker.sock
export DOCKER_BUILDKIT=0

REPO_URL="${1:?Usage: $0 <github-repo-url> <dockerhub-image>}"
IMAGE_NAME="${2:?Usage: $0 <github-repo-url> <dockerhub-image>}"

WORKDIR="/tmp/repo-build"
rm -rf "$WORKDIR"
git clone --depth 1 "$REPO_URL" "$WORKDIR"
rm -rf "$WORKDIR/.git"

if [[ -n "${DOCKER_USER:-}" && -n "${DOCKER_PASS:-}" ]]; then
  echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
fi

docker build -t "$IMAGE_NAME" "$WORKDIR"

if [[ -n "${DOCKER_USER:-}" && -n "${DOCKER_PASS:-}" ]]; then
  docker push "$IMAGE_NAME"
fi
EOF

cat << 'EOF' > Dockerfile
FROM alpine:3.20

RUN apk add --no-cache bash git docker-cli

COPY build.sh /usr/local/bin/build.sh
RUN chmod +x /usr/local/bin/build.sh

ENTRYPOINT ["/usr/local/bin/build.sh"]
EOF

docker build -t my-builder .
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  my-builder [https://github.com/docker-hy/docker-hy.github.io.git](https://github.com/docker-hy/docker-hy.github.io.git) joshuaszenk/coursepage:test
```

## Exercise 3.3: Non-root user for Frontend and Backend

### Aufgabe & Ergebnis
* Die `Dockerfiles` für `example-frontend` (`exercises/part-1/ex-1-12/example-frontend/Dockerfile`) und `example-backend` (`exercises/part-1/ex-1-13/example-backend/Dockerfile`) so angepasst, dass beide Container ihre Prozesse als Non-Root-Benutzer (`appuser`) starten.
* In beiden `Dockerfiles` mit `useradd -m appuser` den Benutzer angelegt, mit `chown -R appuser /usr/src/app` die Besitzrechte am Arbeitsverzeichnis gesetzt und über `USER appuser` auf den Non-Root-Benutzer gewechselt.
* Beide Images neu gebaut (`ex-frontend-nonroot`, `ex-backend-nonroot`) sowie Benutzer-ID (`uid=1001` bzw. `uid=1000`, jeweils `appuser`) und Erreichbarkeit (`/ping` mit `pong` und Frontend mit HTTP `200`) verifiziert.

### Befehle & Ergebnis
```bash
cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend/Dockerfile
FROM node:16

WORKDIR /usr/src/app

COPY . .

ENV REACT_APP_BACKEND_URL=http://localhost:8080

RUN npm install && npm run build && npm install -g serve \
    && useradd -m appuser \
    && chown -R appuser /usr/src/app

USER appuser

EXPOSE 5000

CMD ["serve", "-s", "-l", "5000", "build"]
EOF

cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend/Dockerfile
FROM golang:1.16

WORKDIR /usr/src/app

COPY . .

ENV REQUEST_ORIGIN=http://localhost:5000

RUN go build \
    && useradd -m appuser \
    && chown -R appuser /usr/src/app

USER appuser

EXPOSE 8080

CMD ["./server"]
EOF

docker build -t ex-frontend-nonroot ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend
docker build -t ex-backend-nonroot ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend

docker run --rm --entrypoint id ex-frontend-nonroot
docker run --rm --entrypoint id ex-backend-nonroot

# Ergebnis:
# uid=1001(appuser) gid=1001(appuser) groups=1001(appuser)
# uid=1000(appuser) gid=1000(appuser) groups=1000(appuser)
# Backend /ping -> pong | Frontend -> HTTP 200 (Accepting connections at http://localhost:5000)
```

## Exercise 3.4: Image size optimization for Frontend and Backend

### Aufgabe & Ergebnis
* Vorher-Größen von `ex-frontend-nonroot` (`2.07GB` Disk Usage / `474MB` Content Size) und `ex-backend-nonroot` (`1.38GB` Disk Usage / `347MB` Content Size) ermittelt.
* In beiden `Dockerfiles` die Schritte mit `&&` gebündelt und Cache-Daten bereinigt (`npm cache clean --force` beim Frontend, `go clean -cache` beim Backend).
* Beide Images neu gebaut und die Nachher-Größen verifiziert (`1.72GB` / `383MB` beim Frontend und `1.3GB` / `335MB` beim Backend).

### Befehle & Ergebnis
```bash
docker image ls ex-frontend-nonroot
docker image ls ex-backend-nonroot

cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend/Dockerfile
FROM node:16

WORKDIR /usr/src/app

COPY . .

ENV REACT_APP_BACKEND_URL=http://localhost:8080

RUN npm install && npm run build && npm install -g serve \
    && npm cache clean --force \
    && useradd -m appuser \
    && chown -R appuser /usr/src/app

USER appuser

EXPOSE 5000

CMD ["serve", "-s", "-l", "5000", "build"]
EOF

cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend/Dockerfile
FROM golang:1.16

WORKDIR /usr/src/app

COPY . .

ENV REQUEST_ORIGIN=http://localhost:5000

RUN go build && go clean -cache \
    && useradd -m appuser \
    && chown -R appuser /usr/src/app

USER appuser

EXPOSE 8080

CMD ["./server"]
EOF

docker build -t ex-frontend-nonroot ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend
docker build -t ex-backend-nonroot ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend

docker image ls ex-frontend-nonroot
docker image ls ex-backend-nonroot

# Ergebnis:
# Vorher:
# ex-frontend-nonroot:latest -> DISK USAGE: 2.07GB | CONTENT SIZE: 474MB
# ex-backend-nonroot:latest  -> DISK USAGE: 1.38GB | CONTENT SIZE: 347MB
#
# Nachher:
# ex-frontend-nonroot:latest -> DISK USAGE: 1.72GB | CONTENT SIZE: 383MB (ID: 871445e16890)
# ex-backend-nonroot:latest  -> DISK USAGE: 1.3GB  | CONTENT SIZE: 335MB (ID: 08bccd905f11)
```

## Exercise 3.5: Alpine variants for Frontend and Backend

### Aufgabe & Ergebnis
* Vorher-Größen von `ex-frontend-nonroot:latest` (`1.72GB` Disk Usage / `383MB` Content Size) und `ex-backend-nonroot:latest` (`1.3GB` Disk Usage / `335MB` Content Size) dokumentiert.
* Frontend-Dockerfile auf `node:16-alpine` und `adduser -D appuser` umgestellt; Backend-Dockerfile auf Multi-Stage-Build (`golang:1.16 AS builder` -> `alpine:3.13` mit `ca-certificates` und `adduser -D appuser`) umgebaut.
* Nachher-Größen gemessen: `ex-frontend-nonroot:alpine` (`611MB` Disk Usage / `85.8MB` Content Size) und `ex-backend-nonroot:alpine` (`60.9MB` Disk Usage / `19.2MB` Content Size).
* Beide Varianten als `joshuaszenk/ex-frontend:alpine` und `joshuaszenk/ex-backend:alpine` getaggt und auf Docker Hub gepusht.

### Befehle & Ergebnis
```bash
docker image ls ex-frontend-nonroot
docker image ls ex-backend-nonroot

cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend/Dockerfile
FROM node:16-alpine

WORKDIR /usr/src/app

COPY . .

ENV REACT_APP_BACKEND_URL=http://localhost:8080

RUN npm install && npm run build && npm install -g serve \
    && npm cache clean --force \
    && adduser -D appuser \
    && chown -R appuser /usr/src/app

USER appuser

EXPOSE 5000

CMD ["serve", "-s", "-l", "5000", "build"]
EOF

cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend/Dockerfile
FROM golang:1.16 AS builder

WORKDIR /usr/src/app

COPY . .

RUN go build -o server

FROM alpine:3.13

WORKDIR /usr/src/app

ENV REQUEST_ORIGIN=http://localhost:5000

RUN apk add --no-cache ca-certificates \
    && adduser -D appuser

COPY --from=builder /usr/src/app/server ./server

RUN chown -R appuser /usr/src/app

USER appuser

EXPOSE 8080

CMD ["./server"]
EOF

docker build -t ex-frontend-nonroot:alpine ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend
docker build -t ex-backend-nonroot:alpine ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend

docker image ls ex-frontend-nonroot
docker image ls ex-backend-nonroot

docker image tag ex-frontend-nonroot:alpine joshuaszenk/ex-frontend:alpine
docker image tag ex-backend-nonroot:alpine joshuaszenk/ex-backend:alpine

docker image push joshuaszenk/ex-frontend:alpine
docker image push joshuaszenk/ex-backend:alpine

# Ergebnis:
# Vorher (:latest):
# ex-frontend-nonroot:latest -> DISK USAGE: 1.72GB | CONTENT SIZE: 383MB
# ex-backend-nonroot:latest  -> DISK USAGE: 1.3GB  | CONTENT SIZE: 335MB
#
# Nachher (:alpine):
# ex-frontend-nonroot:alpine -> DISK USAGE: 611MB  | CONTENT SIZE: 85.8MB (ID: 89c7446ef528)
# ex-backend-nonroot:alpine  -> DISK USAGE: 60.9MB | CONTENT SIZE: 19.2MB (ID: 37c3f7340962)
#
# Push auf Docker Hub erfolgreich:
# joshuaszenk/ex-frontend:alpine -> digest: sha256:89c7446ef528dfe7e5ef86c57a4c29e5569986e318ad880667695481a70278aa
# joshuaszenk/ex-backend:alpine  -> digest: sha256:37c3f73409623d7220da6749a1032b6016906445203e3bdbc62ad437edef1c18
```

## Exercise 3.6: Multi-stage builds for Frontend and Backend

### Aufgabe & Ergebnis
* Frontend (`ex-frontend-multistage:latest`) als Multi-Stage-Build mit `node:16-alpine` umgesetzt: erste Stage baut `build`, zweite Stage übernimmt nur `./build` und `serve` als `appuser` (`179MB` Disk Usage / `43.2MB` Content Size).
* Backend (`ex-backend-multistage:latest`) als Multi-Stage-Build umgesetzt: erste Stage baut das statische Binary (`CGO_ENABLED=0 GOOS=linux go build -o server .`), zweite Stage läuft auf `FROM scratch` (`25.2MB` Disk Usage / `8.05MB` Content Size, klar unter `25MB`).

### Befehle & Ergebnis
```bash
cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend/Dockerfile
FROM node:16-alpine AS builder

WORKDIR /usr/src/app

COPY . .

ENV REACT_APP_BACKEND_URL=http://localhost:8080

RUN npm install && npm run build && npm cache clean --force

FROM node:16-alpine

WORKDIR /usr/src/app

RUN npm install -g serve && npm cache clean --force && adduser -D appuser

COPY --from=builder --chown=appuser:appuser /usr/src/app/build ./build

USER appuser

EXPOSE 5000

CMD ["serve", "-s", "-l", "5000", "build"]
EOF

cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend/Dockerfile
FROM golang:1.16 AS builder

WORKDIR /usr/src/app

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -o server .

FROM scratch

WORKDIR /usr/src/app

ENV REQUEST_ORIGIN=http://localhost:5000

COPY --from=builder /usr/src/app/server ./server

EXPOSE 8080

CMD ["./server"]
EOF

docker build -t ex-frontend-multistage ~/git/docker_devops/exercises/part-1/ex-1-12/example-frontend
docker build -t ex-backend-multistage ~/git/docker_devops/exercises/part-1/ex-1-13/example-backend

docker image ls ex-frontend-multistage
docker image ls ex-backend-multistage

# Ergebnis:
# ex-frontend-multistage:latest -> DISK USAGE: 179MB  | CONTENT SIZE: 43.2MB (ID: 3970de3566e4)
# ex-backend-multistage:latest  -> DISK USAGE: 25.2MB | CONTENT SIZE: 8.05MB (ID: 296761d1172f)
```

## Exercise 3.7: Optimizing an existing Dockerfile (`ex-1-11`)

### Aufgabe & Ergebnis
* Ausgangslage (`ex-1-11-before:latest`): `968MB` Disk Usage / `269MB` Content Size, baute Maven direkt im Image auf `eclipse-temurin:8-jdk` und lief als `root`.
* Optimierung (`ex-1-11-after:latest`): Multi-Stage-Build mit `maven:3.8-eclipse-temurin-8` (`builder`) und schlankerem Laufzeit-Image `eclipse-temurin:8-jre` (da `-alpine` kein passendes Plattform-Manifest bot), inklusive Non-Root-User `appuser` (`useradd -r -s /bin/false appuser`).
* Ergebnis: Reduktion auf `443MB` Disk Usage / `119MB` Content Size sowie Betrieb als Non-Root-User.

### Befehle & Ergebnis
```bash
# Vorher (ex-1-11-before)
cat ~/git/docker_devops/exercises/part-1/ex-1-11/Dockerfile
docker build -t ex-1-11-before ~/git/docker_devops/exercises/part-1/ex-1-11
docker image ls ex-1-11-before

# Nachher (ex-1-11-after)
cat << 'EOF' > ~/git/docker_devops/exercises/part-1/ex-1-11/Dockerfile
FROM maven:3.8-eclipse-temurin-8 AS builder

WORKDIR /usr/src/app

COPY . .

RUN mvn -B package -DskipTests

FROM eclipse-temurin:8-jre

WORKDIR /usr/src/app

RUN useradd -r -s /bin/false appuser

COPY --from=builder --chown=appuser:appuser /usr/src/app/target/docker-example-1.1.3.jar ./docker-example-1.1.3.jar

USER appuser

EXPOSE 8080

CMD ["java", "-jar", "./docker-example-1.1.3.jar"]
EOF

docker build -t ex-1-11-after ~/git/docker_devops/exercises/part-1/ex-1-11
docker image ls ex-1-11-after

# Ergebnis:
# ex-1-11-before:latest -> DISK USAGE: 968MB | CONTENT SIZE: 269MB (ID: f803b7523bbb)
# ex-1-11-after:latest  -> DISK USAGE: 443MB | CONTENT SIZE: 119MB (ID: 723ee825466b)
```

## Exercise 3.8: Kubernetes

### Aufgabe & Ergebnis
* Ziel: Architekturdiagramm eines Kubernetes-Clusters mit mindestens 3 Host-Maschinen, 2 Anwendungen (Blog und Game Server), `kubectl`-Deployment von deinem Rechner, eingehendem HTTP-Traffic aus dem Internet und mindestens 4 Glossar-Labels (`Cluster`, `Service`, `Pod`, `Container`, `Volume`).
* Umsetzung: Minimalistisches draw.io-Diagramm mit Control Plane (`API Server`), zwei Worker-Nodes (`Service: blog` + `Pod: blog-pod` / `Container: blog-app`, `Service: game` + `Pod: game-pod` / `Container: game-server` + `Volume: Saves`) sowie externem `kubectl`- und `HTTP`-Fluss.
* Ablage: Exportiert als PNG unter `exercises/part-3/ex-3-8/ex-3-8-kubernetes.png`.

Hier ist das Ergebnis:

![Exercise 3.8 Kubernetes Cluster](./ex-3-8/ex-3-8-kubernetes.png)
