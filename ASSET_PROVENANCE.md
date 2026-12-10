# Asset Provenance — EXP-002

| Componente | Origem | Licença |
|---|---|---|
| Todo o código Luau em `src/` | Escrito durante a competição pelo agente (Claude Code) | Propriedade do organizador do experimento |
| Mapa, meteoros, efeitos | Gerados em tempo de execução a partir de primitivas do Roblox (Part, ParticleEmitter, Fire, Sparkles, Explosion, Highlight, Sky com estrelas procedurais). Nenhum mesh, textura, som ou modelo externo | Primitivas nativas do motor |
| Malhas 3D de meteoros/rochas/cristais (níveis 1–10) e decoração dos terrenos (antena, rover, astronauta) | **Kenney — Space Kit 2.0** (https://kenney.nl/assets/space-kit), obtido do espelho npm `@anabis/kenney-space-kit-mirror@2.0.0` (sha512 verificado; arquivo `License.txt` do pacote original incluso). Convertidos pelo importador do Roblox (FBX) e enviados ao inventário do dono da experiência via Open Cloud. Cores e materiais são aplicados pelo código do jogo | **CC0 1.0** (domínio público; crédito opcional: "Kenney.nl") |
| Fonte da UI | `Enum.Font.FredokaOne` (fonte embutida no Roblox) | Fornecida pela plataforma |
| `marketing/*.png` | Gerados por `tools/make_art.py` (Pillow) | Original |
| Fonte das imagens de marketing | Inter Black (instalada no sistema) | SIL Open Font License 1.1 |
| Nomes dos níveis e textos | Originais | Original |

## Ferramentas (não distribuídas no jogo)
Rojo (MPL-2.0), Lune (MPL-2.0), Selene (MPL-2.0), StyLua (MPL-2.0), Pillow (HPND), todas instaladas de crates.io e PyPI.

## Asset IDs dos modelos Kenney (CC0)
| Modelo | Asset ID | Moderação |
|---|---|---|
| meteor_detailed | 79569957861376 | Approved |
| meteor | 112371367073529 | Approved |
| meteor_half | 118356575771351 | Approved |
| rock | 96792344092496 | Approved |
| rock_largeA | 71038222867140 | Approved |
| rock_largeB | 138892703407425 | Approved |
| rocks_smallA | 81239476156227 | Approved |
| rock_crystals | 107557831457290 | Approved |
| rock_crystalsLargeA | 112063836730569 | Approved |
| rock_crystalsLargeB | 82425931214181 | Approved |
| satelliteDish_large | 113799902184178 | Approved |
| rover | 97680178205078 | Approved |
| astronautA | 109845477919455 | Approved |

Crédito: "3D models: Kenney (www.kenney.nl), CC0". A atribuição não é obrigatória, mas é registrada aqui e na descrição técnica.
