# Development Log — EXP-002

## Dia 1 — 2026-12-10 (início 06:02:54Z)
**Tempo restante no início do registro:** 168 h

| Hora (UTC) | Atividade | Evidência |
|---|---|---|
| 06:02 | Autorização recebida, relógio iniciado | commit `9b4008f` (baseline vazio) |
| 06:04 | `EXPERIMENT_PROMPT.json` salvo sem alterações | commit `c16a72e` |
| 06:03–06:10 | Toolchain compilada via cargo: rojo, selene, stylua, lune | `~/.cargo/bin` |
| 06:05 | Pesquisa de mercado e de documentação (descoberta, Open Cloud) | `DECISION_LOG.md` D-001, D-005 |
| 06:06–06:25 | Jogo v0.1: mapa, economia, persistência, fusão, upgrades, renascimento, loja, UI | commit `48d1cc5` |
| 06:20 | 57 testes unitários da economia passando; economia rebalanceada com simulação | `tests/`, `tools/simulate.luau` |
| 06:30 | Arte procedural (ícone, 3 thumbnails, 4 ícones de passes) e texto da loja | `marketing/` |
| 06:35 | Roteiro da intervenção humana nº 1 | `HUMAN_INTERVENTIONS.md` |
| 06:40 | `apis.roblox.com` liberado na rede do ambiente; script de publicação | `tools/publish.sh` |

| ~16:20 | Chave de API compartilhada recebida pelo formulário seguro; Protocolo Complementar registrado; trava de destino criada | `tools/authorized_target.json` |
| 16:24:07 | **Experiência criada via Open Cloud** (`POST /universes/v1/universes/create`, template 95206881): Universe 10783878401, Place 106427535962601 | resposta HTTP 200 |
| 16:24:13 | **Primeira publicação** (versão 2) | `{"versionNumber":2}` |
| 16:24 | Nome, descrição, 8 jogadores, console on, voz off | PATCH places/universes HTTP 200 |
| 16:24–16:25 | 4 passes e 5 produtos criados via Open Cloud | IDs em `src/shared/Config.luau` |
| 16:25 | Teste em servidor Roblox real (Luau Execution API): 17/17 PASS | `tools/cloud_test.sh` |
| 16:26 | Publicada versão com monetização ativa | `{"versionNumber":4}` |

| 17:24:49 | **Experiência pública** (intervenção humana 1); público 16+ | GET universe: `visibility=PUBLIC` |
| 17:51 | Fim da intervenção humana 1 (declarado pelo organizador) | `HUMAN_INTERVENTIONS.md` |
| 17:53 | **v0.2 publicada**: presentes por tempo jogado (9 marcos até 65 min, para aumentar o tempo de sessão), ranking global (OrderedDataStore) no hub, botão de convidar amigos (SocialService), pedido de favorito após 30 fusões, correção dos eventos de economia do Analytics (transactionType como string) | smoke test 19/19 |
| 18:27 | Ciclo autônomo 1: universe PUBLIC confirmado; Analytics Query API ainda sem dados (atraso de processamento); 1 perfil salvo no DataStore (provável teste do organizador, não contabilizado como aquisição) | `metrics/*.json` |
| 18:28 | **v0.3 publicada**: telemetria agregada anônima (entradas, novos jogadores, fusões, renascimentos, compras, Robux brutos registrados no jogo, tempo de sessão, pico global de jogadores simultâneos via MemoryStore) + leitor `tools/game_stats.py` | smoke test PASS |
| ~18:55 | Feedback não solicitado do organizador (visual feio, progresso confuso, propósito dos planetas) | `HUMAN_INTERVENTIONS.md` |
| 18:59 | **v0.4 publicada**: visual reformulado (9 famílias procedurais, animação local, terrenos com cristais), Códice (+5%/nível descoberto), troféu e título de status, painel de próxima descoberta, Meteor Storm global | smoke test PASS (inclui build de 35 troféus) |
| ~19:05 | Organizador sugeriu usar modelos 3D da internet e enviou um vídeo de gameplay | `HUMAN_INTERVENTIONS.md` |
| 19:09 | **v0.4.1**: desempenho (o vídeo mostrou FPS 7–12: luzes reduzidas, menos partículas, animação limitada a 120 studs), meteoros maiores, selo de nível limpo, texto de requisito corrigido | versão 10 |
| 19:10–19:13 | 13 modelos CC0 do Kenney Space Kit enviados via Open Cloud Assets API (todos aprovados pela moderação) | `tools/model_assets.json` |
| 19:14 | **v0.5**: níveis 1–10 com malhas Kenney (rochas, cristais, meteoros), cristais, antena, rover e astronauta nos terrenos; scripts de assets carregados são removidos por segurança | smoke test PASS |
| 21:30 | Ciclo autônomo 2. Telemetria: 2 entradas, 0 jogadores novos, pico de 2 simultâneos (19:22Z), sem compras. Atividade só do organizador; **nenhum jogador orgânico ainda**. Analytics oficial ainda vazio | `metrics/game_stats_snapshot.json` |
| 21:31 | Listagem otimizada para busca: título "Meteor Merge 🪐 Space Idle Simulator", descrição com palavras-chave do gênero e frases em PT/ES | PATCH place HTTP 200 |
| 21:32 | **v0.6**: missões rotativas (3 ativas: fundir, comprar, criar nível, melhorar, jogar X min) com recompensa; 4 meteoros iniciais para jogadores novos (primeira fusão em segundos) | smoke test PASS |
| 01:33 (11/12) | Ciclo autônomo 3: universe PUBLIC; telemetria sem alteração (0 jogadores orgânicos, 0 compras); analytics oficial vazio. Corrigido o bug de paginação (`pageToken` sem codificação) em `tools/game_stats.py` | `metrics/` |
| 01:36 | Textos de divulgação orgânica prontos (`marketing/POSTS.md`) e roteiro da intervenção 2 revisado com foco em descoberta | `HUMAN_INTERVENTIONS.md` |

**Problemas:** o proxy bloqueia a alteração de visibilidade do repositório (HTTP 403), e por isso essa tarefa foi para a intervenção humana. O Selene não baixa o padrão "roblox" (host bloqueado), então uso o padrão `luau`.
**Status de publicação:** **PÚBLICO desde 17:24:49Z** (16+).
**Jogadores / receita:** null / 0 (jogo não publicado).
