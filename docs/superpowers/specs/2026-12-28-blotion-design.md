# Blotion: design e plano de desenvolvimento

Status: rascunho para revisão.

Blotion é um app desktop nativo para Linux, escrito em Blood, que recria as partes do Notion de uso pessoal diário: páginas em blocos e databases com as views Table, Board, List e Gallery. É local, offline e de um único usuário.

## 1. O que a página "Programação" exige

Levantamento do export HTML e dos 11 CSVs em `meu-workspace-programacao-notion/`.

### Página e blocos

| Encontrado | Ocorrências | Requisito |
|---|---|---|
| Capa em GIF, ícone emoji, fonte mono | 1 | capa, ícone e fonte por página |
| Colunas (4 × 25%, 50/50, 37,5/62,5) | 3 grupos | colunas com proporção livre |
| Link para página | 26 | bloco com ícone e título sempre atualizados |
| Fundo teal em bloco | 4 | cor de texto e de fundo por bloco |
| Database inline | 10 | database dentro da página, inclusive dentro de coluna |
| Divisor | 18 | divisor |
| Lista numerada | 8 itens | numeração automática |
| Heading 1, parágrafo | 1 e 8 | texto e títulos |
| Bookmark | 1 | título, descrição, favicon e URL |
| Tachado e links no meio do texto | vários | rich text inline |
| Ícones emoji, imagem (PNG, SVG, WebP) e nativos do Notion coloridos | 55 emojis e 60 imagens, 10 delas nativas | os três tipos de ícone |

### Databases

| Database | Linhas | Propriedades |
|---|---|---|
| 9 de cursos e livros (um deles, `Untitled`, não aparece na página) | 1 a 16 | Name, Status, Progresso, Aulas assistidas / Total de aulas (ou Páginas), Created |
| Anotações Individuais | 38 | Name, Status (8 áreas, como Back-end e DevOps), Tags, Parent item, Sub-item, Referências, Created |
| Meus links | 104 | Name, URL, Tags, Created |

- **Progresso é calculado.** As 54 linhas batem com `floor(feito / total * 100)`, e dão 0% quando falta um dos números. Exemplos: 13/14 = 92%, 7/13 = 53%, 18/23 = 78%.
- **Números são decimais em formato pt-BR** (`0,5`).
- **Parent item e Sub-item** exigem relação com a própria database e hierarquia de linhas.
- **Os 9 databases de cursos e livros têm quase o mesmo esquema** (só muda aulas ou páginas). Criar um a partir de um modelo é um fluxo real de uso.
- Cada tabela mostra só parte das propriedades, então a visibilidade é por view.

### O que o export não contém

- **O conteúdo das subpáginas**, que aparecem só como links para `app.notion.com`.
- **A configuração das views**: tipo, filtros, ordenação, grupos e cores condicionais.
- **As expressões das fórmulas**, só os resultados.

Por isso, blocos como código, toggle, callout, to-do e imagem entram no escopo por inferência: são comuns em anotações de estudo, mas não aparecem nesta página.

## 2. Escopo

### Incluído

**Blocos:** parágrafo, headings 1 a 3, listas com marcador, numerada e to-do, toggle, citação, callout, código com destaque de sintaxe, divisor, colunas, imagem, bookmark, link para página, subpágina e database (inline ou em página inteira).

**Texto inline:** negrito, itálico, sublinhado, tachado, código, link, cor, fundo e menção a página.

**Propriedades:**

| Grupo | Tipos |
|---|---|
| Básicas | Title, Text, Number (formatos, barra e anel), Select, Multi-select, Status (com grupos), Date (intervalo e hora), Checkbox, URL, Email, Phone, Files |
| Automáticas | Created time, Last edited time, Created by, Last edited by, ID |
| Calculadas e ligadas | Relation (uma ou duas vias), Rollup, Formula |
| Outras | Person (lista local de nomes), Button (ações locais), Place (texto e coordenadas, sem mapa) |

