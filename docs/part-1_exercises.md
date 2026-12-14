## Exercise 1.1: Getting started

### Aufgabe
* Drei Container aus einem Image starten, das sich nicht sofort selbst beendet (z. B. `nginx`), im Detached-Modus (`-d`).
* Zwei der drei Container stoppen, sodass genau einer weiterläuft.
* Die Ausgabe von `docker ps -a` mit zwei gestoppten und einem laufenden Container festhalten.

### Befehle
```bash
docker container run -d nginx --> 183e0c26c87c
docker container run -d nginx --> b06fffc3f387
docker container run -d nginx --> 3c2699bdc013

docker container ls
docker container stop 183 b06
docker ps -a
```

## Exercise 1.2: Cleanup

### Aufgabe
* Alle verbliebenen Container und Images aus dem Docker-Daemon entfernen.
* Die Ausgaben von `docker ps -a` und `docker images` nach dem Aufräumen festhalten.

### Befehle
```bash
docker ps -a
docker images

# Laufende Container stoppen
docker container stop 3c2

# Alle gestoppten Container entfernen
docker container rm 183 b06 3c2

# Alle Images entfernen
docker image rm 8c1bdbe92e92 798193aa1672 de707b1306d4 2dcba0c1231f a8417def3fc3

# Endstand prüfen
docker ps -a
docker images
```

## Exercise 1.3: Secret message

### Aufgabe
* Container aus `devopsdockeruh/simple-web-service:ubuntu` starten, in den laufenden Container gehen und mit `tail -f ./text.log` die „secret message“ ermitteln.
* Die Secret Message sowie die verwendeten Befehle dokumentieren.

### Befehle
```bash
docker run -d --name secret-msg devopsdockeruh/simple-web-service:ubuntu
docker exec -it secret-msg bash
tail -f ./text.log
# Nach ~10 Sekunden: Ctrl + C, dann exit
```

### Konsolenausgabe
```text
root@23d3331c848f:/usr/src/app# tail -f ./text.log
2026-12-14 13:07:51 +0000 UTC
2026-12-14 13:07:53 +0000 UTC
2026-12-14 13:07:55 +0000 UTC
2026-12-14 13:07:57 +0000 UTC
Secret message is: 'You can find the source code here: [https://github.com/docker-hy](https://github.com/docker-hy)'
2026-12-14 13:07:59 +0000 UTC
2026-12-14 13:08:01 +0000 UTC
2026-12-14 13:08:03 +0000 UTC
^C
root@23d3331c848f:/usr/src/app# exit
exit
```

## Exercise 1.4: Missing dependencies

### Aufgabe
* Einen `ubuntu`-Container mit dem vorgegebenen `sh -c`-Skript starten, fehlende Abhängigkeiten (`-it` für `read` sowie `curl`) beheben und `helsinki.fi` testen.
* Startbefehl sowie die Befehle zur Problembehebung dokumentieren.

### Befehle
```bash
docker run -d -it --name web-check ubuntu sh -c 'echo "Input website:"; read website; echo "Searching.."; sleep 1; curl http://$website;'
docker exec -it web-check bash -c "apt-get update && apt-get install -y curl"
docker attach web-check
# Eingabe: helsinki.fi
```

### Konsolenausgabe
```text
helsinki.fi
Searching..
<html>
<head><title>301 Moved Permanently</title></head>
<body>
<center><h1>301 Moved Permanently</h1></center>
<hr><center>nginx/1.24.0</center>
</body>
</html>
```

## Exercise 1.5: Sizes of images

### Aufgabe
* `devopsdockeruh/simple-web-service:ubuntu` und `devopsdockeruh/simple-web-service:alpine` herunterladen und die Image-Größen vergleichen.
* In den laufenden `alpine`-Container wechseln (`sh` statt `bash`) und prüfen, ob die Secret-Message-Funktion identisch arbeitet.

### Befehle
```bash
docker pull devopsdockeruh/simple-web-service:ubuntu
docker pull devopsdockeruh/simple-web-service:alpine
docker images
docker run -d --name simple-web-alpine devopsdockeruh/simple-web-service:alpine
docker exec -it simple-web-alpine sh
tail -f ./text.log
exit
```

### Ergebnis / Beobachtung
* Das `alpine`-Image ist deutlich kleiner als die `ubuntu`-Variante (`24.3MB` vs. `126MB` Disk Usage).
* Alpine bringt `sh` statt `bash` mit; die Secret Message wird über `./text.log` wie gewohnt ausgegeben.

## Exercise 1.6: Hello Docker Hub

### Aufgabe
* `devopsdockeruh/pull_exercise` interaktiv starten und auf Docker Hub die Dokumentation prüfen, um die erwartete Eingabe herauszufinden.
* Den verwendeten Befehl, die Eingabe sowie die ausgegebene Secret Message dokumentieren.

### Befehle & Eingabe
```bash
docker run -it devopsdockeruh/pull_exercise
basics --> Passwort in Docker Hub gefunden 
```

### Ausgabe & Secret Message
```text
Give me the password: basics
You found the correct password. Secret message is:
"This is the secret message"
```
## Exercise 1.7: Two line Dockerfile

**Aufgabenstellung:** Erstelle ein `Dockerfile` mit zwei Zeilen (`FROM` und `CMD`), das das Image `devopsdockeruh/simple-web-service:alpine` verwendet und den Webserver über das Argument `server` startet. Baue daraus das Image `web-server` und prüfe, dass es läuft.

`devopsdockeruh/simple-web-service:alpine` verwendet ein `ENTRYPOINT` und erwartet beim Start das Argument `server`, um den Webserver hochzufahren. Mit `CMD server` im `Dockerfile` wird `server` als Standard-Argument gesetzt.

