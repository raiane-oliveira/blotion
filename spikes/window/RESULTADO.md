# Resultado: janela nativa e acentos no Wayland

**Resposta:** sim, um projeto externo abre uma janela nativa com `ui` como dependência `.Blood`, sem copiar `pkg/ui`. Falta confirmar os acentos com o teclado real.

Ambiente: Blood 0.0.25, Clang 23, wgpu-native 29.0.1.1 em `/usr`, Hyprland 0.57.2.

## Teste manual pendente

Na raiz do repositório:

```sh
blood run window.main
```

Clique no campo e digite `ação, você, à, ü`. O texto aparece embaixo do campo e a linha de status muda para `Confere`. O botão `Limpar` apaga tudo.

- [ ] Digitação com o teclado real mostra o texto correto

## Verificado por teste automático

- `blood test window`: com `ui.FakeShell`, os caracteres acentuados, já compostos, chegam ao estado pelo campo, e o botão limpa o texto. Não passa por Wayland nem por teclas mortas.
- `blood check`, `blood lint` e `blood test` do workspace passam em um contêiner Ubuntu 24.04 com Clang 18, sem wgpu nem display, **desde que `blood pkg fetch` rode antes**.

## Verificado à mão

- `blood build window.main` funciona. A falha de anomalyco/blood#229 não ocorreu, e a biblioteca em `/usr/lib` foi encontrada sem configuração extra.
- `hyprctl clients` mostra a janela mapeada e com `xwayland: false`. Uma captura mostra o campo, o botão e os acentos do texto fixo desenhados corretamente.
- Tabelas de compose do sistema, consultadas direto na libxkbcommon: `ã`, `ê`, `à` e `ü` saem certos em `en_US.UTF-8` e `pt_BR.UTF-8`. Já `´` + `c` gera `ç` em `pt_BR`, mas `ć` em `en_US`.

## Não verificado

- Digitação e clique reais na janela.
- Fechar pelo compositor, redimensionar, escala fracionada, X11 e outras GPUs.

## Limites

- **`ç` depende do locale:** em `en_US.UTF-8`, quem usa `´` + `c` precisa de uma regra em `~/.XCompose`. O host do `ui` lê esse arquivo por meio da libxkbcommon.
- **CI:** qualquer dependência `.Blood` exige `blood pkg fetch` antes de `blood check`; sem isso, os três comandos falham em uma máquina limpa.
- **Sem os headers gráficos**, o build passa, mas o programa sai com código 2 ao abrir a janela.
- O tamanho pedido (480 x 260) é ignorado quando o Hyprland organiza a janela em tiling.
- A classe da janela é derivada do título (`blotion-spike:-janela`), o que afeta regras do Hyprland.
- Input methods não funcionam no Wayland, segundo o README do `ui`.

## Recomendação

Seguir com `pkg/ui` como dependência `.Blood`, sem cópia no repositório, se o teste manual passar. Antes de integrar, incluir `blood pkg fetch` na CI.
