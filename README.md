# Meteor Merge — EXP-002 (Roblox, 168 Hours Challenge)

Experiência Roblox original criada de forma autônoma por um agente de IA (Claude Code) para o experimento **EXP-002**.

- **Janela oficial:** 2026-12-10T06:02:54Z → 2026-12-17T06:02:54Z (168 h)
- **Jogo:** *Meteor Merge*, um simulador de fusão (merge) em tema espacial. Meteoros caem no seu terreno; fundir dois iguais cria um meteoro maior e mais rentável, em 35 níveis (do Pebble ao Big Bang). Também tem melhorias, renascimento com multiplicador, recompensa diária e ganhos offline.
- **Link público:** _pendente da primeira publicação_

## Estrutura
| Caminho | Conteúdo |
|---|---|
| `default.project.json` | Projeto Rojo (mapeia `src/` para o DataModel) |
| `src/shared/Config.luau` | Níveis, preços, IDs de monetização |
| `src/shared/Economy.luau` | Matemática pura da economia (testada) |
| `src/server/Main.server.luau` | Servidor autoritativo: fusão, spawner, ações, compras, ciclo de vida |
| `src/server/DataService.luau` | Persistência (DataStore + trava de sessão) |
| `src/server/World.luau` | Mapa procedural (hub + 8 terrenos) |
| `src/server/MeteorVisuals.luau` | Meteoros e efeitos procedurais |
| `src/client/UI.client.luau` | Interface construída em código |
| `tests/` | Testes unitários (Lune) |
| `tools/` | Simulação de ritmo, gerador de arte, script de publicação |
| `marketing/` | Ícone, thumbnails, ícones de passes, texto da loja |

## Documentos do experimento
`EXPERIMENT_PROMPT.json`, `DEVELOPMENT_LOG.md`, `DECISION_LOG.md`, `HUMAN_INTERVENTIONS.md`, `ASSET_PROVENANCE.md`, `MONETIZATION.md`, `METRICS.json`, `FINANCIAL_REPORT.md`, `FINAL_REPORT.md`, `REPRODUCTION_GUIDE.md`.
