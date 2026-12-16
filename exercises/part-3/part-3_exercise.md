## Exercises

# Inhaltsverzeichnis – DevOps with Docker (Part 3)

* [Exercise 3.1: A deployment pipeline to Heroku](#exercise-31-a-deployment-pipeline-to-heroku)
* [Exercise 3.2: Building images inside of a container](#exercise-32-building-images-inside-of-a-container)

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
