# Resultado: texto com vários estilos, cursor e seleção

**Resposta:** sim, dá para construir o editor de blocos sobre `layout_rich`. O projeto pode seguir com `pkg/ui`. Falta só o teste com teclado e mouse reais.

Ambiente: Blood 0.0.25, wgpu-native 29.0.1.1, Hyprland 0.57.2, escala 1, fonte Noto Sans.

## Teste manual pendente

Na raiz do repositório:

```sh
blood run richtext.main
```

- [ ] Clicar em cada estilo põe o cursor onde foi o clique
- [ ] Arrastar por mais de uma linha seleciona o trecho
- [ ] `←` `→` `↑` `↓`, `Home` e `End` movem o cursor; com `Shift`, selecionam
- [ ] Digitar `ação, você` no meio do negrito mantém o negrito; no fim do link, o texto sai do link
- [ ] `Backspace` e `Delete` apagam um caractere, ou a seleção

## Critérios

| Critério | Resultado |
|---|---|
| Parágrafo com negrito, itálico, tachado, código e link, com quebra | Funciona |
| Cursor por clique e setas, entre estilos e com acentos | Funciona; falta o clique real |
| Seleção por arraste e Shift + setas | Funciona; falta o arraste real |
| Digitar e apagar mantém as marcas | Funciona |
| Propriedade: nenhuma marca fora do texto | Passa |

## Verificado por teste automático

`blood test richtext`, sem janela:

- **Propriedade com `std.Tape`:** até 39 operações por caso; passou também com 300 sementes. Além dos limites do texto, confere que cursor e marcas ficam em limites válidos e que marcas iguais não se sobrepõem. Um erro posto de propósito em `Doc.replace` foi detectado.
- Regras das marcas ao digitar, substituir e apagar.
- Clique, arraste, setas e texto acentuado entram como eventos do host (`EV_DOWN`, `EV_KEY`, `EV_TEXT`) e passam pelo `on_input` do parágrafo. As larguras são fixas, não as da fonte.

## Verificado à mão

- **O cursor bate com o desenho.** `blood run richtext.probe.main` desenha fora da tela com as fontes reais e lê os pixels: o maior erro foi de 0,33 px, nas cinco faces e em uma linha que mistura todas. Não roda na CI, porque exige GPU e fontes.
- **Tecla morta chega ao `on_input`.** Na janela Wayland, com teclas enviadas pelo compositor (`send_shortcut`), `ç`, `ã`, `é` e `õ` entraram no texto. `Backspace`, `End`, setas e Shift + setas também funcionaram.
- **CI:** `blood check`, `blood lint` e `blood test` do workspace passam em um contêiner Ubuntu 24.04 com Clang 18, sem wgpu nem display.
- **Tempo por quadro**, medido com código temporário em build otimizado, sem contar a GPU: 0,3 ms com 144 bytes de texto, 2,7 ms com 1.440 e 12 ms com 5.760.

## Não verificado

- Teclado e mouse físicos.
- Escala diferente de 1, outras fontes, X11 e troca de escala com a janela aberta.

## Como funciona

- **Medição:** `RichMeasurer` é puro e não consegue consultar a janela; só `View.measure_text` consegue. Por isso `FontTable` mede antes cada caractere e cada par de vizinhos (o par traz o kerning) e o layout lê essa tabela. A diferença para a fonte real foi de no máximo 0,16 pt por run.
- **Desenho:** um `v.text_box` por run, posicionado por `pad` dentro de um `v.stack`. Seleção, cursor, sublinhado, tachado e fundo do código são `v.rect`. `v.canvas` foi descartado porque não desenha texto e tem limite de traços.
- **Fim de uma marca:** digitar no fim continua negrito, itálico, tachado e código, mas não o link. Digitar no início nunca entra na marca. Texto que substitui uma seleção herda as marcas do primeiro caractere dela.

## Faces no Linux

| Estilo | Origem |
|---|---|
| Negrito | `ui.FACE_BOLD` |
| Código | `ui.FACE_MONO`, só no peso normal |
| Itálico e negrito itálico | **Não existem prontas.** São registradas com `Window.font`, pelo nome PostScript |

O protótipo tenta Noto, DejaVu e Liberation. Sem nenhuma delas, o itálico aparece como texto normal.

## Limites

- **Emoji não aparece:** o texto mostra quadrados. Cursor e exclusão já tratam um emoji com ZWJ como um só caractere, mas o desenho precisa de imagens (`InlineAtom` reserva o espaço no layout).
- **`ui.run` não serve:** não dá acesso à janela para registrar as faces. É preciso `Window.open` com `run_with`.
- **Largura:** a medição aceita 256 textos novos por passada e guarda 1.024 por janela. Uma página com muitos blocos pode passar disso.
- **Custo:** o layout é refeito a cada evento. O editor real deve guardar o layout por bloco.
- **Borda da letra:** o host corta o texto na caixa do run, então uma letra itálica pode perder um pouco do lado esquerdo.
- **Palavra maior que a linha:** no ponto da quebra, o cursor sempre aparece na linha de baixo.
- Texto da direita para a esquerda não é suportado.

## Recomendação

Seguir com `pkg/ui` e o editor próprio. Na fase 3, guardar o layout por bloco e desenhar emoji como imagem. O modelo (`model.blood`) pode servir de base para `core`; hoje ele só depende de `ui` para andar por caracteres (`ui.edit_step` e `ui.edit_snap`).