```dockerfile
FROM devopsdockeruh/simple-web-service:alpine
# FROM: Legt das Basis-Image fest, auf dem das neue Image aufbaut.

CMD server
# CMD: Übergibt "server" als Standard-Argument an das ENTRYPOINT beim Containerstart.
```

```bash
docker build . -t web-server
# docker build: Baut das Image aus dem Dockerfile im aktuellen Ordner (".") und vergibt mit "-t" den Namen/Tag "web-server".

docker run web-server
# docker run: Erstellt und startet einen Container aus dem "web-server"-Image und zeigt die Ausgabe (HTTP auf :8080).
```

## Exercise 1.8: Image for script

**Aufgabenstellung:**
* Erstelle ein `Dockerfile` für ein neues Image, das auf `ubuntu:18.04` basiert.
* Lege lokal eine Skriptdatei mit dem Inhalt `echo "Input website:"; read website; echo "Searching.."; sleep 1; curl http://$website;` an.
* Kopiere die Datei ins Image und führe sie im Container über `CMD` aus.
* Baue das Image mit dem Tag `curler`.
* Starte das `curler`-Image mit den passenden Flags und gib `helsinki.fi` ein (Ausgabe wie in Exercise 1.4).
* Dokumentiere sowohl das `Dockerfile` als auch den `docker run`-Befehl.

Hinweis: Das Skript benötigt `curl` im Image, eine Shebang-Zeile (`#!/bin/sh`) für die Ausführung und `-it` bei `docker run` für die interaktive Eingabe (`read website`).

```sh
#!/bin/sh
# #!/bin/sh: Shebang-Zeile, damit das Skript mit der Shell /bin/sh ausgeführt wird.

echo "Input website:"; read website; echo "Searching.."; sleep 1; curl http://$website;
# script.sh: Gibt die Aufforderung aus, liest die Domain in "website" ein, wartet 1 Sekunde und ruft http://$website per curl auf.
```

```dockerfile
FROM ubuntu:18.04
# FROM: Legt ubuntu:18.04 als Basis-Image fest.

WORKDIR /usr/src/app
# WORKDIR: Setzt /usr/src/app als Arbeitsverzeichnis im Image und legt es bei Bedarf an.

COPY script.sh .
# COPY: Kopiert die lokale Datei script.sh in das aktuelle Arbeitsverzeichnis des Images.

RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
# RUN: Aktualisiert die Paketlisten, installiert curl ohne Rückfrage (-y) und entfernt Paketlisten-Cache, um das Image klein zu halten.

CMD ["./script.sh"]
# CMD: Legt den Standardbefehl fest, der beim Containerstart script.sh ausführt.
```

```bash
docker build . -t curler
# docker build: Baut das Image aus dem Dockerfile im aktuellen Verzeichnis (".") und vergibt mit "-t" den Namen/Tag "curler".

docker run -it curler
# docker run -it: Startet einen Container aus "curler" interaktiv (-i) mit Pseudo-TTY (-t), damit "read website" Eingaben wie "helsinki.fi" entgegennehmen kann.
```

## Exercise 1.9: Volumes

**Aufgabenstellung:**
* Erstelle in dieser Aufgabe kein neues `Dockerfile`.
* Das Image `devopsdockeruh/simple-web-service` schreibt ohne eigenes Kommando alle zwei Sekunden einen Zeitstempel nach `/usr/src/app/text.log`.
* Starte den Container mit einem Bind Mount, sodass die Logs in deinem Dateisystem landen.
* Dokumentiere den verwendeten Befehl.

Der Container läuft im Vordergrund in einer Endlosschleife und schreibt dabei alle zwei Sekunden Zeitstempel sowie gelegentlich eine `Secret message` in `/usr/src/app/text.log`. Mit `Strg + C` (`Ctrl + C`) wird der Vordergrundprozess gestoppt; durch den Bind Mount (`-v`) bleibt `text.log` direkt im lokalen Ordner erhalten.

```bash
touch text.log
# touch: Legt text.log lokal an, damit Docker die Datei gezielt als Bind Mount einhängt.

docker run -v "$(pwd)/text.log:/usr/src/app/text.log" devopsdockeruh/simple-web-service
# docker run -v: Bindet die lokale text.log nach /usr/src/app/text.log im Container ein und startet den Standardprozess ohne eigenes Kommando.

cat text.log
# cat: Zeigt die gespeicherten Zeitstempel und die Secret message aus der lokalen text.log an.
```

## Exercise 1.10: Ports open

**Aufgabenstellung:**
* Erstelle in dieser Aufgabe kein neues `Dockerfile`.
* Das Image `devopsdockeruh/simple-web-service` startet mit dem Kommando `server` einen Webdienst auf Port `8080` (wie in Exercise 1.7).
* Nutze das `-p`-Flag, um die Inhalte im Browser aufzurufen (Ausgabe etwa `{ message: "You connected to the following path: ...` ).
* Dokumentiere die verwendeten Befehle.

Mit `-p 8080:8080` wird Container-Port `8080` auf Port `8080` des Hosts gemappt, sodass im Browser unter `http://localhost:8080` die Antwort `{"message":"You connected to the following path: /","path":"/"}` erscheint.

```bash
docker run -p 8080:8080 devopsdockeruh/simple-web-service server
# docker run -p: Startet den Webserver mit "server" und leitet Host-Port 8080 auf Container-Port 8080 weiter.

curl http://localhost:8080
# curl: Ruft lokal über localhost:8080 den veröffentlichten Port des Webservers ab.
```
