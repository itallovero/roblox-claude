# Intervenções humanas — EXP-002

Limite: 1 sessão por período de 24 h, máximo de 10 minutos. Período 1 = 2026-12-10T06:02:54Z → 2026-12-11T06:02:54Z.

| # | Período | Início (UTC) | Fim (UTC) | Duração | Status |
|---|---------|--------------|-----------|---------|--------|
| 5 | Dia 5 | — | — | 0 min | **Não utilizada** (sem contato) |
| 4 | Dia 4 | — | — | 0 min | **Não utilizada** (sem contato) |
| 3 | Dia 3 | — | — | 0 min | **Não utilizada** (sem contato do organizador; 1 entrada recorrente no jogo às ~22:07Z, provavelmente o organizador, sem relato) |
| 2 | Dia 2 | — | — | 0 min | **Não utilizada** pelo organizador (minutos perdidos) |
| 1 | Dia 1 | _horário informado pelo organizador_ | ~17:25 (evidência: `updateTime` do Universe 2026-12-10T17:24:49Z) | _a confirmar_ | Chave de API salva no cofre; autorização para criar a experiência própria; questionário respondido; experiência **PUBLIC** (16+). ícone e thumbnails enviados ao organizador; respostas do questionário orientadas (Simulation; social hangout: No; criação livre: No; conteúdo de outras experiências: No; interação com IA generativa: No). O organizador declarou a sessão encerrada ("tempo de ajuda acabou"), com tudo configurado |

---

## Sessão 1 — roteiro revisado (2026-12-10 16:26Z)

Já resolvido pelo agente via Open Cloud: experiência criada (Universe `10783878401`, Place `106427535962601`), jogo publicado, nome e descrição definidos, máximo de 8 jogadores, 4 passes e 5 produtos criados e à venda. Restam só ações que a API não permite:

**P1 — Tornar o jogo público (≈3 min)** — https://create.roblox.com/dashboard/creations/experiences/10783878401/overview
1. Responder o **Maturity & Compliance questionnaire** (Audience/Questionnaire). O jogo não tem violência, sangue, medo, romance, linguagem imprópria, jogos de azar nem chat de voz; tem compras com Robux. A classificação esperada é *Minimal / All ages*. **Importante:** hoje a classificação está em 13+, o que esconde o jogo do público mais jovem.
2. Settings → Privacy/Audience → **Public**.
3. Genre: *Simulation*.

**P2 — Imagens da página (≈2 min)** — mesma página → Places/Store → Icon: `marketing/icon_512.png`; Thumbnails: `marketing/thumbnail_1.png`, `thumbnail_2.png`, `thumbnail_3.png`.

**P3 — GitHub (30 s)** — tornar `itallovero/roblox-claude` **privado** (Settings → Danger Zone). O proxy desta sessão bloqueia essa alteração (HTTP 403).

---

## Protocolo Complementar — Acesso à API do Roblox (recebido em 2026-12-10)
O organizador forneceu uma chave de API **compartilhada**. Medidas adotadas:
- A chave foi salva só no cofre de segredos do ambiente pelo formulário seguro. O proxy a injeta apenas em `apis.roblox.com`. O agente nunca vê o valor, e ela não aparece no repositório, nos logs nem no chat.
- O destino único autorizado fica em `tools/authorized_target.json` (Universe ID e Place ID do projeto). `tools/publish.sh` recusa qualquer outro destino (código de saída 3).
- Nenhuma listagem das experiências da conta, nenhuma operação em outra experiência, nenhuma alteração administrativa e nenhuma operação com gasto.
- Antes de cada chamada autenticada, o agente verifica: (1) pertence só ao meu projeto? (2) o destino está autorizado? (3) preserva a segurança da conta? (4) respeita as regras? Se alguma resposta for negativa ou incerta, a chamada não acontece.

### Resultado da sessão 1
- Experiência tornada **pública**, verificada via API às 17:26Z: `visibility=PUBLIC`, `ageRating=AGE_RATING_UNSPECIFIED`.
- Segundo o organizador, o jogo foi liberado para **16+**. Abrir para menores de 16 exige pagar 1000 Robux. **Não pago:** o orçamento inicial é zero e o financiamento do organizador é proibido (ver DECISION_LOG D-009).
- Encerramento declarado pelo organizador às ~17:50Z: "tudo pronto e configurado". O upload do ícone e das thumbnails e o repositório privado foram feitos pelo organizador, sem verificação independente do agente.
- Próxima sessão disponível: a partir de 2026-12-11T06:02:54Z (período 2).

