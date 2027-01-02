# Docs Tech

Documentation centralisée de sujets techniques divers : guides d'installation, cheat sheets, notes de configuration et de dépannage.

## Sommaire

| Article | Catégorie | Description |
|---------|-----------|-------------|
| [LM Studio — héberger des LLM en local sur Ubuntu (ThinkPad T14, 32 Go en CPU)](articles/lm-studio/README.md) | Guide d'installation | Installation de LM Studio sur Ubuntu, choix de modèles pour 32 Go en CPU (Qwen3 8B, Gemma 4 12B, Gemma 2 9B abliterated), catalogue des modèles abliterated, téléchargement sans Hugging Face (miroirs, transit par drive), serveur API local, usage agentique avec OpenCode et déploiement Docker |
| [Shell Linux — cheat sheet développeur](articles/linux/README.md) | Cheat sheet | Commandes shell du quotidien : permissions, grep dans les logs, redirections, processus |
| [Vim — cheat sheet développeur](articles/vim/README.md) | Cheat sheet | Consulter et éditer fichiers et code : modes, navigation, édition, recherche, config minimale |
| [llm-cli — skills, agents et commandes pour Gemini CLI et Vibe](llm-cli/README.md) | Cheat sheet | Boîte à outils personnelle : 20 skills portables, 7 personas Vibe, 8 commandes slash Gemini, synthèse de 6 dépôts sources |
| [colibri — synthèse et mise en place d'un modèle de développement (Qwen3-Coder-30B-A3B)](articles/colibri/README.md) | Guide d'installation | Moteur d'inférence C pur pour modèles MoE sur matériel ordinaire : choix du modèle, installation sur Linux/WSL, connexion d'opencode, annexe GLM-5.3-Flash, analyse d'un fork Rust |
| [ollama — modèle de codage local sur CPU (32 Go) avec OpenCode](articles/ollama/README.md) | Guide d'installation | Installation d'Ollama sur Ubuntu (Ryzen 4750U Pro, inférence CPU/RAM), choix du modèle (qwen3-coder:30b), réglage du contexte num_ctx, connexion d'OpenCode via `ollama launch opencode` |
| [FreeLLMAPI — agréger les free tiers LLM et connecter OpenCode](articles/freellmapi/README.md) | Guide d'installation | Routeur local OpenAI-compatible agrégeant 34 free tiers de fournisseurs LLM : installation Docker, clé API unifiée et connexion d'OpenCode via un provider custom dans `opencode.json` |
| [LLM — fondamentaux et panorama](articles/llm-fondamentaux/README.md) | Guide | Série de 10 chapitres sur les LLM en français : fonctionnement, entraînement, hallucinations, température, prompt engineering, fine-tuning/RAG, création d'un agent IA, bilan des modèles, réseaux de neurones et inférence (décembre 2026) |
| [Harness engineering — concevoir l'environnement d'un agent IA](articles/harness-engineering/README.md) | Guide | Agent = modèle + harnais : boucle, outils, mémoire, vérifications, garde-fous et principes pratiques pour fiabiliser un agent LLM |
| [MCP — protocole et clients CLI/TUI (Inspector, mcp-tui)](articles/mcp/README.md) | Guide | Fonctionnement du Model Context Protocol (JSON-RPC 2.0, transports stdio/HTTP, primitives) et test de serveurs MCP en CLI/TUI avec MCP Inspector et mcp-tui |
| [NGINX — guide d'installation et configuration](articles/nginx/README.md) | Guide d'installation | Installation sur Debian/Ubuntu et Red Hat, reverse proxy, TLS/SSL (Let's Encrypt), load balancing, Docker et Kubernetes |
| [NGINX — cheat sheet](articles/nginx-cheat-sheet/README.md) | Cheat sheet | Directives, blocs de configuration, reverse proxy, TLS, load balancing, snippets copiables et commandes utiles |
| [Mistral 5 Nano et Flash — benchmarks, coûts et self-hosting](articles/mistral/README.md) | Guide | Comparaison des modèles open-weight Mistral 5 (Nano 95B, Flash 422B) vs Mistral Large 4 : benchmarks, coûts API, self-hosting, licence |

## Structure du dépôt

```
docs-tech/
├── README.md            # Ce fichier : accueil et sommaire (aussi page d'accueil du site)
├── AGENTS.md            # Contexte projet
├── articles.md          # Généré par scripts/build-site.sh (non versionné)
├── _templates/          # Templates à copier pour un nouvel article
├── articles/            # Un dossier par sujet
│   └── <sujet>/README.md
├── scripts/
│   └── build-site.sh    # Génère site/ (pages HTML + EPUB + articles.md) avec pandoc
├── site/                # Généré par scripts/build-site.sh (non versionné, publié sur GitHub Pages)
├── .github/workflows/
│   ├── pages.yml        # Génère et déploie le site sur GitHub Pages à chaque push sur main
│   └── epub-articles.yml # Régénère l'EPUB en artefact de workflow
├── skills/              # Skills du projet (planifier-doc, rediger-doc)
└── llm-cli/             # Skills, agents et commandes pour Gemini CLI et Vibe
    ├── 01-synthese-sources.md
    ├── 02-formats-cibles.md
    ├── 03-plan-preparation.md
    ├── skills/          # 20 skills au standard Agent Skills (SKILL.md)
    ├── agents/          # 7 personas Vibe (TOML)
    ├── prompts/         # Prompts système des personas (Markdown)
    └── gemini/commands/ # 8 commandes slash Gemini CLI (TOML)
```

## Publication (GitHub Pages)

Le site est publié sur **https://TataneCode.github.io/docs-tech/** à chaque push sur `main` :

- `.github/workflows/pages.yml` exécute `scripts/build-site.sh` (pandoc) puis déploie `site/` via GitHub Pages (source : GitHub Actions).
- Le site contient une page HTML par fichier Markdown de `articles/`, cet index, l'EPUB et `articles.md` en téléchargement.
- Les liens relatifs entre articles sont réécrits en `.html` au build ; les URL externes sont inchangées.
- Seuls `articles/` sont publiés : `llm-cli/` et `skills/` restent sur le dépôt (le lien du sommaire vers `llm-cli/` pointe vers GitHub).
- `.github/workflows/epub-articles.yml` régénère aussi l'EPUB en artefact de workflow (rétention 90 jours).
- En local : `bash scripts/build-site.sh` régénère `site/` et `articles.md` (tous deux non versionnés).

## Catégories

- **Guides d'installation** : procédures pas à pas (ex. GLM Studio)
- **Cheat sheets** : aide-mémoire condensé (ex. DIMM, Linux)
- **Notes & dépannage** : problèmes rencontrés et leurs solutions

## Comment ajouter un article

1. Créer un dossier `articles/<nom-du-sujet>/`
2. Copier `_templates/article-template.md` vers `articles/<nom-du-sujet>/README.md`
3. Rédiger l'article en suivant le template
4. Ajouter une ligne dans le sommaire ci-dessus
