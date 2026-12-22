# SPDX-License-Identifier: GPL-3.0-or-later
#
# Ambiente de compilação do Notes: JDK + Android SDK/NDK + Flutter.
# O código-fonte NÃO entra na imagem; ele é montado em /work (ver compose.yaml).
FROM eclipse-temurin:21-jdk-noble

# Versões fixas. Ao trocar uma versão, troque também o checksum correspondente.
ARG FLUTTER_VERSION=3.47.9
ARG FLUTTER_SHA256=25ed8c3c29d51a7353f2a944310b478af8214920639524b19c50a19e6c044c5a
ARG CMDLINE_TOOLS=17093898
ARG CMDLINE_TOOLS_SHA1=004febf4fc1c08a429c3a8bb9811ce5b48c69652
# Devem acompanhar compileSdk e ndkVersion em android/app/build.gradle.kts.
ARG ANDROID_PLATFORM=android-37.0
ARG BUILD_TOOLS=37.0.0
ARG NDK_VERSION=28.2.13676358
ARG CMAKE_VERSION=3.22.1
# UID/GID do usuário da máquina, para os arquivos gerados não ficarem como root.
ARG HOST_UID=1000
ARG HOST_GID=1000

ENV ANDROID_HOME=/opt/android-sdk \
    ANDROID_SDK_ROOT=/opt/android-sdk \
    HOME=/home/builder \
    GRADLE_USER_HOME=/home/builder/.gradle \
    PUB_CACHE=/home/builder/.pub-cache \
    LANG=C.UTF-8
ENV PATH=/opt/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git unzip xz-utils zip openssl file libsqlite3-dev \
 && rm -rf /var/lib/apt/lists/*

# A imagem base pode já ter um usuário/grupo com esse ID, daí o -o (não único).
RUN groupadd -o -g "$HOST_GID" builder \
 && useradd -o -m -d /home/builder -u "$HOST_UID" -g "$HOST_GID" -s /bin/bash builder \
 && install -d -o builder -g builder /opt/flutter "$ANDROID_HOME" /work

USER builder

# Aceita as licenças do Android SDK (https://developer.android.com/studio/terms).
RUN curl -fsSL -o /tmp/tools.zip \
      "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS}_latest.zip" \
 && echo "$CMDLINE_TOOLS_SHA1  /tmp/tools.zip" | sha1sum -c - \
 && mkdir -p "$ANDROID_HOME/cmdline-tools" \
 && unzip -q /tmp/tools.zip -d "$ANDROID_HOME/cmdline-tools" \
 && mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest" \
 && rm /tmp/tools.zip \
 && (yes || true) | sdkmanager --licenses >/dev/null \
 && sdkmanager --install platform-tools "platforms;$ANDROID_PLATFORM" \
      "build-tools;$BUILD_TOOLS" "ndk;$NDK_VERSION" "cmake;$CMAKE_VERSION" >/dev/null

RUN curl -fsSL -o /tmp/flutter.tar.xz \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
 && echo "$FLUTTER_SHA256  /tmp/flutter.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/flutter.tar.xz -C /opt/flutter --strip-components=1 \
 && rm /tmp/flutter.tar.xz \
 && flutter config --no-analytics >/dev/null \
 && flutter precache --android

# Criados aqui para que o volume montado em /home/builder herde o dono certo.
RUN mkdir -p "$GRADLE_USER_HOME" "$PUB_CACHE" "$HOME/.android"

COPY --chmod=755 notes.sh /usr/local/bin/notes
WORKDIR /work
ENTRYPOINT ["notes"]
CMD ["help"]
