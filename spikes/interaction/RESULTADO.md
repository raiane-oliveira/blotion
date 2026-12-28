# Resultado: arrastar cards e rolar 10 mil linhas

**Resposta:** sim, `pkg/ui` sustenta as interações de Board e Table. Rolar 10 mil linhas custa cerca de 1 a 2 ms de CPU do app por quadro. O teste com mouse e teclado reais passou, exceto a roda horizontal física, que o host Linux do `ui` descarta.

Ambiente: Blood 0.0.25, Hyprland, Wayland, tela de 60 Hz, Intel i5-1235U.

## Teste manual

Na raiz do repositório:

```sh
blood run interaction.main
```

Board:

- [x] Arrastar um card para outra coluna: ele segue o ponteiro, e a linha azul mostra onde vai entrar
- [x] Soltar na coluna vazia, no topo, no fim e na posição original
- [x] Esc durante o arraste cancela, e soltar fora da janela também
- [x] Trocar de janela pelo teclado durante o arraste cancela
- [x] Rolar "A fazer" com a roda e arrastar um card, girando a roda também durante o arraste

Table (botão no topo):

- [x] A roda rola as linhas, e o cabeçalho fica fixo
- [x] Shift + roda rola as colunas, e "Nome" fica congelada
- [x] A barra inferior arrasta de uma ponta à outra
- [ ] A roda horizontal do mouse rola as colunas (depende da correção abaixo)

## Critérios

| Critério | Resultado |
|---|---|
| Arrastar entre colunas, com indicação, Esc e soltar fora | Funciona nos testes sem janela |
| 10 mil linhas com tempo por quadro medido | Funciona, abaixo da meta |
| Shift + roda ou barra arrastável | As duas funcionam nos testes sem janela |
| Cálculo do destino testado sem janela | `drop_at`, em `board.blood` |
| Primeira coluna congelada | Funciona |

## Roda horizontal física

- **Bug:** a roda horizontal do mouse não rola a Table com a `ui` da v0.0.25.
- **Causa:** `ptr_axis`, em `pkg/ui/linux/wayland_linux.c`, descarta todo eixo que não seja o vertical, e `x11_linux.c` ignora os botões 6 e 7. É a issue anomalyco/blood#687, ainda aberta; a v0.0.26 tem o mesmo código.
- **Correção:** preencher `HostEvent.a` nesses dois arquivos. O resto do `ui` já converte esse campo em `dx`, e a Table já o usa. O patch da issue, adaptado à v0.0.25, passa nos testes de C do host Linux.
- **Ainda depende dela:** a roda horizontal, em Wayland e X11, e o gesto horizontal do touchpad. Shift + roda e a barra funcionam com a `ui` oficial.
- **Para usar uma `ui` corrigida:** `source: .Git { url, rev, path: "pkg/ui" }`. Todos os pacotes do workspace que dependem de `ui` precisam mudar juntos, assim como os que dividem dependências com ela (`svg` usa `color`). Misturar as fontes falha com `conflicting dependency sources`. `image`, `sql` e `sql.sqlite` podem continuar como `.Blood`.

## Tempo por quadro

```sh
blood run --release interaction.bench.main
```

Leva cerca de 20 s, e a janela precisa ficar visível. Foram 300 quadros por cenário, em uma janela de 1888 x 966 pontos. Tempos em ms:

| Cenário | CPU do app, mediana | p95 | pior | CPU do processo, média | Intervalo, mediana |
|---|---|---|---|---|---|
| Vertical, 72 pt por quadro | 1,3 | 1,6 | 1,8 | 2,6 | 16,7 |
| Horizontal, 24 pt por quadro | 1,0 | 1,3 | 1,5 | 2,2 | 16,7 |
| Salto de 40 linhas por quadro | 2,0 | 2,6 | 6,9 | 3,9 | 16,7 |

- **CPU do app** vai do evento de rolagem até o fim do layout e da codificação do quadro.
- **CPU do processo** inclui também o envio à GPU e as threads do driver, com resolução de 10 ms por cenário.
- **Intervalo** é limitado pelo vsync de 60 Hz (16,7 ms). A meta de 16 ms vale para o trabalho, não para o intervalo.
- O evento de roda foi injetado no app; a latência do compositor não entra.

## Verificado por teste automático

`blood test interaction`, com 13 testes:

- Destino em coluna vazia, topo, fim, fora do board, coluna rolada e posição original.
- Arraste completo, e a roda rolando a coluna durante o arraste.
- Esc chega durante o arraste. O `ui` continua mandando `Move` e `End` depois dele, e o app os ignora.
- A perda de foco (`EV_BLUR`) chega como `Cancel`.
- Um evento de roda horizontal rola as colunas, com e sem Shift.
- Shift + roda chega com o modificador, e a barra vai de uma ponta à outra.
- A coluna congelada não se move, e só as linhas visíveis viram nós.

Os testes de janela usam os mesmos eventos que o host Linux produz, sem passar pelo Wayland.

`blood check`, `blood lint` e `blood test` do workspace também passam em um contêiner Ubuntu 24.04 com Clang 18, sem wgpu nem display.

## Verificado à mão

- Os itens marcados no teste manual, com mouse e teclado físicos.
- Capturas da janela mostram o board, um arraste em curso (card, indicador e origem esmaecida) e a tabela rolada nos dois eixos. O arraste e a rolagem das capturas foram montados pelo estado, não com o mouse.
- No código do host Wayland, a roda carrega os modificadores do teclado, e perder o foco do teclado gera `EV_BLUR`.

## Não verificado

- Roda horizontal física com a `ui` corrigida.
- Touchpad, X11, escala fracionada e outras GPUs.
- Tabela com alturas de linha variáveis, células editáveis ou ícones.

## Limites

- **O arraste fica no board, não no card.** Se o nó arrastado sai da árvore, o `ui` encerra o gesto sem avisar. Isso ocorreria em uma lista virtualizada que rola.
- **`v.scroll` não informa a posição.** O app precisa guardar a rolagem e tratar a roda para calcular o destino. O protótipo faz isso com `v.list`.
- **Padding negativo vira zero.** A coluna cortada na borda usa uma caixa mais estreita alinhada à direita.
- **Coluna congelada:** são duas `v.list` lado a lado com a mesma posição. Se as linhas tiverem altura variável, as duas precisam usar as mesmas alturas.
- **Rolagem automática nas bordas:** viável, mas não implementada. O app controla a rolagem, e o destino é recalculado quando ela muda. Faltaria um temporizador com `cmds.after` enquanto o ponteiro estiver na borda.
- O protótipo não tem barra vertical, rolagem horizontal do board nem arraste pelo teclado.

## Recomendação

Seguir com `pkg/ui` para Board e Table. Incluir a correção da roda horizontal antes da Table definitiva. No app, manter a posição da rolagem no estado, o arraste no contêiner da view e o cálculo do destino em função pura.
