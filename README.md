# Notes

Aplicativo de notas manuscritas para celulares e tablets Android, feito em Flutter.

- Escrita à mão com canetas, marca-texto, formas, borracha e seleção
- Anotação de PDFs e importação de EPUB, DjVu e Samsung Notes (`.sdocx`)
- Pastas, links entre notas e visualização em grafo
- Cofre criptografado por senha e backup
- Calculadora e transcrição de páginas para LaTeX, local ou online

Esta versão é mantida por [@matncb](https://github.com/matncb), a partir de [ResendeGHF/notes](https://github.com/ResendeGHF/notes), que deriva do [Saber](https://github.com/saber-notes/saber/).

## Início rápido

A compilação roda inteira em Docker, então você não precisa instalar Flutter, Java nem o Android SDK. São necessários:

- `git`, `make` e [Docker](https://docs.docker.com/get-started/get-docker/) com Compose v2
- cerca de 20 GB livres em disco e, de preferência, 8 GB de RAM
- no Windows, tudo dentro do [WSL 2](https://learn.microsoft.com/windows/wsl/install), com a integração WSL ligada no Docker Desktop

```bash
git clone https://github.com/matncb/notes.git
cd notes
make apk
```

O resultado é `dist/notes-release.apk`, o arquivo de instalação do Android. A primeira execução baixa vários GB e é demorada; as seguintes usam o cache.

Antes de usar o app com notas que você não quer perder, [guarde uma cópia da chave de assinatura](#chave-de-assinatura).

## Instalar no celular ou tablet

O mesmo APK serve para os dois. O aparelho precisa ser ARM de 64 bits, como quase todos os atuais.

### Copiando o APK

É o jeito mais simples. Envie `dist/notes-release.apk` para o aparelho (cabo, Google Drive etc.), toque no arquivo e permita a instalação de fontes desconhecidas quando o Android pedir. No WSL, `explorer.exe dist` abre a pasta no Windows.

### Por Wi-Fi

O computador instala o app direto no aparelho, sem cabo. É prático para quem instala versões novas com frequência. Requer Android 11 ou mais recente, com os dois na mesma rede.

1. **Ative a depuração por Wi-Fi.** Nas Configurações do Android, toque sete vezes em *Número da versão* (em *Sobre o telefone*; na Samsung, em *Informações do software*). Isso libera o menu *Opções do desenvolvedor*, onde fica a **Depuração por Wi-Fi**.
2. **Pareie o computador**, uma vez por aparelho. Em *Depuração por Wi-Fi → Parear o dispositivo com um código*, use o endereço e o código exibidos:

   ```bash
   make pair DEVICE=192.168.0.10:41234 CODE=123456
   ```

3. **Instale.** Use o endereço da tela principal da Depuração por Wi-Fi. A porta é diferente da de pareamento e pode mudar a cada uso:

   ```bash
   make install DEVICE=192.168.0.10:37000
   ```

## Chave de assinatura

Todo APK é assinado com uma chave, e o Android só atualiza um app se a nova versão tiver a mesma assinatura. O primeiro `make apk` cria uma chave sua, que fica apenas no seu computador e fora do git. Os próximos builds a usam automaticamente: nada pede a chave nem a senha.

**Só está testando o app?** Pode ignorar esta seção. Se a chave se perder, basta desinstalar o app e instalar de novo.

**Tem notas que quer manter?** Guarde uma cópia da chave. Sem ela, se o computador quebrar ou a pasta do projeto for apagada, você só conseguirá instalar uma nova versão depois de desinstalar o app, o que pode apagar as notas. Basta fazer uma vez:

```bash
make backup-key
```

O comando gera `~/notes-key-backup.tar.gz`, com a chave e a senha dela. Guarde o arquivo fora do computador e não o compartilhe. Ele **não contém suas notas**; para elas, use o backup do próprio aplicativo.

Para compilar em outra máquina com a mesma chave, extraia o backup na raiz do projeto antes do primeiro build:

```bash
tar -xzf ~/notes-key-backup.tar.gz
```

## Atualizar

```bash
git pull
make apk
```

Instale por cima da versão atual, sem desinstalá-la, para manter as notas.

## Comandos

| Comando | O que faz |
|---|---|
| `make help` | Lista os comandos |
| `make apk` | Gera o APK de uso em `dist/` |
| `make debug` | Gera o APK de depuração, mais lento e com mais informações de erro |
| `make verify` | Mostra versão, assinatura e hash do APK |
| `make pair` / `make install` | Pareia e instala por Wi-Fi |
| `make logs` | Mostra os logs do app no aparelho, por Wi-Fi |
| `make backup-key` | Copia a chave de assinatura para a sua pasta pessoal |
| `make keystore` | Cria a chave, se não existir (`make apk` já faz isso) |
| `make test` / `make analyze` | Roda os testes / a análise estática do código |
| `make shell` / `make doctor` | Abre um terminal no contêiner / verifica as ferramentas dele |
| `make image` | Cria ou atualiza a imagem Docker (os outros comandos já fazem isso) |
| `make clean` | Apaga os arquivos de build |
| `make distclean` | Apaga a imagem e os caches Docker do projeto |

`clean` e `distclean` não apagam a chave nem os APKs prontos.

## Problemas comuns

| Sintoma | Solução |
|---|---|
| `Cannot connect to the Docker daemon` | O Docker não está em execução. |
| `permission denied` no Docker (Linux) | `sudo usermod -aG docker $USER` e entre de novo na sessão. |
| `Killed` ou `Gradle daemon disappeared` | Falta de memória: `make apk GRADLE_HEAP_MB=2048 GRADLE_WORKERS=2`. |
| `failed to connect` no `make install` | Confira a rede e a porta exibida no aparelho. |
| *App não instalado* ou `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Pode haver uma versão com outra assinatura. Faça backup das notas no app antes de desinstalá-la. |
| Erro estranho após atualizar | `make clean` e depois `make apk`. |

Mais detalhes em [Compilação e instalação](docs/COMPILACAO.md). Se nada resolver, [abra uma issue](https://github.com/matncb/notes/issues).

## Documentação

- [Visão geral do projeto](docs/ARQUITETURA.md): como funciona e onde fica cada parte do código
- [Compilação e instalação](docs/COMPILACAO.md): como o build funciona e como atualizar as ferramentas
- [Plano de trabalho](docs/WORK_PLAN.md): o que está planejado e o andamento
- [Documentação técnica](docs/README.md): detalhes dos subsistemas, em inglês

## Créditos e licença

- **Adil Hanney** ([@adil192](https://github.com/adil192)): autor do Saber, o aplicativo original
- **Gustavo Henrique Freitas de Resende** ([@ResendeGHF](https://github.com/ResendeGHF)): autor do fork que deu origem a esta versão. Segundo ele, a interface foi redesenhada com código gerado por IA (Gemini).

Distribuído sob a **GNU GPL v3.0 ou posterior** (veja [LICENSE.md](LICENSE.md)). Quem distribuir o app precisa oferecer também o código-fonte. Os direitos autorais de cada arquivo seguem a especificação [REUSE](https://reuse.software/).
