# Mistral 5 Nano et Flash — benchmarks, coûts et self-hosting

> Catégorie : Guide

**Date :** 2026-12-28
**Statut :** Brouillon

## Objectif

Comparer Mistral 5 Nano (95B) et Mistral 5 Flash (422B), deux modèles open-weight de cinquième génération chez Mistral AI, par rapport à leur prédécesseur Mistral Large 4 « Le Chonk ». L'article couvre les benchmarks, les coûts API versus self-hosting, et le positionnement face aux concurrents.

## Prérequis

- Notions de base sur les LLM : parameters, mixture-of-experts, tokens
- Intérêt pour le self-hosting ou le choix d'API LLM

## Contexte : Mistral Large 4 « Le Chonk »

Mistral Large 4, surnommé « Le Chonk », est passé en preview publique le 6 octobre 2026 puis en open-weight le 29 octobre 2026 ([annonce Mistral](https://mistral.ai/news/mistral-large-4/), [release open-weight](https://mistral.ai/news/mistral-large-4-oss/)).

| Caractéristique | Mistral Large 4 |
|---|---|
| Paramètres totaux | ~1,05 T |
| Paramètres actifs | ~52 B |
| Contexte | 1M tokens |
| Modalité | Texte + images |
| Licence | Mistral Ecosystem Open-Weight License |
| Prix API | $0.70 / $2.10 par M tokens (input/output) |
| Self-hosting | Serveur 8 GPU, ~525 Go en 4-bit |

Le Chonk était le flagship open-weight de Mistral, reconnu pour le coding agentique et la cybersécurité ([CellCog](https://cellcog.ai/blog/mistral-large-4/), [The GenAI Magazine](https://thegenaimagazine.com/mistral-large-4-le-chonk-review-vs-sonnet-sol-luna-chinese-models)).

Mistral 5 Nano et Flash sont arrivés le 17 décembre 2026, deux mois plus tard. Ils sont plus petits, moins chers et plus rapide à self-hoster que Large 4.

## Présentation des modèles Mistral 5

Nano et Flash, collectivement surnommés « NemoChonks », ont été pré-entraînés avec NVIDIA dans le cadre de la Nemotron Coalition ([annonce officielle](https://mistral.ai/news/mistral-5/)).

| Caractéristique | Mistral 5 Nano | Mistral 5 Flash |
|---|---|---|
| Paramètres totaux | 95,2 B | 422,1 B |
| Paramètres actifs | 6,7 B | 24,1 B |
| Architecture | MoE (512 experts, 10 actifs) | MoE |
| Contexte | 1M tokens | 1M tokens |
| Modalité | Texte + images | Texte + images |
| Raisonnement | Low / High / Max, pas de désactivation | Low / High / Max |
| Prix API (input) | $0.105 / M | $0.21 / M |
| Prix API (cached input) | $0.0125 / M | $0.025 / M |
| Prix API (output) | $0.30 / M | $0.60 / M |
| Hardware self-hosting | 1× H100/H200 ou Mac 64 Go+ | 8× H100, 4× H200 ou 2× B200 |
| Poids | ~63 Go (MXFP4) | ~258 Go |
| Licence | Mistral 5 Ecosystem Open-Weight License | Mistral 5 Ecosystem Open-Weight License |

Sources : [DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash), [Rakibul Linux](https://www.rakibulinux.com/blogs/mistral-5-nano-self-host-hardware-license-api-cost), [Hugging Face Nano](https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview).

## Benchmarks détaillés

### Intelligence générale (Artificial Analysis Intelligence Index v5.0.2)

| Modèle | Score AA Intelligence Index |
|---|---|
| Kimi K3.1 Pro (2.8T) | 46.5 |
| Mistral 5 Flash (422B) | 40.4 |
| DeepSeek V4.1 Flash 1214 | 38.0 |
| Mistral Large 4 | ~38 (preview) |
| Claude Haiku 5.5 | 36.5 |
| Mistral 5 Nano (95B) | 35.7 |
| Inkling 2 Small (594B) | 34.6 |
| Qwen4 35B A3B | 24.7 |

Sources : [annonce Mistral](https://mistral.ai/news/mistral-5/), [DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash), [Indian Express](https://indianexpress.com/article/technology/artificial-intelligence/mistral-unveils-2-new-ai-models-mistral-5-nano-and-flash-developed-with-nvidia-11011463/).

Flash figure parmi les meilleurs modèles open-weight tous confondus. Nano devance Inkling 2 Small (594B), six fois plus gros.

### Coding et agents

Benchmark interne Mistral sur 200 PR fusionnées, tenues hors training :

| Modèle | Résolution de tâches |
|---|---|
| Devstral 2 | 6 % |
| Mistral Large 4 (oct. 2026) | 60 % |
| Mistral 5 Flash | 77 % |
| Mistral 5 Nano | > 60 %, 15× plus rapide que Large 4 |

Source : [annonce Mistral](https://mistral.ai/news/mistral-5/).

Sur Terminal-Bench 4.1 :

| Modèle | Score |
|---|---|
| DeepSeek V4.1 Flash 1214 | 49.0 |
| Mistral 5 Flash | 44.4 % |
| GLM-5.3-Flash (320B) | 36.8 |
| Mistral 5 Nano | 32.8 % (Vibe) / 33.8 % |

Sources : [DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash), [AgentsPulse](https://agentspulse.github.io/tutorials/mistral-5-nano-benchmarks/), [LLM Leaderboard](https://llmleaderboard.com/models/mistral-5-nano).

### Cybersécurité

| Benchmark | Mistral 5 Flash | Mistral 5 Nano | Mistral Large 4 |
|---|---|---|---|
| AA Cyber Index | 65.0 | 64.4 | — |
| CyberSecEval 4 (refusal rate) | 82.3 % | 81.8 % | 71.1 % |
| StrongREJECT (cyber) | 98.4 % | 97.7 % | 96.4 % |
| JailbreakBench (cyber) | ~100 % | ~100 % | — |

Sources : [annonce Mistral](https://mistral.ai/news/mistral-5/), [DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash), [CellCog](https://cellcog.ai/blog/mistral-5-flash-nano/).

Nano égale Kimi K3.1 Pro (28× plus gros) sur le Cyber Index, sur un seul GPU.

### Science et physique

CritPt v2 (hard subset), benchmark de raisonnement physique au niveau recherche :

| Modèle | Score |
|---|---|
| Mistral 5 Flash | 53 |
| Mistral 5 Nano | 42 |
| DeepSeek V4.1 Flash | 40 |
| Kimi K3.1 Pro | 38 |
| Mistral Large 4 | 35 |
| Claude Fable 5.1 | < 53 |

Source : [annonce Mistral](https://mistral.ai/news/mistral-5/).

Flash est le meilleur modèle open sur ce benchmark, au-dessus de Claude Fable 5.1.

### Knowledge work

| Benchmark | Mistral 5 Flash | Mistral 5 Nano | Mistral Large 4 | Meilleur concurrent |
|---|---|---|---|---|
| AutomationBench-AA | 71.4 % | 70.2 % | 57.8 % | DeepSeek V4.1 Flash : 73.4 % |
| GDP.pdf | 22.8 % | 16.2 % | 7.6 % | Claude Fable 5.2 : 28.8 % |
| AA-Briefcase v1.1 | 58.8 % | 54.6 % | 42.3 % | Gemini 4 Neon : 59.6 % |
| Internal Spreadsheet | 69.5 % | 68.5 % | 56.0 % | GPT-6.1 Sol Pro : 70.0 % |

Source : [annonce Mistral](https://mistral.ai/news/mistral-5/).

Flash rivalise avec Claude Fable 5.2 sur GDP.pdf et avec Gemini 4 Neon sur AA-Briefcase.

### Chip design et ingénierie

| Benchmark | Mistral 5 Flash | Mistral 5 Nano | Référence |
|---|---|---|---|
| NVidia CVDP (OSS split) | 73.1 % | 65.7 % | Claude Opus 5.5 : 73.1 % |
| Agentic CAD-QA | 67.9 % | 66.0 % | Gemini 4 Neon : 69.9 % |

Source : [annonce Mistral](https://mistral.ai/news/mistral-5/).

## Comparaison des coûts

Prix API par million de tokens (input / output) :

| Modèle | Input | Output | Ratio vs Flash (output) |
|---|---|---|---|
| Mistral 5 Nano | $0.105 | $0.30 | 0.5× |
| Mistral 5 Flash | $0.21 | $0.60 | 1× |
| DeepSeek V4.1 Flash | $0.14 | $0.28 | 0.47× |
| Claude Haiku 5.5 | $0.10 | $0.50 | 0.83× |
| Mistral Large 4 | $0.70 | $2.10 | 3.5× |
| GPT-5 | $1.25 | $10.00 | 16.7× |
| GPT-6.1 Sol | ~$4.00 | ~$15.00 | 25× |
| Claude Fable 5.2 | $8.00 | $40.00 | 66.7× |

Sources : [annonce Mistral](https://mistral.ai/news/mistral-5/), [The GenAI Magazine](https://thegenaimagazine.com/mistral-large-4-le-chonk-review-vs-sonnet-sol-luna-chinese-models), [AI Pricing Guru](https://www.aipricing.guru/pricing/), [DocsBot](https://docsbot.ai/models/compare/mistral-5-flash/gpt-5), [Magica](https://magica.com/blog/compare/gpt-5-vs-mistral-5-flash), [BenchLM](https://benchlm.ai/llm-pricing).

Flash coûte 16× moins que GPT-5 en output, 66× moins que Claude Fable 5.2. Nano coûte deux fois moins que Flash.

Sur l'index Artificial Analysis, le coût par tâche est de $0.48 pour Nano contre $0.83 pour Flash ([DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash)).

## Self-hosting

### Mistral 5 Nano

Nano est le seul des trois modèles (Large 4, Flash, Nano) accessible en self-hosting sur une machine reasonable.

| Configuration | Faisable ? | Notes |
|---|---|---|
| 1× NVIDIA H100 ou H200 (80 Go) | Oui | Cible officielle Mistral, avec vLLM fork |
| 1× RTX PRO 6000 (96 Go) | Oui | GGUF MXFP4 = 59,9 Go |
| Mac 96 Go+ (unified memory) | Oui | ~25 tok/s avec llama.cpp (Metal) |
| Mac 64 Go / CPU 64 Go RAM | Limité | IQ2_M uniquement (37 Go), qualité réduite |
| GPU 24 Go gaming | Non | Offload CPU massif |

Sources : [Rakibul Linux](https://www.rakibulinux.com/blogs/mistral-5-nano-self-host-hardware-license-api-cost), [Spheron](https://www.spheron.network/blog/deploy-mistral-5-nano-on-gpu-cloud-self-host-the-95b-moe-202/), [Antarstack](https://antarstack.com/blog/mistral-5-nano-flash-self-hosted).

Formats disponibles :

- MXFP4 : 59,9 Go (GGUF ggml-org)
- IQ2_M : 37,0 Go (qualité réduite)
- Vision projector : +3,4 Go

Le cache KV pour 1M tokens pèse ~4,5 GiB en FP8 : seulement 9 des 41 blocs utilisent l'attention pleine avec un seul KV head.

Un H100 loué ~$2,89/h ne devient rentable que au-dessus de ~5 200 tokens/s soutenus 24/7 (13,5 milliards de tokens/mois). En dessous, l'API Mistral est moins chère ([Rakibul Linux](https://www.rakibulinux.com/blogs/mistral-5-nano-self-host-hardware-license-api-cost)).

### Mistral 5 Flash

Flash exige une infrastructure multi-GPU :

- 8× NVIDIA H100, 4× H200 ou 2× B200
- ~258 Go de poids
- Serveur dédié

### Mistral Large 4 (pour référence)

- Serveur 8 GPU
- ~1 050 Go en FP8, ~525 Go en 4-bit (Blackwell)

Source : [The GenAI Magazine](https://thegenaimagazine.com/mistral-large-4-le-chonk-review-vs-sonnet-sol-luna-chinese-models).

### Licence

Les trois modèles utilisent la Mistral Ecosystem Open-Weight License, une licence MIT modifiée. Elle est gratuite pour l'usage commercial dans vos propres produits, la modification, le fine-tuning et le benchmarking.

Elle exige une licence commerciale séparée si :

- Votre entreprise (avec affiliés) fait plus de $1 milliard de revenue sur 12 mois
- Vous faites du Model-as-a-Service (accès au modèle fourni à des tiers)

Sources : [DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash), [Rakibul Linux](https://www.rakibulinux.com/blogs/mistral-5-nano-self-host-hardware-license-api-cost), [Hugging Face](https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview).

## Positionnement face aux concurrents open-weight

| Modèle | Params (total) | AA Intelligence | Prix output/M | Self-hosting |
|---|---|---|---|---|
| Kimi K3.1 Pro | 2.8T | 46.5 | — | Cluster |
| Mistral 5 Flash | 422B | 40.4 | $0.60 | 8× H100 |
| DeepSeek V4.1 Flash | ~1T | 38.0–40.6 | $0.28 | Multi-GPU |
| Mistral 5 Nano | 95B | 35.7 | $0.30 | 1× H100 |
| Claude Haiku 5.5 (closed) | — | 36.5 | $0.50 | — |
| Inkling 2 Small | 594B | 34.6 | — | Multi-GPU |
| Qwen4 35B A3B | 35B | 24.7 | — | 1 GPU |
| Mistral Large 4 | 1.05T | ~38 | $2.10 | 8 GPU |

Sources : [annonce Mistral](https://mistral.ai/news/mistral-5/), [DataCamp](https://www.datacamp.com/blog/mistral-5-nano-and-flash), [VentureBeat](https://venturebeat.com/technology/mistral-5-surprises-with-nano-and-flash-models-that-outperform-its-prior-flagship-at-1-11-to-2-5-the-size-and-nano-runs-on-a-single-gpu).

Nano rivalise avec Claude Haiku 5.5 (fermé) sur l'intelligence générale, en open-weight et sur un seul GPU. Il égale Kimi K3.1 Pro (2,8T) sur le cyber avec 28× moins de paramètres.

Flash est au coude-à-coude avec DeepSeek V4.1 Flash sur l'indice global (40.4 vs 40.6), avec une meilleure cybersécurité, moins d'hallucinations et de meilleurs scores science.

## Évolutions entre Large 4 et Mistral 5

| Axe | Large 4 → Mistral 5 |
|---|---|
| Taille | 1,05T → 422B (Flash) / 95B (Nano) |
| Coût output | $2.10 → $0.60 (Flash) / $0.30 (Nano) |
| Coding (monorepo Mistral) | 60 % → 77 % (Flash) |
| Vitesse | Nano 15× plus rapide que Large 4 |
| Self-hosting | 8 GPU → 1 GPU (Nano) |
| Intelligence (AA Index) | ~38 → 40.4 (Flash) / 35.7 (Nano) |

Mistral a livré Mistral 5 dix semaines après Large 4 ([annonce Mistral](https://mistral.ai/news/mistral-5/)).

## Pièges connus

- Licence restrictive au-delà de $1B de revenue ou en Model-as-a-Service. Ce n'est pas de l'open-source au sens strict.
- Les deux modèles Mistral 5 sont des previews. Pas de date annoncée pour la version finale.
- Mistral n'a pas publié de scores GPQA, MMLU-Pro ou SWE-bench pour ces modèles. Les benchmarks disponibles sont ceux de l'annonce et d'Artificial Analysis.
- Nano surperforme Flash sur la non-hallucination (82.4 vs 54.9 sur la mesure Artificial Analysis), contre-intuitif vu la différence de taille.
- Le support du contexte 1M sur llama.cpp est encore en vérification (128K retrieval validé). Privilégier le vLLM fork de Mistral pour la pleine longueur.
- En dessous de ~5 200 tok/s soutenus, l'API Mistral est moins chère qu'un H100 loué pour Nano.

## Références

- [Annonce officielle Mistral 5 (Nano et Flash)](https://mistral.ai/news/mistral-5/) — 17 décembre 2026
- [Annonce Mistral Large 4](https://mistral.ai/news/mistral-large-4/) — 6 octobre 2026
- [Mistral Large 4 open-weight](https://mistral.ai/news/mistral-large-4-oss/) — 29 octobre 2026
- [DataCamp — Mistral 5 Nano and Flash: Features and Benchmarks](https://www.datacamp.com/blog/mistral-5-nano-and-flash)
- [VentureBeat — Mistral 5 surprises with Nano and Flash](https://venturebeat.com/technology/mistral-5-surprises-with-nano-and-flash-models-that-outperform-its-prior-flagship-at-1-11-to-2-5-the-size-and-nano-runs-on-a-single-gpu)
- [TechCrunch — Mistral takes aim at China's open AI dominance](https://techcrunch.com/2026/12/17/mistral-takes-aim-at-chinas-open-ai-dominance-with-two-new-models/)
- [Indian Express — Mistral unveils 2 new AI models](https://indianexpress.com/article/technology/artificial-intelligence/mistral-unveils-2-new-ai-models-mistral-5-nano-and-flash-developed-with-nvidia-11011463/)
- [Rakibul Linux — Run Mistral 5 Nano Locally](https://www.rakibulinux.com/blogs/mistral-5-nano-self-host-hardware-license-api-cost)
- [CellCog — Mistral 5 Flash and Nano: Specs, Benchmarks, License](https://cellcog.ai/blog/mistral-5-flash-nano/)
- [CellCog — Mistral Large 4 (Le Chonk)](https://cellcog.ai/blog/mistral-large-4/)
- [The GenAI Magazine — Mistral Large 4 Review](https://thegenaimagazine.com/mistral-large-4-le-chonk-review-vs-sonnet-sol-luna-chinese-models)
- [Hugging Face — NemoChonk Nano](https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview)
- [AgentsPulse — Mistral 5 Nano Benchmarks](https://agentspulse.github.io/tutorials/mistral-5-nano-benchmarks/)
- [LLM Leaderboard — Mistral 5 Nano](https://llmleaderboard.com/models/mistral-5-nano)
- [Spheron — Mistral 5 Nano GPU Requirements](https://www.spheron.network/blog/deploy-mistral-5-nano-on-gpu-cloud-self-host-the-95b-moe-202/)
- [Antarstack — Mistral 5 VRAM](https://antarstack.com/blog/mistral-5-nano-flash-self-hosted)
- [AI Pricing Guru](https://www.aipricing.guru/pricing/)
- [BenchLM — LLM API Pricing](https://benchlm.ai/llm-pricing)
- [DocsBot — Mistral 5 Flash vs GPT-5](https://docsbot.ai/models/compare/mistral-5-flash/gpt-5)
- [Magica — GPT-5 vs Mistral 5 Flash](https://magica.com/blog/compare/gpt-5-vs-mistral-5-flash)
- [OpenRouter — Mistral 5 Flash](https://openrouter.ai/mistralai/mistral-5-flash)
