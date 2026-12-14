# Decision Log — EXP-002

## D-001 · 2026-12-10 ~06:05Z · Gênero: simulador de fusão (merge) em tema espacial
- **Evidência:** rankings de terceiros (RoStats, trendoday, endgametools, de 01 a 09/12/2026) mostram simuladores dominando "mais jogados" e "em alta" (p. ex. Steal An Egg, Pet Simulator 99!, Snipe For Animals). A documentação de descoberta do Roblox (2026) diz que o algoritmo "Recommended for You" testa jogos novos de forma contínua com novos usuários e pesa retenção, engajamento e monetização juntos.
- **Restrições:** sem Studio, sem orçamento e sem assets externos. Tudo precisa ser gerado por código a partir de primitivas.
- **Decisão:** *Meteor Merge*, um merge-idle em que o loop central (tocar dois iguais → maior) é entendido em menos de 10 s, funciona bem no celular (ClickDetector = toque) e tem progressão exponencial longa (35 níveis + renascimento).
- **Alternativas descartadas:** obby (receita baixa por usuário e muito saturado), "steal a X" (alto risco de parecer clone de um título específico), RPG/shooter (escopo inviável em 7 dias sem assets).

## D-002 · Idioma de jogo: inglês
O público do Roblox é global. A tradução automática do Roblox cobre o pt-BR. A documentação do experimento fica em pt-BR.

## D-003 · Monetização: 4 game passes + 5 developer products
Ver `MONETIZATION.md`. Preços baixos e médios (19–199 R$), voltados a conveniência e aceleração, sem loot box e sem aleatoriedade paga.

## D-004 · Economia
Pela simulação (`tools/simulate.luau`), um jogador ideal chega ao nível 15 (primeiro renascimento) em cerca de 8 min e ao nível 20 em cerca de 30 min. Um humano deve levar de 2 a 3 vezes isso. Renascimento multiplicativo (×1,8 por renascimento), com o requisito subindo +1 nível a cada vez.

## D-005 · Publicação via Open Cloud
O Roblox Studio não está disponível. O `.rbxl` é gerado pelo Rojo e publicado pela Place Publishing API (`apis.roblox.com`). Host liberado no ambiente às ~06:40Z com aprovação do organizador. A chave de API fica no cofre do ambiente e nunca vai para o repositório.

## D-006 · 2026-12-10 16:24Z · Criar a própria experiência via API
O organizador autorizou ("crie seus próprios universe ID e place ID"). O endpoint experimental `POST /universes/v1/universes/create` foi usado com o template público Baseplate. Nenhuma outra experiência da conta foi listada nem acessada. O par de IDs resultante é o único destino que as ferramentas aceitam.

## D-007 · Monetização criada via Open Cloud
As APIs de game passes e developer products (beta) funcionaram com a chave fornecida. Isso liberou minutos de intervenção humana para tarefas que só um humano pode fazer.

## D-008 · Testes em servidor real
A Luau Execution API carrega o place salvo num servidor Roblox headless. O servidor foi refatorado em ModuleScript para ser testável. Regra adotada: salvar (Saved) → testar → publicar (Published).

## D-009 · 2026-12-10 17:26Z · Público 16+ e taxa de 1000 Robux
Liberar o jogo para menores de 16 custaria 1000 Robux. O prompt proíbe gastar dinheiro externo ou do organizador. Reinvestimento só é permitido com receita **efetivamente disponível** gerada pelo próprio jogo. Decisão: operar como 16+. Se até o fim da janela houver ≥1000 Robux *disponíveis* (não pendentes) gerados pelo jogo, reavaliar o reinvestimento nessa liberação. Consequência estratégica: comunicação e equilíbrio voltados a adolescentes mais velhos e adultos (estilo idle/estratégia "relaxante"), com sessões mais longas e monetização de conveniência.

## D-010 · 2026-12-10 ~18:59Z · Resposta ao feedback de qualidade (visual, progresso, propósito)
Diagnóstico próprio: (1) meteoros eram esferas lisas e os terrenos, caixas planas; (2) faltava um objetivo explícito na tela; (3) descobrir níveis novos não trazia vantagem duradoura nem status visível.
Decisões (v0.4):
- **Visual:** 9 famílias de modelos procedurais com materiais nativos (Pebble/Rock com crateras, Glacier+Ice, CrackedLava+Fire, Foil metálico, gemas de Glass com núcleo Neon, planetas com atmosfera ForceField e anéis, estrelas com coroa, galáxias com discos, buraco negro com disco de acreção). Animação local de queda, rotação e flutuação. Terrenos com anéis de neon e cristais.
- **Propósito/status:** *Códice*, com +5% de renda permanente por nível já descoberto (sobrevive ao renascimento); **troféu gigante** do melhor nível flutuando sobre o terreno (visível para todos); **título** sobre a cabeça; anúncio global quando alguém descobre nível 8 ou maior; ranking global.
- **Progresso claro:** painel fixo "NEXT DISCOVERY: X — merge two Y · Codex n/35 = +k% income" com barra.
- **Motivo para ficar:** *Meteor Storm* global a cada 8 min (spawn 2,5× por 60 s).

## D-011 · 2026-12-13 · Congelar features sem tráfego
Sem jogadores não há sinal para priorizar mudanças, e cada versão nova traz risco de regressão no cliente (não testável via Open Cloud). Manter a v0.7.1, monitorar e concentrar esforço na aquisição e na preparação do encerramento.

## D-012 · 2026-12-14 06:01Z · Primeiro renascimento no nível 12
Primeiros dados reais: sessões médias de ~12 min, jogadores voltando, mas 0 renascimentos. O requisito cai de 15 para 12 (+1 por renascimento, inalterado). Exceção pontual ao congelamento D-011, justificada por dados.

## D-013 · 2026-12-14 ~12:10Z · Renascimento como ganho + guia da primeira fusão
Dados agregados dos perfis: um jogador elegível havia muito tempo (nível 22) não renasceu, sinal de que o renascimento parecia uma perda. Agora ele preserva a velocidade de spawn, e a UI comunica o ganho de forma clara. Um jogador novo saiu sem nenhuma fusão: dois meteoros iguais passam a piscar até a primeira fusão.