**Recursos das views:**

| Recurso | Table | Board | List | Gallery |
|---|:-:|:-:|:-:|:-:|
| Filtro simples e avançado (E/OU aninhados em até 3 níveis) | ✓ | ✓ | ✓ | ✓ |
| Ordenação por várias propriedades e manual | ✓ | ✓ | ✓ | ✓ |
| Agrupar e subagrupar | ✓ | ✓ | ✓ | ✓ |
| Ocultar, reordenar e recolher grupos | ✓ | ✓ | ✓ | ✓ |
| Cor condicional | linha ou célula | card | linha | card |
| Mostrar, ocultar e reordenar propriedades | ✓ | ✓ | ✓ | ✓ |
| Sub-itens aninhados | ✓ | | ✓ | |
| Cálculos | rodapé e grupo | grupo | grupo | grupo |
| Largura, congelamento e linhas verticais | ✓ | | | |
| Tamanho do card, prévia (capa, conteúdo ou arquivo) e ajuste da imagem | | ✓ | | ✓ |
| Colorir colunas | | ✓ | | |
| Quebra de texto, ícone da página e limite de linhas | ✓ | ✓ | ✓ | ✓ |
| Abrir página ao lado, no centro ou inteira | ✓ | ✓ | ✓ | ✓ |

**App:** barra lateral com árvore e favoritos, abas de views, busca rápida, templates de linha e de database, desfazer e refazer, lixeira, backup, tema claro e escuro.

### Fora do escopo

Colaboração, comentários, permissões, contas, sincronização, Notion AI, automações, publicação web, versão mobile, e views Calendar, Timeline, Chart, Form e Map.

## 3. Viabilidade em Blood 0.0.25

Conferido na documentação, nas issues, no código da tag `v0.0.25` e nos protótipos de `spikes/`. Cada protótipo tem um `RESULTADO.md` com medições e limites.

