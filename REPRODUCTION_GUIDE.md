# Reproduction Guide — Meteor Merge (EXP-002)

## 1. Requisitos
- Rust/cargo (ou binários): `rojo` 7.x, `lune` 0.11+, `stylua`, `selene`.
```bash
cargo install rojo selene stylua lune --locked
```
- Python 3 + Pillow (arte de marketing) e `curl`.
- Para publicar e testar na nuvem: uma **chave de API Open Cloud** com acesso à experiência (`universe-places:write`, `universe:write`, `luau-execution-sessions:write`, `universe.place:write`, `asset:read/write`, `game-pass:write`, `developer-product:write`, `universe-datastores.objects:list/read`, `universe.analytics:read`). Nunca a coloque no repositório: exporte `ROBLOX_API_KEY` ou use um cofre/proxy.

## 2. Destino autorizado
`tools/authorized_target.json` guarda o único Universe/Place em que as ferramentas operam. Para recriar o jogo noutra conta, crie uma experiência nova e troque esses IDs. As ferramentas recusam qualquer outro destino.

## 3. Construir e testar localmente
```bash
rojo build default.project.json -o build/MeteorMerge.rbxl
```
```bash
lune run tests/economy.spec.luau
```
```bash
lune run tools/simulate.luau
```
```bash
selene src
```
O `.rbxl` abre no Roblox Studio. O mapa é gerado ao iniciar o servidor, então use Play. Para persistência no Studio, ative Game Settings → Security → *Enable Studio Access to API Services*.

## 4. Testar num servidor Roblox real (sem Studio)
```bash
ROBLOX_API_KEY=... tools/cloud_test.sh
```
Salva (sem publicar) uma nova versão do place e executa `tests/smoke.server.luau` via Luau Execution API.

## 5. Publicar
```bash
ROBLOX_API_KEY=... UNIVERSE_ID=<id> PLACE_ID=<id> tools/publish.sh Published
```

## 6. Monetização
IDs de passes e produtos em `src/shared/Config.luau`. Para recriar, use as APIs Open Cloud de game passes e developer products (como feito no Dia 1) ou o Creator Dashboard, e atualize os IDs.

## 7. Modelos 3D (Kenney Space Kit, CC0)
```bash
python3 tools/upload_models.py "<pasta>/Models/FBX format"
```
Envia os FBX listados ao inventário do dono e gera `src/shared/ModelAssets.luau`. Sem os assets, o jogo usa modelos procedurais como reserva.

## 8. Métricas
```bash
python3 tools/metrics.py
```
```bash
python3 tools/game_stats.py
```
Snapshots em `metrics/`: Analytics Query API oficial e telemetria anônima do próprio jogo.

## 9. Arte de marketing
```bash
python3 tools/make_art.py
```
