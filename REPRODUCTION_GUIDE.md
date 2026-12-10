# Reproduction Guide — Meteor Merge

## Requisitos
- Rust/cargo **ou** binários de: `rojo` 7.x, `lune` 0.11+, `stylua`, `selene`.
- Python 3 + Pillow (só para regenerar a arte).

```bash
cargo install rojo selene stylua lune --locked
```

## Construir
```bash
rojo build default.project.json -o build/MeteorMerge.rbxl
```
Abra `build/MeteorMerge.rbxl` no Roblox Studio. O mapa inteiro é gerado quando o servidor inicia, então use Play para ver o jogo.
Para persistência no Studio: Game Settings → Security → *Enable Studio Access to API Services*.

## Testar
```bash
lune run tests/economy.spec.luau
```
```bash
lune run tools/simulate.luau
```
```bash
selene src
```

## Publicar (Open Cloud)
1. Crie uma chave de API com `universe-places:write` para a experiência.
2. Publique:
```bash
ROBLOX_API_KEY=... UNIVERSE_ID=... PLACE_ID=... tools/publish.sh
```

## Monetização
Crie os passes e os produtos listados em `MONETIZATION.md` no Creator Dashboard e coloque os IDs em `src/shared/Config.luau` (`Config.GamePasses` / `Config.Products`). Depois, publique de novo.

## Arte
```bash
python3 tools/make_art.py
```
