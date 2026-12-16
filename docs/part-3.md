# Part 3 – Best Practices & Deeper Container Understanding

## Inhaltsverzeichnis

* [1. Deeper understanding of containers](#1-deeper-understanding-of-containers)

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
