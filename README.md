# verko.

![verko.](assets/verko.svg)

**by aunvek & GPT-6.2** — painel Luau underground.

## Loader

Com `verko.lua` publicado na branch `main`:

```lua
loadstring(game:HttpGet('https://raw.githubusercontent.com/aunvek/verko/main/verko.lua'))()
```

Revise código remoto antes de executá-lo. Depende de ambiente com `loadstring` e `game:HttpGet`.

## Funções

- Abas combat/visual/misc; painel arrastável; tecla Insert; botão de fechar.
- Mira assistida pelo botão direito, FOV, suavização, checagem de equipe e raycast.
- Destaques `Highlight`, crosshair, FPS e limpeza de conexões.
- Tema preto, branco envelhecido e vermelho escuro.

## Limitações

**Não testado no Duelos de Nexus nem no Solara.** Não há manipulação específica de armas.

O arquivo SVG contém o logotipo vetorial; o banner com a Makima ainda não está embutido no painel. Para imagem dentro de `ImageLabel`, é necessário disponibilizá-la como asset Roblox (`rbxassetid://...`).
