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

# Como root porque o cache do Docker pertence a ele.
USER root
# O download (1,6 GB) fica em um cache do Docker: se for interrompido, continua
# de onde parou na próxima execução.
RUN --mount=type=cache,target=/downloads \
    f="/downloads/flutter-${FLUTTER_VERSION}.tar.xz" \
 && if ! echo "$FLUTTER_SHA256  $f" | sha256sum -c --status - 2>/dev/null; then \
      curl -fSL --no-progress-meter --retry 10 --retry-delay 3 --retry-all-errors -C - -o "$f" \
        "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"; \
    fi \
 && { echo "$FLUTTER_SHA256  $f" | sha256sum -c - || { rm -f "$f"; exit 1; }; } \
 && tar -xJf "$f" -C /opt/flutter --strip-components=1 \
 && chown -R builder:builder /opt/flutter \
 && rm -f "$f"
USER builder
RUN flutter config --no-analytics >/dev/null \
 && flutter precache --android

# O Google publica a API 37 como "android-37.0", mas o Android Gradle Plugin 9.0.1
# procura "android-37" (pedido pelo app e por alguns plugins). Registra a mesma
# plataforma com os dois nomes. Remova quando o AGP do projeto aceitar o novo.
RUN cd "$ANDROID_HOME/platforms" \
 && cp -a "$ANDROID_PLATFORM" android-37 \
 && sed -i 's/^AndroidVersion.ApiLevel=37\.0$/AndroidVersion.ApiLevel=37/' android-37/source.properties \
 && sed -i -e 's/platforms;android-37\.0/platforms;android-37/' \
           -e 's#<api-level>37\.0</api-level>#<api-level>37</api-level>#' android-37/package.xml \
 && grep -q '^AndroidVersion.ApiLevel=37$' android-37/source.properties \
 && grep -q '<api-level>37</api-level>' android-37/package.xml

# Pedidos pelo Gradle e pelos plugins; aqui evitam um download a cada build.
RUN sdkmanager --install "platforms;android-36" "build-tools;36.0.0" >/dev/null

# Rust: plugins de área de transferência (super_native_extensions e
# irondash_engine_context) compilam código nativo. A versão e a lista de alvos vêm
# do rust-toolchain.toml deles; se faltar um alvo, ele é baixado a cada build.
ARG RUSTUP_VERSION=1.29.4
ARG RUSTUP_SHA256=dd881cd289f588cae10e098b675fe77e2dc66cba7246a2ef2381f33a0f363c13
ARG RUST_VERSION=1.97.1
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends gcc libc6-dev \
 && rm -rf /var/lib/apt/lists/* \
 && install -d -o builder -g builder /opt/rust
USER builder
RUN curl -fsSL -o /tmp/rustup-init \
      "https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/x86_64-unknown-linux-gnu/rustup-init" \
 && echo "$RUSTUP_SHA256  /tmp/rustup-init" | sha256sum -c - \
 && chmod +x /tmp/rustup-init \
 && export RUSTUP_HOME=/opt/rust/rustup CARGO_HOME=/opt/rust/cargo \
 && /tmp/rustup-init -y --no-modify-path --profile minimal \
      --default-toolchain "$RUST_VERSION" \
 && rm /tmp/rustup-init \
 && /opt/rust/cargo/bin/rustup target add \
      armv7-linux-androideabi aarch64-linux-android i686-linux-android x86_64-linux-android \
      aarch64-unknown-linux-gnu aarch64-pc-windows-msvc x86_64-pc-windows-msvc \
      aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios \
      aarch64-apple-darwin x86_64-apple-darwin
ENV PATH=/opt/rust/cargo/bin:$PATH

# Usados por plugins com compileSdk mais antigo.
RUN sdkmanager --install "platforms;android-34" "platforms;android-35" >/dev/null

# Bibliotecas gráficas do Linux: os testes compilam os plugins nativos para a
# própria máquina. Servem também para gerar o app Linux e abri-lo sem tela (xvfb).
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      pkg-config clang lld llvm cmake ninja-build libgtk-3-dev libsecret-1-dev xvfb \
 && rm -rf /var/lib/apt/lists/*
USER builder

# Criados aqui para que o volume montado em /home/builder herde o dono certo.
RUN mkdir -p "$GRADLE_USER_HOME" "$PUB_CACHE" "$HOME/.android"

COPY --chmod=755 notes.sh /usr/local/bin/notes
WORKDIR /work
ENTRYPOINT ["notes"]
CMD ["help"]
