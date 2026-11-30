[![](https://badge.imagelayers.io/criluc/play1:latest.svg)](https://imagelayers.io/?images=criluc/play1:latest 'Get your own badge on imagelayers.io')

docker-play1
============

Docker for Play 1

  - play 1.9.0 patched version with SameSite cookie support, based on eclipse-temurin:11-jre-noble (Ubuntu 24.04).
  - play 1.5.3 patched version with SameSite cookie support, based on eclipse-temurin:11-jre-noble (Ubuntu 24.04).
  - play 1.5.3 patched version based on eclipse-temurin:11-jre-noble (Ubuntu 24.04).
  - play 1.5.{2,3} version based on official openjdk:11-jre.  
  - play 1.5.{0,1,2,3} version based on official openjdk:8-jre.
  - play 1.4.{3,4} version based on official openjdk:8-jre.
  - play 1.4.{0,1,2} version based on official openjdk-8.
  - play 1.{2.7,3.0,3.1,3.2} version based on official openjdk-7.

Play 1.9.0 patched using eclipse-temurin 11 on Ubuntu 24.04
------------------------------------------------------------

$ docker run -it --rm ghcr.io/criluc/play1:1.9.0-temurin-11-patched bash

Aggiunge al play-1.9.0.jar il supporto all'attributo SameSite dei cookie, che
play 1.9.0 non prevede, con la stessa patch dell'immagine
1.5.3-temurin-11-patched-2 (patches/0001-cookie-samesite.patch), e la
correzione di IO.copyDirectory della 1.11.0 (patches/0002-io-copydirectory.patch),
senza la quale play deps --forProd copia i moduli di play (es. secure) come
cartelle vuote. SameSite si attiva in application.conf:

    application.session.sameSite=Lax

I valori ammessi sono Lax, Strict e None (None richiede anche
application.session.secure=true); il comportamento e' lo stesso descritto per
1.5.3-temurin-11-patched-2. La correzione per la compatibilita' fra play ed
envers delle immagini 1.5.3 patched e' gia' inclusa in play 1.9.0, quindi il
repository non contiene piu' un play-*.jar.

Il Dockerfile scarica la release ufficiale di play 1.9.0 e ne verifica lo
sha256, applica ai sorgenti i file di patches/, ricompila le sole classi
modificate (--release 11, come il jar ufficiale) e le sostituisce nel jar. La
build fallisce se una patch tocca file diversi dai sorgenti java di src/, che
non finirebbero nel jar. Per usare lo stesso jar in una installazione locale di
play:

    docker run --rm ghcr.io/criluc/play1:1.9.0-temurin-11-patched \
      cat /opt/play/play-1.9.0/framework/play-1.9.0.jar > play-1.9.0.jar

e copiarlo in framework/ al posto dell'originale.

Gli script di play 1.9 usano python3, installato dai pacchetti di Ubuntu; sono
precompilati nell'immagine, altrimenti python 3.12 stamperebbe dei
SyntaxWarning a ogni comando play. L'utente play ha uid/gid 1000 come nelle
immagini precedenti.

L'immagine e' costruita e pubblicata su ghcr.io da GitHub Actions a ogni push
sul branch (.github/workflows/docker-publish.yml), dopo alcune verifiche: le
classi patchate sono nel jar e play deps --sync --forProd copia il contenuto del
modulo secure. Oltre al tag indicato sopra viene pubblicato il tag
1.9.0-temurin-11-patched-<commit>, che non cambia: le immagini derivate
dovrebbero fissare quello o il digest.

### Passare da play 1.5.3 a 1.9.0

Il cambio di immagine non basta: play 1.9 cambia diverse librerie del
framework. Problemi incontrati aggiornando un'applicazione reale (dettagli
nella issue #5):

  - commons-lang 2 non e' piu' nel framework: l'applicazione va portata a
    commons-lang3/commons-text, e i moduli o le librerie che lo usano ancora
    (es. il modulo pdf, fastergt) richiedono commons-lang 2.6 in
    conf/dependencies.yml.
  - ivy 2.5 risolve tutte le configurazioni dei pom, comprese le dipendenze di
    test e opzionali, e play deps fallisce se una non e' disponibile (es. i
    driver oracle). Conviene limitarsi a quella di default:

        configurations:
            - default

  - Il compilatore e' ecj 3.33: un ecj piu' vecchio arrivato come dipendenza
    transitiva in lib/ (es. dal codegen di querydsl) ha la precedenza e va
    escluso; le classi locali dentro i metodi danno "type X is already
    defined" e vanno spostate in classi annidate; lombok.var non compila e va
    sostituito con var.
  - Hibernate e' 5.6.5 (patchato da play): hibernate-envers deve essere
    5.6.5.Final; jadira usertype con autoRegisterUserTypes non registra piu' i
    tipi Joda, che vanno registrati con un TypeContributor.
  - Groovy 3: il modulo fastergt 1.10 di codeborne, non piu' mantenuto, non
    funziona ne' con Groovy 3 ne' con ecj 3.33 e va corretto.
  - Il logging e' log4j2: la configurazione log4j 1 va convertita, e le
    librerie che usano l'API log4j 1 richiedono log4j-1.2-api.

Play 1.5.3 ready to go
-----------------------

$ docker run -it --rm criluc/play1:1.5.3 bash

Play 1.5.3 using openjdk 11
---------------------------

$ docker run -it --rm criluc/play1:1.5.3-openjdk-11 bash

Play 1.5.3 patched (2) using eclipse-temurin 11 on Ubuntu 24.04
---------------------------------------------------------------

$ docker run -it --rm ghcr.io/criluc/play1:1.5.3-temurin-11-patched-2 bash

Rispetto a 1.5.3-temurin-11-patched aggiunge al play-1.5.3.jar il supporto
all'attributo SameSite dei cookie, che play 1.5.3 non prevede. Si attiva in
application.conf:

    application.session.sameSite=Lax

I valori ammessi sono Lax, Strict e None (None richiede anche
application.session.secure=true). Il valore vale per tutti i cookie emessi da
play: sessione, flash, errori e quelli impostati con response.setCookie; un
singolo cookie puo' indicarne uno diverso nel campo sameSite di Http.Cookie.
Senza la proprieta' l'attributo non viene inviato, come nelle immagini
precedenti. Un valore non valido impedisce l'avvio dell'applicazione.

Il play-1.5.3.jar del repository e' quello ufficiale con la correzione per
envers. Le modifiche successive sono nei file di patches/, come diff rispetto
ai sorgenti della release 1.5.3: il Dockerfile li applica, ricompila le sole
classi modificate e le sostituisce nel jar. Per usare lo stesso jar in una
installazione locale di play:

    docker run --rm ghcr.io/criluc/play1:1.5.3-temurin-11-patched-2 \
      cat /opt/play/play-1.5.3/framework/play-1.5.3.jar > play-1.5.3.jar

e copiarlo in framework/ al posto dell'originale.

L'immagine e' costruita e pubblicata su ghcr.io da GitHub Actions a ogni push
sul branch (.github/workflows/docker-publish.yml). Oltre al tag indicato sopra
viene pubblicato il tag 1.5.3-temurin-11-patched-2-<commit>, che non cambia.

Play 1.5.3 patched using eclipse-temurin 11 on Ubuntu 24.04
-----------------------------------------------------------

$ docker run -it --rm criluc/play1:1.5.3-temurin-11-patched bash

Il tag 1.5.3-temurin-11 e' un alias dello stesso digest. Come le altre
immagini con suffisso patched, contiene il play-1.5.3.jar corretto per il
problema di compatibilita' fra play ed envers.

Le immagini openjdk sono deprecate e non piu' disponibili su Docker Hub, da
qui il passaggio a eclipse-temurin. Gli script di play 1.5.x richiedono
python2, che non e' piu' incluso in nessuna distribuzione ancora supportata:
l'immagine lo copia da Ubuntu 22.04 con un build stage, cosi' la base resta
Ubuntu 24.04 (supportata fino ad aprile 2029).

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