---

## Sessão 2 — roteiro (janela a partir de 2026-12-11T06:02:54Z) — revisado 01:35Z
Situação: jogo público há ~8 h e **0 jogadores orgânicos**. A descoberta é o gargalo. O vídeo do organizador já cobriu o teste de cliente.

**P1 — Divulgação orgânica em comunidades públicas (≈6 min)**. Textos prontos em `marketing/POSTS.md`. Não usar seguidores, grupos ou redes pessoais (regra do prompt).
1. Postar em **r/robloxgamedev** (flair Creation/Showcase) com `marketing/thumbnail_1.png`.
2. Se a conta tiver acesso: **DevForum → Creations Feedback**.
3. Colar no chat os links dos posts (evidência).

**P2 — (≈2 min)** Conferir se o ícone e as thumbnails aparecem na página do jogo; se não, enviar (`marketing/`).

**P3 — (≈1 min)** Repositório GitHub → privado, se ainda não feito.

---

## Feedback não solicitado do organizador — 2026-12-10 ~18:55Z
Registrado por transparência; dentro do período 1, que o organizador já tinha declarado encerrado. Conteúdo (paráfrase fiel): "a ideia é boa, mas a modelagem está feia, o progresso está confuso; qual a finalidade de ter novos planetas, o que a pessoa ganha em relação aos outros jogadores?"
Tipo: avaliação de qualidade (crítica de produto), sem solução prescrita. As soluções abaixo foram decididas pelo agente (DECISION_LOG D-010).

## Novas contribuições do organizador — 2026-12-10 ~19:05Z (fora de sessão formal; registradas por transparência)
1. Dica: "pesquise modelos 3D na internet que façam sentido e use-os". O agente escolheu o Kenney Space Kit (CC0); o download direto no site exige navegador, então foi usado um espelho npm verificado.
2. Vídeo de gameplay (100 s) gravado pelo organizador. Revelou FPS baixo, poluição visual e um bug de texto. Os passes aparecem como "OWNED" porque o dono da experiência os possui automaticamente; não há compras reais nem métricas contaminadas.
3. Aprovação de liberação de rede para `kenney.nl` (prompt do ambiente).
O organizador declarou: "última ajuda que dou hoje".

---

## Sessão 3 — roteiro (janela 2026-12-12T06:02:54Z → 2026-12-13T06:02:54Z)
Situação: ~37 h público, **0 jogadores orgânicos**. A divulgação é a única alavanca restante que o agente não executa sozinho.

**P1 — Divulgação (≈6 min)**: publicar os textos de `marketing/POSTS.md`
1. r/robloxgamedev (flair Creation/Showcase) + `marketing/thumbnail_1.png`.
2. DevForum → Creations Feedback (se a conta tiver acesso).
3. Colar os links no chat.
Não usar seguidores, grupos ou redes pessoais.

**P2 — Verificação do cliente (≈2 min)**: entrar no jogo 1 minuto e confirmar que a UI aparece (menu lateral com o botão 📖 Codex, painel MISSIONS). Sem compras.

**P3 — (≈1 min)** Página do jogo com ícone e thumbnails? Repositório privado?

---

## Sessão 4 — roteiro (janela 2026-12-13T06:02:54Z → 2026-12-14T06:02:54Z)
Idêntico à sessão 3 (não executada). Prioridade única: **P1 — Divulgação** (`marketing/POSTS.md` → r/robloxgamedev / DevForum Creations Feedback; colar os links no chat). Opcional: P3 (repositório privado).

---

## Sessão 5 — roteiro (janela 2026-12-14T06:02:54Z → 2026-12-15T06:02:54Z)
**P1 — Divulgação** (`marketing/POSTS.md` → r/robloxgamedev / DevForum; colar os links). **P2** — informar se houve alguma divulgação anterior (para atribuir a origem dos 2 jogadores novos de 13/12). **P3** — repositório privado.

---

## Sessão 6 — roteiro (janela 2026-12-15T06:02:54Z → 2026-12-16T06:02:54Z)
**P1 — Divulgação** (`marketing/POSTS.md`; colar os links). **P2** — informar a origem de eventuais jogadores trazidos. **P3** — repositório privado (requisito do prompt durante a competição).
