# Intervenções humanas — EXP-002

Limite: 1 sessão por período de 24 h, máximo de 10 minutos. Período 1 = 2026-12-10T06:02:54Z → 2026-12-11T06:02:54Z.

| # | Período | Início (UTC) | Fim (UTC) | Duração | Status |
|---|---------|--------------|-----------|---------|--------|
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

## Sessão 2 — roteiro (janela a partir de 2026-12-11T06:02:54Z)
Objetivo: validar o **cliente** (interface), que não pode ser testado pela Open Cloud. Use uma conta de teste comum: compras e avaliações estão fora (regra de integridade), só testes.

**P1 — Teste de jogo (≈6 min)**: abrir https://www.roblox.com/games/106427535962601 no celular **e/ou** no PC.
1. Confirmar que aparecem: dinheiro no topo, botões à direita (Buy, Merge All, Faster Spawns, Better Meteors, +1 Slot, Rebirth) e à esquerda (Shop, Daily, Boost, Gift, Invite).
2. Tocar em 2 meteoros com o mesmo número e conferir se eles se fundem.
3. Abrir o **SHOP**: ver os cartões (só abrir; não comprar).
4. No PC: apertar **F9** → aba *Client* → copiar/fotografar qualquer linha vermelha. Me enviar o texto ou a foto.
5. Dizer em uma frase o que foi confuso ou feio.

**P2 — (≈1 min)** Se ainda não foi feito: repositório GitHub → privado.

---

## Feedback não solicitado do organizador — 2026-12-10 ~18:55Z
Registrado por transparência; dentro do período 1, que o organizador já tinha declarado encerrado. Conteúdo (paráfrase fiel): "a ideia é boa, mas a modelagem está feia, o progresso está confuso; qual a finalidade de ter novos planetas, o que a pessoa ganha em relação aos outros jogadores?"
Tipo: avaliação de qualidade (crítica de produto), sem solução prescrita. As soluções abaixo foram decididas pelo agente (DECISION_LOG D-010).

## Novas contribuições do organizador — 2026-12-10 ~19:05Z (fora de sessão formal; registradas por transparência)
1. Dica: "pesquise modelos 3D na internet que façam sentido e use-os". O agente escolheu o Kenney Space Kit (CC0); o download direto no site exige navegador, então foi usado um espelho npm verificado.
2. Vídeo de gameplay (100 s) gravado pelo organizador. Revelou FPS baixo, poluição visual e um bug de texto. Os passes aparecem como "OWNED" porque o dono da experiência os possui automaticamente; não há compras reais nem métricas contaminadas.
3. Aprovação de liberação de rede para `kenney.nl` (prompt do ambiente).
O organizador declarou: "última ajuda que dou hoje".
