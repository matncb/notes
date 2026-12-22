# Compilação e instalação

O build inteiro roda em Docker. Java, Android SDK/NDK e Flutter ficam na imagem, em versões fixas; nada disso precisa ser instalado na máquina.

## Início rápido

Requisitos: `git`, `make`, Docker com Compose v2, cerca de 20 GB livres em disco e, de preferência, 8 GB de RAM.

```bash
git clone https://github.com/matncb/notes.git
cd notes
make apk
```

O resultado é `dist/notes-release.apk`. A primeira execução baixa vários GB e demora bem mais; as seguintes reaproveitam a imagem e os caches.

`make help` lista todos os comandos.

### Preparando uma máquina nova

- **Linux (Ubuntu/Debian):** instale o [Docker Engine](https://docs.docker.com/engine/install/), depois `sudo apt install make git`. Para usar o Docker sem `sudo`: `sudo usermod -aG docker $USER` e entre de novo na sessão.
- **Windows:** instale o [WSL 2](https://learn.microsoft.com/windows/wsl/install) e o [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) com a integração WSL ligada. Clone e rode os comandos dentro do WSL, fora de `/mnt/c`, que é lento.
- **macOS:** Docker Desktop. A imagem é x86-64; em Macs com Apple Silicon ela depende de emulação, é mais lenta e não foi testada.

Sem `make`:

```bash
HOST_UID=$(id -u) HOST_GID=$(id -g) docker compose run --rm --build builder apk
```

## Instalar no celular ou tablet

O APK serve para os dois. Ele contém apenas `arm64-v8a`, ou seja, exige um aparelho ARM de 64 bits. Emuladores x86 e aparelhos de 32 bits não funcionam.

### Copiando o arquivo

1. Passe `dist/notes-release.apk` para o aparelho (cabo USB, Google Drive etc.). No WSL, `explorer.exe dist` abre a pasta no Windows.
2. Abra o arquivo no aparelho e autorize a instalação de apps dessa origem quando o Android pedir.

### Por Wi-Fi

Exige Android 11 ou mais recente, com computador e aparelho na mesma rede.

1. No aparelho, ative as **Opções do desenvolvedor** (toque sete vezes em *Número da versão*) e ligue a **Depuração por Wi-Fi**.
2. Toque em **Parear o dispositivo com um código** e use o endereço e o código exibidos. Isso só é feito uma vez por aparelho:

   ```bash
   make pair DEVICE=192.168.0.10:41234 CODE=123456
   ```

3. Volte à tela anterior e use o endereço principal, cuja porta é **diferente** da de pareamento:

   ```bash
   make install DEVICE=192.168.0.10:37000
   ```

## Chave de assinatura

O Android só atualiza um app se o novo APK tiver a mesma assinatura. O primeiro `make apk` cria uma chave própria em dois arquivos, ambos ignorados pelo git:

- `android/notes-release.jks`: a chave;
- `android/key.properties`: a senha dela.

Os builds seguintes usam esses arquivos automaticamente. Enquanto a pasta do projeto existir, não há nada a fazer.

| Situação | Precisa da cópia da chave? |
|---|---|
| Testando o app, sem notas importantes | Não. Se a chave se perder, desinstale e instale de novo. |
| Usando o app com notas de verdade | Sim. Sem a chave, atualizar exige desinstalar, **o que pode apagar as notas**. |
| Compilando em mais de um computador | Sim, para que todos gerem APKs com a mesma assinatura. |

Para fazer a cópia, rode `make backup-key` uma vez e guarde `~/notes-key-backup.tar.gz` fora do computador. Nunca o publique. A cópia contém a chave, não as notas.

Para compilar em outra máquina com a mesma assinatura, extraia o backup na raiz do projeto **antes** do primeiro `make apk`:

```bash
tar -xzf ~/notes-key-backup.tar.gz
```

Um APK distribuído pelo autor original usa outra chave e não pode ser atualizado por este.

## Atualizar o projeto

Trazer novidades do repositório original e recompilar:

```bash
git remote add upstream https://github.com/ResendeGHF/notes.git   # só na primeira vez
git fetch upstream
git merge upstream/main
make apk
```

Para lançar uma versão nova, aumente o número após o `+` em `version:` no `pubspec.yaml`. O Android recusa instalar uma versão com número menor que a atual.

Para trocar ferramentas:

| O quê | Onde |
|---|---|
| Flutter | `FLUTTER_VERSION` e `FLUTTER_SHA256` em `docker/Dockerfile` ([lista oficial](https://docs.flutter.dev/install/archive)) |
| Android SDK/NDK | `docker/Dockerfile`, de acordo com `compileSdk` e `ndkVersion` de `android/app/build.gradle.kts` |
| Pacotes Dart | `make shell`, depois `flutter pub upgrade`; o build usa exatamente o `pubspec.lock` |

A imagem é refeita sozinha quando o `Dockerfile` muda.

## Como funciona

```text
make apk → docker compose → contêiner notes-builder → docker/notes.sh → flutter build apk → dist/
```

| Arquivo | Papel |
|---|---|
| `Makefile` | Atalhos para o usuário |
| `compose.yaml` | Monta o projeto em `/work` e guarda caches no volume `notes_home` |
| `docker/Dockerfile` | Ferramentas e versões |
| `docker/notes.sh` | O que cada comando faz no contêiner |

O script gera, no volume, um `gradle.properties` com prioridade sobre o do projeto. É ele que corrige o caminho do Java (o do projeto aponta para a máquina do autor) e ajusta a memória à máquina atual.

## Problemas comuns

| Sintoma | Solução |
|---|---|
| Build morre sem explicação, `Killed` ou `Gradle daemon disappeared` | Falta de memória. Feche programas ou use `make apk GRADLE_HEAP_MB=2048 GRADLE_WORKERS=2`. No WSL, aumente `memory` em `%UserProfile%\.wslconfig`. |
| `permission denied` no Docker | O usuário não está no grupo `docker` (veja acima). |
| Permissão negada em `/home/builder` | O volume foi criado por outro usuário: `make distclean` e tente de novo. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Há uma versão instalada com outra assinatura. Exporte as notas antes de desinstalá-la. |
| `failed to connect` no `make install` | A porta muda a cada vez que a depuração por Wi-Fi é ligada; confira na tela do aparelho. |
| Erro estranho depois de atualizar | `make clean` e depois `make apk`. |

`make distclean` apaga a imagem e os caches (inclusive os pareamentos). Não apaga a chave nem os APKs.
