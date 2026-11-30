[![](https://badge.imagelayers.io/criluc/play1:latest.svg)](https://imagelayers.io/?images=criluc/play1:latest 'Get your own badge on imagelayers.io')

docker-play1
============

Docker for Play 1

  - play 1.9.0 patched version with SameSite cookie support, based on eclipse-temurin:11-jre-noble (Ubuntu 24.04).
  - play 1.6.{0} version based on official openjdk:11-jre.
  - play 1.6.{0} version based on official openjdk:8-jre.
  - play 1.5.3 patched version with SameSite cookie support, based on eclipse-temurin:11-jre-noble (Ubuntu 24.04).
  - play 1.5.3 patched version based on eclipse-temurin:11-jre-noble (Ubuntu 24.04).
  - play 1.5.{2,3} version based on official openjdk:11-jre.
  - play 1.5.{0,1,2,3} version based on official openjdk:8-jre.
  - play 1.4.{3,4} version based on official openjdk:8-jre.
  - play 1.4.{0,1,2} version based on official openjdk-8.
  - play 1.{2.7,3.0,3.1,3.2} version based on official openjdk-7.

Immagini su eclipse-temurin
---------------------------

Le immagini basate su eclipse-temurin sono costruite ciascuna dal proprio
branch, che contiene Dockerfile, patch e README con i dettagli. Quelle su
ghcr.io sono pubblicate da GitHub Actions a ogni push sul branch. Le immagini
openjdk sono deprecate e non piu' disponibili su Docker Hub.

| Immagine | Branch | Note |
|----------|--------|------|
| `ghcr.io/criluc/play1:1.9.0-temurin-11-patched` | [1.9.0-eclipse-temurin-11-patched](https://github.com/criluc/docker-play1/tree/1.9.0-eclipse-temurin-11-patched) | SameSite, correzione di IO.copyDirectory, python3 |
| `ghcr.io/criluc/play1:1.5.3-temurin-11-patched-2` | [1.5.3-eclipse-temurin-11-patched-2](https://github.com/criluc/docker-play1/tree/1.5.3-eclipse-temurin-11-patched-2) | SameSite, correzione envers, python2 |
| `criluc/play1:1.5.3-temurin-11-patched` | [1.5.3-eclipse-temurin-11-patched](https://github.com/criluc/docker-play1/tree/1.5.3-eclipse-temurin-11-patched) | correzione envers, python2 |

Le immagini su ghcr.io sono pubblicate anche con il tag `<tag>-<commit>`, che
non cambia: le immagini derivate dovrebbero fissare quello o il digest.

Play 1.6.0 ready to go
-----------------------

$ docker run -it --rm criluc/play1:1.6.0 bash

Play 1.6.0 using openjdk 11
---------------------------

$ docker run -it --rm criluc/play1:1.6.0-openjdk-11 bash

Play 1.5.3 ready to go
-----------------------

$ docker run -it --rm criluc/play1:1.5.3 bash

Play 1.5.3 using openjdk 11
---------------------------

$ docker run -it --rm criluc/play1:1.5.3-openjdk-11 bash

Play 1.5.2 ready to go
-----------------------

$ docker run -it --rm criluc/play1:1.5.2 bash

Play 1.5.2 using openjdk 11
---------------------------

$ docker run -it --rm criluc/play1:1.5.2-openjdk-11 bash

Play 1.5.1 ready to go
-----------------------

$ docker run -it --rm criluc/play1:1.5.1 bash

Play 1.5.0 ready to go
-----------------------

$ docker run -it --rm criluc/play1:1.5.0 bash


Play 1.4.{1,2,3,4}
-----------------------

$ docker run -it --rm criluc/play1:1.4.0 bash # x to be replaced

Play 1.3.{1,2,3}
-----------------------

$ docker run -it --rm criluc/play1:1.3.x bash # x to be replaced  


Play 1.2.7
-----------------------

$ docker run -it --rm criluc/play1:1.2.7 bash