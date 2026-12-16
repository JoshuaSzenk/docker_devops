## Exercises

# Inhaltsverzeichnis – DevOps with Docker (Part 3)

* [Exercise 3.1: A deployment pipeline to Heroku](#exercise-31-a-deployment-pipeline-to-heroku)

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
