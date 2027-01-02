#!/usr/bin/env bash
# Génère le site GitHub Pages dans site/ : pages HTML par article, index,
# EPUB téléchargeable et articles.md concaténé. Sources : Markdown dans articles/.
# Usage : bash scripts/build-site.sh
set -euo pipefail
shopt -s nullglob

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SITE_DIR="site"
rm -rf "$SITE_DIR"
mkdir -p "$SITE_DIR/articles"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Réécrit les liens relatifs vers des .md en .html (miroir de l'arborescence).
# Les URL externes contenant un schéma (https://...) ne sont pas modifiées.
rewrite_links() {
  sed -E 's/\]\(([A-Za-z0-9_.\/-]+)\.md\)/](\1.html)/g'
}

title_of() {
  local t
  t="$(grep -m1 -E '^# ' "$1" || true)"
  t="${t#\# }"
  if [ -z "$t" ]; then
    t="$(basename "$1" .md)"
  fi
  printf '%s' "$t"
}

cat > "$SITE_DIR/style.css" <<'EOF'
body { max-width: 52rem; margin: 0 auto; padding: 2rem 1rem; font-family: "DejaVu Serif", Georgia, serif; font-size: 11pt; line-height: 1.6; color: #1a1a1a; }
h1, h2, h3, h4 { font-family: "DejaVu Sans", sans-serif; line-height: 1.25; }
h1 { font-size: 1.6rem; }
code { font-family: "DejaVu Sans Mono", monospace; font-size: 0.9em; background: #f4f4f4; padding: 1px 4px; }
pre { background: #f4f4f4; padding: 10px; border-radius: 4px; overflow-x: auto; }
pre code { background: none; padding: 0; }
table { border-collapse: collapse; margin: 1em 0; }
th, td { border: 1px solid #ccc; padding: 4px 10px; text-align: left; }
th { background: #f0f0f0; }
blockquote { border-left: 3px solid #bbb; margin-left: 0; padding-left: 14px; color: #555; }
a { color: #1a5fb4; text-decoration: none; }
a:hover { text-decoration: underline; }
nav.nav { margin-bottom: 1.5rem; font-family: "DejaVu Sans", sans-serif; font-size: 0.9rem; }
EOF

cat > "$TMP/nav-articles.html" <<'EOF'
<nav class="nav"><a href="../../index.html">← Sommaire</a></nav>
EOF

# Page d'accueil : README.md racine, avec le lien llm-cli redirigé vers le dépôt
# (llm-cli/ n'est pas publié) et un bloc de téléchargements en fin de page.
{
  sed -E 's/\]\(llm-cli\/README\.md\)/](https:\/\/github.com\/TataneCode\/docs-tech\/tree\/main\/llm-cli)/g' README.md \
    | rewrite_links
  printf '\n\n## Téléchargements\n\n- [EPUB — tous les articles](articles.epub)\n- [articles.md — tous les articles concaténés](articles.md)\n'
} > "$TMP/index.md"
pandoc "$TMP/index.md" \
  --from markdown --to html5 --standalone \
  --metadata lang=fr \
  --metadata title="Docs tech" \
  --css=style.css \
  -o "$SITE_DIR/index.html"

# Une page HTML par fichier Markdown, en miroir de articles/<sujet>/.
for dir in articles/*/; do
  sujet="$(basename "$dir")"
  mkdir -p "$SITE_DIR/articles/$sujet"
  for f in "$dir"*.md; do
    base="$(basename "$f" .md)"
    title="$(title_of "$f")"
    rewrite_links < "$f" > "$TMP/page.md"
    pandoc "$TMP/page.md" \
      --from markdown --to html5 --standalone \
      --metadata lang=fr \
      --metadata title="$title" \
      --css=../../style.css \
      --include-in-header="$TMP/nav-articles.html" \
      -o "$SITE_DIR/articles/$sujet/$base.html"
  done
done

# articles.md concaténé (fichier généré, non versionné) + copie téléchargeable.
{
  printf '# Docs tech — tous les articles\n\n'
  printf '> Fichier généré automatiquement par `scripts/build-site.sh`. Les sources à jour restent les fichiers de `articles/<sujet>/`.\n\n'
  for dir in articles/*/; do
    if [ -f "${dir}README.md" ]; then
      cat "${dir}README.md"
      printf '\n\n---\n\n'
    fi
    find "$dir" -maxdepth 1 -type f -name '*.md' ! -name 'README.md' -print | sort \
      | while IFS= read -r f; do
          cat "$f"
          printf '\n\n---\n\n'
        done
  done
} > articles.md
cp articles.md "$SITE_DIR/articles.md"

# EPUB de tous les articles (même concaténation que le workflow EPUB historique).
{
  for dir in articles/*/; do
    if [ -f "${dir}README.md" ]; then
      cat "${dir}README.md"
      printf '\n\n---\n\n'
    fi
    find "$dir" -type f -name '*.md' ! -path "${dir}README.md" -print | sort \
      | while IFS= read -r f; do
          cat "$f"
          printf '\n\n---\n\n'
        done
  done
} > "$TMP/epub-src.md"
pandoc "$TMP/epub-src.md" \
  --from markdown \
  --to epub \
  --output "$SITE_DIR/articles.epub" \
  --metadata title="Docs tech — tous les articles" \
  --metadata lang=fr \
  --toc \
  --epub-chapter-level=1

echo "Site généré dans $SITE_DIR/"
find "$SITE_DIR" -type f | sort
