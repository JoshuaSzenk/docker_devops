## Exercises

# Inhaltsverzeichnis – DevOps with Docker (Part 2)

* [Exercise 2.1: Volumes in docker compose](#exercise-21-volumes-in-docker-compose)

---

## Exercise 2.1: Volumes in docker compose

### Aufgabe
* Eine `docker-compose.yml` für `devopsdockeruh/simple-web-service` erstellen, die Logs per Bind Mount aus `/usr/src/app/text.log` ins lokale Dateisystem schreibt.
* Sicherstellen, dass `docker-compose up` (bzw. `docker compose up`) direkt funktioniert, wenn die Log-Datei existiert.

### Befehle & Konfiguration
```yaml
services:
  simple-web-service:
    image: devopsdockeruh/simple-web-service
    volumes:
      - ./text.log:/usr/src/app/text.log
```

```bash
mkdir -p exercises/part-2/ex-2-1 && cd exercises/part-2/ex-2-1
touch text.log
docker compose up
# Nach dem Testen mit Ctrl + C stoppen:
docker compose down
```

### Konsolenausgabe
```text
[+] up 3/3
 ✔ Network ex-2-1_default              Created                                                                   0.0s
 ✔ Container ex-2-1-simple-web-service-1  Created                                                                   0.0s
Attaching to simple-web-service-1
simple-web-service-1  | Starting log output
simple-web-service-1  | Wrote text to /usr/src/app/text.log
simple-web-service-1  | Wrote text to /usr/src/app/text.log
```

In `text.log` erscheinen fortlaufend UTC-Zeitstempel sowie die `Secret message` (`You can find the source code here: https://github.com/docker-hy`).
````
