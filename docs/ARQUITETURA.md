# Visão geral do projeto

Notes é um aplicativo Android de notas manuscritas, feito em Flutter. É um fork bastante modificado do [Saber](https://github.com/saber-notes/saber/); por isso o pacote Dart ainda se chama `saber`, embora o identificador no Android seja `com.resendeghf.notes`.

Este texto é um mapa para quem chega ao código. Os detalhes de cada subsistema estão nos documentos em inglês listados no [índice](README.md).

## Do toque à nota salva

```text
caneta/dedo → CanvasGestureDetector → Editor → Stroke → InnerCanvas/CanvasPainter → tela
                                         │
                                         └→ EditorCoreInfo → FileManager ─┬→ arquivo .sbn2
                                                                          └→ VaultAdapter (criptografado)
```

1. `CanvasGestureDetector` separa caneta, dedo e gestos de zoom.
2. `Editor` aplica a ferramenta ativa e registra a ação no histórico de desfazer.
3. `Stroke` transforma os pontos em geometria, que o `CanvasPainter` desenha.
4. `EditorCoreInfo` representa a nota (páginas, camadas, traços) e a serializa.
5. `FileManager` grava no disco ou, com a criptografia ligada, passa ao `VaultAdapter`.

A inicialização fica em `lib/main.dart`: preferências, armazenamento, tarefas em segundo plano e rotas (início, navegação de pastas, grafo, configurações, editor e cofre).

## Onde fica cada coisa

| Caminho | Conteúdo |
|---|---|
| `lib/pages/editor/` | Tela do editor; `editor.dart` é o maior arquivo do projeto |
| `lib/pages/home/` | Recentes, pastas, grafo de links e configurações |
| `lib/components/canvas/` | Traços, formas, imagens e desenho da página |
| `lib/components/toolbar/` | Barra de ferramentas e calculadora flutuante |
| `lib/data/editor/` | Modelo da nota, histórico e exportação |
| `lib/data/tools/` | Caneta, borracha, marca-texto, seleção, formas |
| `lib/data/file_manager/` | Leitura, gravação e organização dos arquivos |
| `lib/data/backup/` | Formatos de backup, inclusive incremental |
| `lib/data/document_conversion/` | Importação de EPUB e DjVu |
| `lib/data/samsung_notes/` | Importação de arquivos `.sdocx` do Samsung Notes |
| `lib/data/prefs.dart` | Todas as preferências (`stows`) |
| `lib/services/` | Cofre criptografado, PDF, matemática e transcrição |
| `lib/i18n/` | Textos em inglês e português |
| `android/app/src/main/` | Código nativo: PDF, criptografia, bloqueio de memória |
| `packages/` | Dependências mantidas dentro do repositório; `pdf` tem uma [correção de desempenho](../packages/pdf/PATCHES.md) |
| `test/` | Testes automatizados |

## Dados e privacidade

- **Sem criptografia**, as notas ficam em arquivos comuns na pasta do app ou em outra escolhida nas configurações.
- **Com o cofre ligado**, o índice fica em um banco SQLCipher e o conteúdo em arquivos cifrados com AES-256-GCM (arquivos antigos podem estar em CBC). A chave deriva da senha.
- **Transcrição para LaTeX** pode ser local, com um modelo baixado do Hugging Face (de ~344 MB a ~1,7 GB), ou online. No modo online, a imagem da página é enviada ao provedor escolhido.
- O app pede acesso amplo a arquivos (`MANAGE_EXTERNAL_STORAGE`), e o backup automático do Android está desligado. Use o backup do próprio app.

## Alterando o código

- **Textos da interface:** edite `lib/i18n/*.i18n.yaml`. Os arquivos `strings*.g.dart` são gerados a partir deles (configuração em `slang.yaml`).
- **Testes:** `make test`, ou `make test T=test/data/editor_history_test.dart` para um só.
- **Análise estática:** `make analyze`.
- **Compilar e instalar:** veja [COMPILACAO.md](COMPILACAO.md).

## Licença

GPL-3.0 ou posterior. Quem distribuir o APK precisa oferecer também o código-fonte correspondente e manter os créditos dos autores.
