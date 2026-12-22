#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Comandos executados DENTRO do contêiner. No dia a dia use o Makefile.
set -euo pipefail
cd /work

APP_ID=com.resendeghf.notes
KEY_PROPS=android/key.properties
KEYSTORE=android/notes-release.jks

die() { echo "ERRO: $*" >&2; exit 1; }

# As opções daqui têm prioridade sobre android/gradle.properties, que traz o
# caminho do Java e a memória (8 GB) da máquina do autor original.
configure_gradle() {
  local mem_mb heap
  mem_mb=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
  heap=${GRADLE_HEAP_MB:-$((mem_mb * 45 / 100))}
  if ((heap < 2048)); then heap=2048; fi
  if ((heap > 8192)); then heap=8192; fi
  mkdir -p "$GRADLE_USER_HOME"
  # O Flutter não repassa RUSTUP_HOME aos plugins, que procuram em ~/.rustup.
  ln -sfn /opt/rust/rustup "$HOME/.rustup"
  cat > "$GRADLE_USER_HOME/gradle.properties" <<P
org.gradle.java.home=$JAVA_HOME
org.gradle.jvmargs=-Xmx${heap}m -XX:MaxMetaspaceSize=1g -XX:ReservedCodeCacheSize=512m
org.gradle.workers.max=${GRADLE_WORKERS:-4}
kotlin.compiler.execution.strategy=in-process
P
}

ensure_keystore() {
  if [[ -f $KEY_PROPS ]]; then return; fi
  [[ ! -e $KEYSTORE ]] || die "$KEYSTORE existe, mas falta $KEY_PROPS. Restaure o backup dos dois."
  echo "==> Criando a chave de assinatura ($KEYSTORE)"
  local pass
  pass=$(openssl rand -hex 24)
  (
    umask 077
    STOREPASS=$pass keytool -genkeypair -keystore "$KEYSTORE" -storetype PKCS12 \
      -alias notes -keyalg RSA -keysize 4096 -validity 10000 \
      -storepass:env STOREPASS -dname "CN=Notes"
    printf 'storePassword=%s\nkeyPassword=%s\nkeyAlias=notes\nstoreFile=../%s\n' \
      "$pass" "$pass" "$(basename "$KEYSTORE")" > "$KEY_PROPS"
  )
  echo "    FAÇA BACKUP de $KEYSTORE e $KEY_PROPS (make backup-key)."
}

build() { # release | debug
  local mode=$1 version sha out
  configure_gradle
  ensure_keystore
  flutter pub get --enforce-lockfile
  flutter build apk "--$mode" --target-platform android-arm64
  version=$(sed -n 's/^version: *\([^+ ]*\).*/\1/p' pubspec.yaml)
  sha=$(git rev-parse --short HEAD 2>/dev/null || echo local)
  out=dist/notes-$version-$sha-$mode.apk
  mkdir -p dist
  cp "build/app/outputs/flutter-apk/app-$mode.apk" "$out"
  cp "$out" "dist/notes-$mode.apk"
  verify "$out"
  echo "==> APK pronto: $out (cópia: dist/notes-$mode.apk)"
}

verify() {
  local bt apk=${1:-dist/notes-release.apk}
  [[ -f $apk ]] || die "$apk não existe. Rode: make apk"
  bt=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)
  "$bt/apksigner" verify --print-certs "$apk" | grep -E 'SHA-256 digest' | head -1
  "$bt/aapt2" dump badging "$apk" | grep -E "^(package|minSdkVersion|targetSdkVersion|native-code)"
  (cd "$(dirname "$apk")" && sha256sum "$(basename "$apk")")
}

# A conexão adb não sobrevive ao fim do contêiner; por isso conecta a cada uso.
connect() {
  [[ -n ${DEVICE:-} ]] || die "Informe o aparelho: make $1 DEVICE=192.168.0.10:37000"
  adb connect "$DEVICE"
  adb -s "$DEVICE" wait-for-device
}

cmd=${1:-help}
shift || true
case $cmd in
  apk) build release ;;
  debug) build debug ;;
  verify) verify "$@" ;;
  keystore) ensure_keystore; echo "Chave em $KEYSTORE" ;;
  pair)
    [[ -n ${DEVICE:-} && -n ${CODE:-} ]] || die "Use: make pair DEVICE=IP:PORTA CODE=123456"
    adb pair "$DEVICE" "$CODE" ;;
  install)
    [[ -f dist/notes-release.apk ]] || die "Rode antes: make apk"
    connect install
    adb -s "$DEVICE" install -r dist/notes-release.apk ;;
  logs)
    connect logs
    pid=$(adb -s "$DEVICE" shell pidof "$APP_ID") || die "O aplicativo não está aberto no aparelho."
    adb -s "$DEVICE" logcat --pid="$pid" ;;
  test) configure_gradle; flutter pub get --enforce-lockfile; flutter test "${@:-test/}" ;;
  analyze) flutter pub get --enforce-lockfile; flutter analyze --no-fatal-infos --no-fatal-warnings lib test ;;
  doctor) flutter doctor -v ;;
  clean) flutter clean ;;
  shell) configure_gradle; exec bash ;;
  help) echo "Comandos: apk debug verify keystore pair install logs test analyze doctor clean shell" ;;
  *) die "Comando desconhecido: $cmd" ;;
esac
