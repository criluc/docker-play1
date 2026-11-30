# Play 1.9.0 con il supporto all'attributo SameSite dei cookie e la correzione di
# IO.copyDirectory (play deps --forProd, dalla 1.11.0), su eclipse-temurin 11
# (Ubuntu 24.04). Gli script di play 1.9 usano python3: basta quello di Ubuntu.
#
# Le modifiche al framework sono nei file di patches/, applicati ai sorgenti della release
# ufficiale: qui si ricompilano solo le classi modificate e si sostituiscono nel jar.
# --release 11 come il jar ufficiale (class file 55).
FROM eclipse-temurin:11-jdk-noble AS playjar

RUN apt-get update && \
    apt-get install -y --no-install-recommends wget unzip patch ca-certificates

ENV PLAY_VERSION=1.9.0
WORKDIR /build
RUN wget -q https://github.com/playframework/play1/releases/download/${PLAY_VERSION}/play-${PLAY_VERSION}.zip && \
    unzip -q play-${PLAY_VERSION}.zip "play-${PLAY_VERSION}/framework/*"
COPY patches/ /build/patches/
RUN set -eu; \
    cd play-${PLAY_VERSION}/framework; \
    cp play-${PLAY_VERSION}.jar /build/; \
    for p in /build/patches/*.patch; do patch -p1 --fuzz=0 < "$p"; done; \
    changed="$(cat /build/patches/*.patch | sed -n 's|^+++ b/\(src/[^[:space:]]*\.java\).*|\1|p' | sort -u)"; \
    mkdir /build/classes; \
    javac --release 11 -nowarn -encoding UTF-8 -cp "/build/play-${PLAY_VERSION}.jar:lib/*" \
        -d /build/classes $changed; \
    jar uf /build/play-${PLAY_VERSION}.jar -C /build/classes .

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

RUN wget -q https://github.com/playframework/play1/releases/download/${PLAY_VERSION}/play-${PLAY_VERSION}.zip && \
    unzip -q play-${PLAY_VERSION}.zip && rm play-${PLAY_VERSION}.zip

USER root
RUN ln -sf $HOME/play-${PLAY_VERSION}/play /usr/local/bin
USER play
COPY --from=playjar /build/play-${PLAY_VERSION}.jar $HOME/play-${PLAY_VERSION}/framework/

EXPOSE 9000
