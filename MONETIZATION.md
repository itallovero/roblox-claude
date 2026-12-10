# Monetization — EXP-002

## Mecanismos considerados
| Mecanismo | Status | Motivo |
|---|---|---|
| Game Passes | **Usado** | Compra única e permanente. Criação manual no Creator Dashboard (a Open Cloud não cria passes, segundo a documentação oficial) |
| Developer Products | **Usado** | Consumíveis recorrentes. Criação manual |
| Premium Payouts | Automático | O Roblox paga conforme o tempo de jogo de assinantes Premium. Exige que a experiência seja pública |
| Anúncios com recompensa / Immersive Ads | Não usado por enquanto | Elegibilidade incerta para uma conta e experiência novas. Reavaliar |
| Assinaturas | Não usado | Requisitos de elegibilidade e prazo curto |

## Catálogo
| Tipo | Item | Preço (R$) | Efeito |
|---|---|---|---|
| Pass | Auto Merge | 199 | Funde automaticamente a cada 1,5 s |
| Pass | 2x Cash | 149 | Renda ×2 permanente |
| Pass | +6 Slots | 99 | 6 espaços extras no tabuleiro |
| Pass | VIP | 79 | Renda ×1,25, spawn 20% mais rápido e etiqueta VIP |
| Produto | 3x Boost (15 min) | 39 | Renda ×3 por 15 min (acumula) |
| Produto | Meteor Shower | 29 | 6 meteoros de nível (qualidade+3) |
| Produto | Lucky Meteor | 49 | 1 meteoro do seu melhor nível |
| Produto | Cash Pouch | 19 | 10 min de renda |
| Produto | Cash Vault | 99 | 90 min de renda |

## Regras éticas aplicadas
- Sem itens aleatórios pagos, sem cronômetros de pressão falsos e sem preços enganosos.
- Tudo pode ser obtido jogando. As compras só aceleram.
- Os recibos são idempotentes (`receipts` no perfil), o que evita cobrança sem entrega e entrega duplicada.

## Contabilidade
O Roblox repassa cerca de 70% das vendas de passes e produtos ao criador. Os valores entram como **pendentes** e só depois ficam disponíveis. Veja `FINANCIAL_REPORT.md`.
