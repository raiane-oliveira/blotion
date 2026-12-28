# Resultado: ícones, capas e emoji

**Resposta:** sim. PNG, WebP, SVG e GIF aparecem na janela, e o GIF pode ser animado. O texto da `ui` não desenha emoji colorido no Linux, então o emoji deve ser imagem, de preferência do Twemoji.

Ambiente: Blood 0.0.25, wgpu-native 29.0.1.1, Hyprland, escala 1.

## Teste visual pendente

Na raiz do repositório:

```sh
blood run spike.media.main
```

- [ ] A capa aparece e `Animar GIF` / `Pausar GIF` inicia e para o movimento
- [ ] `icon.png` (azul), `icon.webp` (verde) e `icon.svg` (vermelho e roxo) mostram uma estrela nítida
- [ ] `missing.png` mostra um quadro com `?`
- [ ] Os cinco emoji como imagem estão coloridos e legíveis em 72 e em 20 pontos

## Verificado por teste automático (`blood test spikes/media`)

- PNG, WebP, SVG, GIF e os cinco emoji decodificam com pixels visíveis.
- Arquivo ausente, vazio, que não é imagem, truncado, acima de 20 MB ou acima de 16 milhões de pixels devolve erro, sem encerrar o programa.
- Sem imagem, a tela desenha o ícone padrão no mesmo tamanho (com `ui.FakeShell`).
- O GIF passa por todos os quadros e recomeça. Um GIF truncado para no último quadro bom.
- As sequências com ZWJ, bandeira e U+FE0F levam ao nome certo de arquivo do Twemoji.

## Verificado à mão

Em capturas da janela real:

- Os quatro formatos, o ícone padrão para arquivo ausente e os emoji como imagem aparecem corretamente.
- `v.text` com `🚀 📜 ⌨️ 👩‍💻 🇧🇷`: só `⌨️` aparece, em uma cor. Os demais viram retângulos vazios. O código explica: a `ui` só usa DejaVu Sans ou Noto Sans como reserva e descarta glifos coloridos.
- `v.icon` com `IconKind.Emoji` usa o mesmo caminho de texto no Linux (conferido só no código).

### CPU e memória

Build `--release`, i5-1235U, 14 s por medida, uma execução. CPU em % de um núcleo.

| Capa | CPU | RSS | PSS |
|---|---|---|---|
| Parada, 640 x 200 | 0,4% | 280 MB | 94 MB |
| Animada, 640 x 200, 16 quadros/s | 4,9% | 281 MB | 95 MB |
| Animada, 1500 x 600, atraso de 40 ms | 12,4% | 291 MB | 105 MB |

- O driver informa cerca de 230 MB de memória de GPU nos três casos. O README da `ui` diz que o wgpu reserva blocos grandes, seja qual for o tamanho da janela.
- A memória quase não cresce porque só um quadro fica decodificado por vez.
- O custo do compositor e da GPU não entra na coluna de CPU.

## Decisões recomendadas

**GIF:** animar só a capa da página aberta, com a janela em foco. Miniaturas e capas em Gallery usam o primeiro quadro.

**Emoji:** Twemoji em PNG de 72 x 72.

| Caminho | Tamanho | Licença | Cobertura (3.963 sequências do Unicode 18) |
|---|---|---|---|
| Twemoji 72 x 72 | 4,3 MB | CC BY 4.0, exige crédito visível | Faltam 20: 19 do Unicode 18 e 👁️‍🗨️, que existe com outro nome. Tem as 259 bandeiras e todas as ZWJ |
| Noto Emoji 72 x 72 | 11,7 MB, mais as bandeiras | Apache 2.0 na maioria; bandeiras em domínio público ou isentas | Tem todas as ZWJ. As 259 bandeiras ficam em outra pasta, com outros nomes |
| Fonte do sistema | 0 | A da fonte instalada | Depende da máquina. Exige ler CBDT e GSUB, porque a `ui` não expõe o HarfBuzz |

As contagens de cobertura comparam nomes de arquivo com o `emoji-test.txt`; as imagens não foram abertas. O caminho da fonte do sistema foi avaliado sem protótipo.

## Limites

- **Emoji dentro de texto:** o spike só prova emoji isolado, como ícone. No editor, será preciso reservar o espaço no layout e desenhar a imagem por cima.
- **Loop próprio:** `ui.run` não dá acesso à janela, necessária para enviar imagens. O app precisa de um loop como o de `window.blood`.
- **256 imagens por janela** no Linux. Listas longas precisam liberar as que saem da tela.
- **SVG:** o pacote `svg` não acusa arquivo truncado. O spike exige `</svg>` no fim, o que recusa um arquivo válido com comentário depois dessa tag. Não há suporte a CSS em `<style>`, gradiente radial, máscara, filtro nem texto.
- **Redução:** a `ui` não gera mipmaps. O spike reduz a imagem para perto do tamanho de uso antes de enviá-la.
- **WebP animado** mostra só o primeiro quadro.
- Um GIF cortado depois do primeiro quadro é aceito como imagem parada.
- A decodificação roda na thread da janela; uma imagem grande pode travar a tela por um instante.

## Não verificado

- Clique real no botão; a animação foi ligada com `blood run spike.media.main -- play`.
- Escala fracionada, X11 e outras GPUs.
- Tempo de decodificação de fotos grandes e consumo de bateria.
- SVGs e GIFs reais das páginas do Notion.
