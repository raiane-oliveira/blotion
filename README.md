# Blotion

App desktop nativo para Linux, escrito em [Blood](https://github.com/anomalyco/blood), que recria as partes do Notion de uso pessoal diário: páginas em blocos e databases com as views Table, Board, List e Gallery. É local, offline e de um único usuário.

Em desenvolvimento: o app já abre a janela com barra lateral e navegação e mostra o conteúdo das páginas em modo leitura, ainda sem imagens, ícones, capas e databases. O plano está em [docs/superpowers/specs](docs/superpowers/specs/2026-12-28-blotion-design.md).

## Requisitos

- Linux x86-64-v3
- Blood 0.0.25
- Clang 16 ou mais novo

## Comandos

Na raiz do repositório:

```sh
blood check
blood lint
blood test
blood build app.main -o build/blotion
blood run app.main
```
