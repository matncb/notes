# Notes

Aplicativo Android de notas manuscritas, para celular e tablet, feito em Flutter.

Esta é a versão mantida por [@matncb](https://github.com/matncb), um fork de [ResendeGHF/notes](https://github.com/ResendeGHF/notes), que por sua vez deriva do [Saber](https://github.com/saber-notes/saber/). Ela segue um caminho próprio, independente dos dois projetos.

## O que o app faz

- Escrita à mão com canetas, marca-texto, formas, borracha e seleção
- Anotação de PDFs e importação de EPUB, DjVu e Samsung Notes (`.sdocx`)
- Pastas, links entre notas e visualização em grafo
- Cofre criptografado por senha e backup
- Calculadora e transcrição de páginas para LaTeX, local ou online

## O que muda nesta versão

Por enquanto, o app é o mesmo do projeto de origem. As mudanças estão em volta dele:

- compilação em Docker, com um só comando;
- documentação em português.

## Compilar e instalar

Com `git`, `make` e Docker instalados:

```bash
git clone https://github.com/matncb/notes.git
cd notes
make apk    # gera dist/notes-release.apk
```

Copie o APK para o aparelho e abra-o, ou instale por Wi-Fi com `make install`. É preciso um aparelho ARM de 64 bits. `make help` lista os demais comandos.

## Documentação

- [Visão geral do projeto](docs/ARQUITETURA.md): como funciona e onde fica cada parte do código
- [Compilação e instalação](docs/COMPILACAO.md): máquina nova, instalação, chave de assinatura e problemas comuns
- [Documentação técnica](docs/README.md): detalhes dos subsistemas, em inglês

## Créditos e licença

- **Adil Hanney** ([@adil192](https://github.com/adil192)): autor do Saber, o aplicativo original
- **Gustavo Henrique Freitas de Resende** ([@ResendeGHF](https://github.com/ResendeGHF)): autor do fork que deu origem a esta versão. Segundo ele, a interface foi redesenhada com código gerado por IA (Gemini).

Distribuído sob a **GNU GPL v3.0 ou posterior** (veja [LICENSE.md](LICENSE.md)), a mesma licença dos projetos de origem. Os direitos autorais de cada arquivo seguem a especificação [REUSE](https://reuse.software/).