| Tema | Situação | Decisão |
|---|---|---|
| Janela no Linux | Funciona no Hyprland com `wgpu-native` 29.0.1.1. | Exigir a v29 no pacote |
| `ui` como dependência externa | Compila como dependência `.Blood`; a falha da issue #229 não ocorreu. | Usar a `ui` oficial |
| Acentos (`ç`, `ã`) | Funcionam com o teclado real, via xkb compose. Input methods não funcionam no Wayland (#174). | Sem ação |
| Texto com vários estilos | `layout_rich` sustenta estilos, cursor e seleção; `v.editor` usa uma só fonte. Refazer um bloco longo a cada quadro é lento. | Construir um editor próprio, com o layout guardado por bloco |
| Emoji colorido | O texto do Linux não o desenha. Como imagem funciona em ícones; dentro do texto não foi provado. | Usar Twemoji em PNG, com crédito visível no app |
| GIF animado | Custa de 5% a 12% de um núcleo. | Animar só a capa da página aberta, com a janela em foco |
| Arrastar | `View.on_drag` existe; alvo de soltura não. Se o elemento arrastado sai da tela, o gesto acaba sem aviso. | Calcular o alvo pela geometria e prender o gesto ao contêiner da view |
| Listas longas | `v.list` é virtualizada: 10 mil linhas custam de 1 a 2 ms por quadro. | Usar em Table e List, com a posição da rolagem no estado do app |
| Soltar arquivos na janela, diálogos de arquivo | Não há no Linux (#166, #171). | Colar caminho ou usar seletor externo |
| Rolagem horizontal | O Linux não entrega o evento (#687), e o patch da issue não bastou com um mouse real. | Shift + roda e barra arrastável |
| Escala fracionada | Texto fica suave (#175). O monitor atual usa escala 1. | Sem ação |
| SQLite | `bsqlite` tem FTS5, mas não `WITH RECURSIVE`. Emoji não é pesquisável. Após um erro de disco, a nova conexão volta a `synchronous = NORMAL` sem aviso. | Percorrer árvores em memória; reaplicar `FULL` antes de cada gravação |
| TLS | Não auditado. | Baixar ícones e metadados com o `curl` do sistema |

Blood é pré-alpha e quebra compatibilidade. A versão do compilador fica fixada em `workspace.blood`, e atualizar é uma tarefa separada, nunca misturada com uma feature.

## 4. Arquitetura

### Abordagem

| Opção | Prós | Contras |
|---|---|---|
| **A. App nativo com `pkg/ui`, SQLite e motor de views em memória (recomendada)** | Nativo, uma linguagem, lógica testável sem janela | Editor rico precisa ser construído |
| B. Core em Blood e interface em webview | Editor e emoji prontos | Deixa de ser nativo e exige JavaScript |
| C. Interface de terminal com `pkg/tui` | Menos risco gráfico | Não comporta Gallery, capas nem o visual do Notion |

A opção A segue, sustentada pelos protótipos da fase 0. O núcleo não depende da interface.

### Pacotes

```text
blotion/
  workspace.blood
  core/       tipos, operações, fórmulas e motor de views; sem I/O
  store/      SQLite, migrações, busca e arquivos
  importer/   export do Notion para operações do core
  app/        janela, editor, views e entrada do programa
```

`store`, `importer` e `app` dependem de `core`. `core` declara `caps: []`, mas isso não basta para mantê-lo sem I/O: uma função com `needs` ainda usa o acesso de quem a chama. Por isso, nenhuma função pública de `core` declara `needs` de disco, rede ou relógio; datas e ids novos chegam como argumentos.

### Fluxo de dados

```text
evento -> Msg -> Operação -> core aplica -> store grava em transação
                                 |
                                 +-> ViewModel recalculado -> draw
```

- Toda mudança é uma `Operação` com inversa. Desfazer, refazer e importar usam o mesmo caminho.
- Digitação é agrupada e gravada após uma pausa curta, ao trocar de bloco e ao fechar.
- Se a gravação falha, o app mantém a mudança em memória, mostra o erro e tenta de novo. Nunca indica "salvo" sem confirmação.

### Modelo de dados

| Tabela | Conteúdo |
|---|---|
| `page` | título, ícone, capa, fonte, largura, pai, ordem, `database_id` quando é linha, datas, exclusão |
| `block` | página, bloco pai, ordem, tipo, texto, marcas e atributos |
| `database` | título, ícone, página hospedeira, exclusão |
| `property` | database, nome, tipo, configuração, ordem |
| `value` | linha, propriedade, valor tipado em JSON |
| `relation` | propriedade, origem, destino, ordem |
| `view` | database, bloco que a exibe, nome, tipo, configuração, ordem |
| `asset` | hash, tipo, nome original |
| `page_fts` | índice de busca |

- Uma linha de database é uma página, como no Notion.
- A ordem usa chaves fracionárias, então mover um item altera um só registro.
- Arquivos ficam em `~/.local/share/blotion/assets/`, nomeados por hash. O banco fica ao lado.
- `synchronous = FULL`, reaplicado antes de cada transação de gravação, para não perder commits numa queda de energia.

### Motor de views

É uma função pura, compartilhada pelas quatro views:

```text
linhas -> calculadas -> filtro -> ordenação -> grupo -> subgrupo -> sub-itens -> cálculos -> cores -> ViewModel
```

Ele roda em memória, e não em SQL, porque filtros, ordenação e grupos podem usar fórmulas e rollups. A meta é recalcular 10 mil linhas em menos de 50 ms; o maior database atual tem 104.

Regras definidas:

- **Grupos:** por opção em Select e Status; por valor em Checkbox, Person e Relation; por dia, semana, mês ou ano em Date; por intervalo em Number; por texto exato ou inicial em Text. Linhas sem valor vão para "Sem valor".
- **Multi-select e Relation:** a linha aparece em cada grupo a que pertence.
- **Arrastar entre grupos** grava o valor do grupo de destino. É bloqueado se o grupo vem de propriedade calculada.
- **Arrastar com ordenação ativa** pede para remover a ordenação.
- **Cor condicional:** regras em ordem; vale a primeira que casar para cada alvo.
- **Criar linha numa view filtrada ou agrupada** preenche os valores que a fariam aparecer, quando isso é inequívoco.

### Fórmulas

Lexer, parser, verificação de tipos e avaliador em `core`. A sintaxe segue o Notion: `prop("Nome")`, operadores, `if`, `ifs`, `let`, e funções de texto, número, data e lista. Referências são guardadas pelo id da propriedade, então renomear não quebra a fórmula. Ciclos entre fórmulas e rollups são recusados ao salvar. Erro de avaliação aparece na célula, sem afetar as demais.

### Editor de blocos

- Cada bloco tem um texto e uma lista de marcas por intervalo.
- `layout_rich` posiciona o texto; o app desenha cursor e seleção e trata teclado e mouse.
- `/` abre o menu de blocos. Atalhos Markdown (`#`, `-`, `1.`, `[]`, `>`, ` ``` `) convertem o bloco.
- Seleção funciona dentro de um bloco e entre blocos inteiros. Seleção parcial que cruza blocos fica para depois da fase 3.

## 5. Fases

Cada fase termina com algo utilizável, com os testes passando e com `blood check` e `blood lint` limpos.

### Fase 0: provar a base

Protótipos descartáveis que respondem às dúvidas da seção 3.

1. Instalar `wgpu-native` e abrir uma janela de um projeto externo no Hyprland.
2. Digitar `ação, você, à, ü` num campo de texto.
3. Desenhar um parágrafo com negrito, link e tachado, com cursor e seleção por mouse.
4. Mostrar emoji, SVG, PNG, WebP e GIF como ícone ou capa.
5. Arrastar um card entre duas colunas.
6. Rolar uma tabela de 10 mil linhas.
7. Gravar e reler com `sql.sqlite`, e abrir o arquivo com o `sqlite3` do sistema.

**Critério de saída:** itens 1, 2, 3 e 7 funcionam. Se 1 ou 3 falhar sem contorno razoável, a abordagem B volta à mesa antes de qualquer outra fase.

**Resultado:** os sete itens funcionam, com teste manual em janela real. A interface segue com `pkg/ui`. Os limites encontrados estão na seção 3.

### Fase 1: núcleo e armazenamento

- Tipos de página, bloco, propriedade, valor e view.
- Operações com inversa e ordem fracionária.
- Esquema SQLite, migrações, arquivos por hash e backup automático ao abrir.
- `synchronous = FULL` em toda gravação, inclusive depois de um erro de disco.

**Pronto quando:** testes de propriedade mostram que aplicar e desfazer qualquer operação restaura o estado, e que gravar e reler preserva tudo.

### Fase 2: importar e ler

- Importador do HTML e dos CSVs, com datas e decimais pt-BR, ids originais e relatório do que não foi convertido.
- Importar de novo atualiza sem duplicar e não sobrescreve o que foi editado no Blotion.
- Janela com barra lateral, navegação e temas.
- Página em modo leitura com todos os blocos da seção 1; databases como tabela simples.

**Pronto quando:** "Programação" abre com colunas, capa, ícones e os 10 databases inline, com as contagens de linhas iguais às dos CSVs.

### Fase 3: editor

- Edição de texto, marcas, links e menções.
- Menu `/`, atalhos Markdown, criar, mover, duplicar e excluir blocos.
- Colunas criadas e redimensionadas com o mouse.
- Copiar e colar texto e Markdown. Desfazer e refazer.

**Pronto quando:** dá para recriar a página "Programação" do zero só com o Blotion.

### Fase 4: databases e Table

- Criar database inline ou de página inteira, e editar o esquema.
- Propriedades básicas e automáticas, cada uma com seu editor de célula.
- Table completa: teclado, seleção, largura, ordem, congelamento, quebra e rodapé de cálculos.
- Abrir a linha como página: ao lado, no centro ou inteira.
- Várias views por database, em abas.
- Troca de tipo de propriedade, com aviso quando houver perda.

**Pronto quando:** os databases de cursos podem ser mantidos no Blotion, exceto a coluna Progresso, que mostra o valor importado.

### Fase 5: motor de views

- Filtros simples e avançados, com operadores próprios de cada tipo.
- Ordenação múltipla, agrupamento, subagrupamento e cálculos.
- Cor condicional.
- Painel de configuração da view, comum a todas as views.

**Pronto quando:** cada operador tem testes por tipo, incluindo valor vazio, e a meta de 50 ms é medida.

### Fase 6: propriedades calculadas e ligadas

- Relation, Rollup, Formula e Button.
- Sub-itens com hierarquia, inclusive com filtro ativo.
- Editor de fórmula com prévia e indicação de erro.

**Pronto quando:** Progresso é uma fórmula viva que reproduz todos os valores do export, e "Anotações Individuais" mostra seus sub-itens.

### Fase 7: Board, List e Gallery

- **Board:** colunas, subgrupos em faixas horizontais, arrastar cards e colunas, cores.
- **List:** linhas compactas com propriedades à direita.
- **Gallery:** grade adaptável, com prévia por capa, conteúdo ou arquivo.
- Todas as customizações de layout da seção 2.

**Pronto quando:** trocar o tipo da view preserva filtros, ordenação, grupos e cores, e toda a matriz de recursos funciona.

### Fase 8: uso diário

- Busca rápida (Ctrl+K ou Ctrl+P) em títulos, conteúdo e propriedades.
- Templates de linha e de database, começando pelo de curso ou livro.
- Lixeira, favoritos e recentes.
- Exportação para Markdown e CSV.
- Pacote para Arch com `.desktop`, ícone e `wgpu-native`.

**Pronto quando:** o Blotion substitui o Notion nessa página por duas semanas sem perda de dados.

### Ordem e dependências

```text
0 -> 1 -> 2 -> 3
          2 -> 4 -> 5 -> 6
                    5 -> 7
               3, 6, 7 -> 8
```

As fases 3 e 4 são independentes. As fases 6 e 7 também.

A fase 3 é a de maior risco técnico, e as fases 5 e 6 têm o maior volume de regras.

## 6. Testes

| Camada | Como |
|---|---|
| `core` | testes unitários e de propriedade: operações, ordem, filtros, ordenação, grupos e fórmulas |
| `store` | SQLite em memória; migrações a partir de cada versão anterior; falha no meio da gravação |
| `importer` | trechos sintéticos versionados; o export real fica local, fora do git |
| `app` | `ui.FakeShell`: cliques, teclado e foco sem janela |
| Janela real | roteiro manual curto por fase, com captura de tela |

## 7. Riscos

| Risco | Mitigação |
|---|---|
| `pkg/ui` não servir no Linux | base provada na fase 0; núcleo independente da interface |
| Atualização do Blood quebrar o código | versão fixada; atualização isolada |
| Perda de dados | transações, `synchronous = FULL`, backups rotativos, exportação aberta; manter o Notion até o fim da fase 8 |
| Editor crescer sem controle | seleção parcial entre blocos adiada; só os blocos listados |
| "Todas as propriedades" atrasar as views | básicas na fase 4; calculadas na fase 6 |

## 8. Migração dos dados

O export atual basta para as fases 0 a 2. Para trazer o conteúdo das anotações, é preciso exportar de novo em HTML, com a opção de incluir subpáginas e todo o conteúdo. Views, filtros e fórmulas são recriados no Blotion; capturas de tela das views atuais servem de referência.
