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