# Play 1.9.0 con il supporto all'attributo SameSite dei cookie e la correzione di
# IO.copyDirectory (play deps --forProd, dalla 1.11.0), su eclipse-temurin 11
# (Ubuntu 24.04). Gli script di play 1.9 usano python3: basta quello di Ubuntu.
#
# La release ufficiale e' scaricata una sola volta, nel primo stage, e verificata con lo
# sha256 (lo stesso pubblicato da GitHub per l'asset). Le modifiche al framework sono nei
# file di patches/, applicati ai sorgenti della release: si ricompilano solo le classi
# modificate (--release 11 come il jar ufficiale, class file 55) e si sostituiscono nel
# jar. Lo stage finale copia l'installazione cosi' ottenuta, sorgenti patchati compresi.
FROM eclipse-temurin:11-jdk-noble AS playjar

RUN apt-get update && \
    apt-get install -y --no-install-recommends wget unzip patch ca-certificates

ENV PLAY_VERSION=1.9.0
ENV PLAY_SHA256=606d8e9df50bd4408fb9dc69fb68858dd91aed1a96fdb6d13b686896bbe35e92
WORKDIR /build
RUN wget -q https://github.com/playframework/play1/releases/download/${PLAY_VERSION}/play-${PLAY_VERSION}.zip && \
    echo "${PLAY_SHA256}  play-${PLAY_VERSION}.zip" | sha256sum -c - && \
    unzip -q play-${PLAY_VERSION}.zip && rm play-${PLAY_VERSION}.zip && \
    # lo zip ufficiale ha lo script play scrivibile da tutti
    chmod -R go-w play-${PLAY_VERSION}
COPY patches/ /build/patches/
RUN set -eu; \
    cd play-${PLAY_VERSION}/framework; \
    # solo le modifiche a sorgenti java esistenti sono ricompilate e messe nel jar: una
    # patch su altri file (risorse, script) o che aggiunge o elimina file (/dev/null in
    # una delle intestazioni) non avrebbe effetto sul jar e fa fallire la build
    for f in $(cat /build/patches/*.patch | sed -n -E 's#^(---|\+\+\+) ([^[:space:]]*).*#\2#p' | sort -u); do \
        case "$f" in [ab]/src/*.java) ;; *) echo "patch non gestita: $f" >&2; exit 1 ;; esac; \
    done; \
    targets="$(cat /build/patches/*.patch | sed -n 's|^+++ b/\([^[:space:]]*\).*|\1|p' | sort -u)"; \
    for p in /build/patches/*.patch; do patch -p1 --fuzz=0 < "$p"; done; \
    mkdir /build/classes; \
    javac --release 11 -nowarn -encoding UTF-8 -cp "play-${PLAY_VERSION}.jar:lib/*" \
        -d /build/classes $targets; \
    jar uf play-${PLAY_VERSION}.jar -C /build/classes .

FROM eclipse-temurin:11-jre-noble

LABEL maintainer="Cristian Lucchesi <cristian.lucchesi@gmail.com>"

RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 wget unzip ca-certificates && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

ENV HOME=/opt/play
ENV PLAY_VERSION=1.9.0
# L'utente play deve avere uid/gid 1000 come nelle immagini precedenti: i
# volumi montati dall'host in produzione appartengono a quell'uid numerico.
# noble include gia' un utente "ubuntu" con uid/gid 1000 che va quindi
# rimosso; e' un utente di comodo per non girare da root, senza servizi ne'
# configurazioni che dipendano da lui (possiede solo /home/ubuntu e i suoi
# tre dotfile). La rimozione e' condizionale e per uid, non per nome, cosi'
# il file non si rompe se la base cambia o smette di includerlo.
RUN set -eu; \
    if getent passwd 1000 >/dev/null; then \
        existing="$(getent passwd 1000 | cut -d: -f1)"; \
        userdel -r "$existing" || userdel "$existing"; \
    fi; \
    if getent group 1000 >/dev/null; then \
        groupdel "$(getent group 1000 | cut -d: -f1)"; \
    fi; \
    groupadd -r play -g 1000; \
    useradd -u 1000 -r -g play -m -d "$HOME" -s /sbin/nologin -c "Play user" play; \
    chmod 0755 "$HOME"

# $HOME e' insieme la home dell'utente play e l'installazione di play usata
# dalle immagini derivate, che spesso girano con un utente diverso: ubuntu
# imposta HOME_MODE 0750 in /etc/login.defs e la renderebbe inaccessibile.

WORKDIR $HOME

USER play

COPY --from=playjar --chown=play:play /build/play-${PLAY_VERSION} $HOME/play-${PLAY_VERSION}
# Gli script di play 1.9 contengono stringhe con sequenze di escape non valide per python
# 3.12, che le segnala con un SyntaxWarning a ogni compilazione: compilati qui una volta,
# i comandi play usano i .pyc e non stampano piu' gli avvisi.
RUN python3 -W ignore -m compileall -q $HOME/play-${PLAY_VERSION}/framework/pym

USER root
RUN ln -sf $HOME/play-${PLAY_VERSION}/play /usr/local/bin
USER play

EXPOSE 9000
