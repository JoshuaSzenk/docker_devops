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
