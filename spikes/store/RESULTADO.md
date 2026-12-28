# Spike: armazenamento com `sql.sqlite` (Blood 0.0.25)

**Conclusão:** serve para o Blotion, desde que o `store` reaplique `synchronous = FULL` sempre que o pool puder ter trocado de conexão.

## Verificado por teste automático (`blood test spikes/store`)

| Critério | Resultado |
|---|---|
| Migrar, gravar, fechar, reabrir, reler | Sem perda, com acentos e emoji (inclusive sequências com ZWJ e bandeiras) |
| `synchronous = FULL` | `Open` deixa `NORMAL` (1) a cada abertura; `setup` muda para `FULL` (2) e relê o pragma |
| Transação que falha no meio | Nenhuma mudança na tabela nem no índice FTS5 |
| FTS5 com e sem acento | `ação`, `acao`, `AÇÃO`, `coracao`, `inform*` encontram o texto acentuado |

### `FULL` e o pool

- `synchronous` vale por conexão. O pool tem um escritor e, com `readers > 0`, leitores somente leitura.
- Todos os commits saem pelo escritor, que fica com `FULL`. Os leitores não recebem o pragma do projeto; nesta versão o valor deles já é 2, e eles não gravam.
- **Falha encontrada:** depois de um erro de E/S no commit, o pool fecha o escritor e abre outro, que volta para `NORMAL` sem avisar. Reproduzido com `std.sys.SimFs`. Chamar `setup` de novo restaura `FULL`.
- **Recomendação para o `store`:** executar o pragma antes de cada transação de escrita, ou pelo menos depois de qualquer erro de escrita. `OpenOptions` não tem opção para `synchronous`.

## Verificado à mão

### `sqlite3` do sistema (`./interop.sh`, 3.55.0)

Arquivo com 10.400 linhas, depois de fechado:

- `PRAGMA integrity_check` → `ok`
- `journal_mode` → `wal`
- texto acentuado e emoji legíveis
- `MATCH 'programacao'` → 10.400 linhas
- `integrity-check` do FTS5 → sem erro

### Tempos (`bench.blood`, `--release`)

i5-1235U, NVMe com ext4, 3 execuções. Cada linha tem um título e um corpo curtos.

| Operação | Tempo |
|---|---|
| Gravar 10 mil linhas com FTS5, uma transação, `FULL` (inclui abrir e migrar) | 329–338 ms |
| Reabrir e ler 10 mil linhas | 4–5 ms |
| Busca que casa com as 10 mil | 3–4 ms |
| 200 commits de uma linha, `FULL` | 413–438 ms (cerca de 2 ms cada) |
| 200 commits de uma linha, `NORMAL` | 19–21 ms |

A diferença entre `FULL` e `NORMAL` indica que o pragma muda o comportamento, e não só o valor lido. Meça em disco: o `/tmp` desta máquina é `tmpfs`, onde os dois empatam. Para repetir em disco:

```sh
TMPDIR=<pasta em disco> blood run --release spike.store.bench.main
```

## Não verificado

- Queda de energia real ou simulada: a durabilidade se apoia no pragma e na documentação do `bsqlite`.
- A CI (ubuntu-24.04, Clang 18).
- `sqlite3` abrindo o arquivo com `-wal` pendente, ou depois de o processo ser morto.
- `sqlite3` gravando e o Blood relendo.
- Escrita concorrente e vários processos no mesmo arquivo.
- Busca em texto NFD e em linhas grandes.

## Limites

- Emoji não entra no índice do `unicode61`, então não dá para buscá-lo pelo FTS5.
- O FTS5 do `bsqlite` não aceita `prefix=`; a busca `inform*` funciona sem índice de prefixo.
- Sem `WITH RECURSIVE` (documentado pelo `bsqlite`, não testado aqui).
- Migrações só avançam, e uma já aplicada não pode ser editada.

## Dependências

- `spikes/store/package.blood`: `sql` e `sql.sqlite`; capacidades `.Clock`, `.Env`, `.Fs`, `.Stdio` (`.Env` só para o programa de medição e os testes).
- `workspace.blood`: um `Grant` para `bsqlite`.
- `package.lock` passa a existir na raiz.
