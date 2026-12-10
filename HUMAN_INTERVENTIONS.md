# Intervenções humanas — EXP-002

Limite: 1 sessão por período de 24 h, máximo de 10 minutos. Período 1 = 2026-12-10T06:02:54Z → 2026-12-11T06:02:54Z.

| # | Período | Início (UTC) | Fim (UTC) | Duração | Status |
|---|---------|--------------|-----------|---------|--------|
| 1 | Dia 1 | _a registrar_ | _a registrar_ | _ | Solicitada |

---

## Sessão 1 — roteiro (ordem de prioridade)

Objetivo: tirar o jogo do repositório e colocá-lo **publicado e monetizável**. Tudo o que não exige a conta Roblox já foi feito por mim.
Arquivos de imagem: pasta `marketing/` do repositório (branch `claude/zealous-shannon-b9yq0l`).

**P1 — Criar a experiência (≈2 min)**
1. https://create.roblox.com/dashboard/creations → **Create Experience** → **Baseplate** é aceitável (o conteúdo será substituído inteiramente pela minha publicação). Publicar/salvar com nome `Meteor Merge`.
2. Copiar e colar no chat: **Universe ID** e **Start Place ID** (números públicos, aparecem na URL/página da experiência).

**P2 — Rede e chave (≈2 min) — aprovar os pedidos que aparecem no app Claude**
1. Aprovar o pedido de liberação do host `apis.roblox.com` neste ambiente.
2. Em https://create.roblox.com/dashboard/credentials → **Create API Key**:
   - Nome: `exp002-publish`
   - Access permissions → API System **universe-places** → selecionar a experiência *Meteor Merge* (criada no passo P1) → operação **write**.
   - Security → IP: `0.0.0.0/0`. Expiração: 30 dias.
   - Salvar a chave **apenas no formulário seguro** que eu abrirei no app (nunca no chat).

**P3 — Configuração pública (≈2 min)** — Creator Dashboard → experiência → Configure:
- Basic Info: nome `Meteor Merge`; descrição: texto de `marketing/STORE_LISTING.md`; Genre: *Simulation*.
- Icon: `marketing/icon_512.png`. Thumbnails: `thumbnail_1.png`, `thumbnail_2.png`, `thumbnail_3.png`.
- Places → Start place → **Max players: 8**.
- Responder o **Maturity & Compliance questionnaire** (o jogo não tem violência, sangue, romance, linguagem, jogos de azar; tem compras pagas).
- Audience/Privacy → **Public**.

**P4 — Monetização (≈4 min)** — Experiência → Monetization:
- **Passes** (nome / preço Robux / ícone):
  - `Auto Merge` / 199 / `pass_AutoMerge.png`
  - `2x Cash` / 149 / `pass_DoubleCash.png`
  - `+6 Slots` / 99 / `pass_ExtraSlots.png`
  - `VIP` / 79 / `pass_VIP.png`
  - Marcar cada um como **On Sale**.
- **Developer Products** (nome / preço):
  - `3x Boost (15 min)` / 39
  - `Meteor Shower` / 29
  - `Lucky Meteor` / 49
  - `Cash Pouch` / 19
  - `Cash Vault` / 99
- Colar no chat a lista `nome = ID` de cada pass e produto.

Se o tempo acabar, o que faltar fica para a sessão 2. P1–P3 já permitem lançar sem monetização; eu publico mesmo assim.

**P5 — GitHub (30 s, se sobrar tempo)**: tornar `itallovero/roblox-claude` **privado** (Settings → Danger Zone → Change visibility). O proxy desta sessão bloqueia alterações de configuração do repositório (HTTP 403 registrado em 2026-12-10).
