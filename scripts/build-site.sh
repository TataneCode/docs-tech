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
* { border-radius: 0; }
:root {
  --bg: #fdfdfd;
  --fg: #1a1a1a;
  --border: #1a1a1a;
  --border-soft: #b8b8b8;
  --accent: #E5482D;
  --link: #1a5fb4;
  --code-bg: #f4f4f4;
  --header-bg: #efefef;
  --font-sans: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
  --font-mono: "DejaVu Sans Mono", ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --bg: #141414;
    --fg: #e8e8e8;
    --border: #e8e8e8;
    --border-soft: #555555;
    --accent: #ff7a59;
    --link: #8ab4f8;
    --code-bg: #222222;
    --header-bg: #262626;
  }
}
:root[data-theme="dark"] {
  --bg: #141414;
  --fg: #e8e8e8;
  --border: #e8e8e8;
  --border-soft: #555555;
  --accent: #ff7a59;
  --link: #8ab4f8;
  --code-bg: #222222;
  --header-bg: #262626;
}
body {
  max-width: 52rem;
  margin: 0 auto;
  padding: 2rem 1rem;
  background: var(--bg);
  color: var(--fg);
  font-family: var(--font-sans);
  font-size: 11pt;
  line-height: 1.6;
}
h1, h2, h3, h4 { line-height: 1.25; font-weight: 700; }
h1 { font-size: 1.6rem; border-bottom: 3px solid var(--border); padding-bottom: .3em; }
h2 { font-size: 1.25rem; border-left: 6px solid var(--accent); padding-left: .5em; }
h3 { font-size: 1.05rem; }
a { color: var(--link); text-decoration: none; }
a:hover { text-decoration: underline; text-decoration-color: var(--accent); text-decoration-thickness: 2px; }
a:focus-visible, button:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
code { font-family: var(--font-mono); font-size: 0.9em; background: var(--code-bg); padding: 1px 4px; }
pre { background: var(--code-bg); border: 2px solid var(--border); padding: 10px; overflow-x: auto; }
pre code { background: none; padding: 0; }
table { border-collapse: collapse; margin: 1em 0; border: 2px solid var(--border); }
th, td { border: 1px solid var(--border-soft); padding: 4px 10px; text-align: left; }
th { background: var(--header-bg); font-family: var(--font-mono); font-size: 0.8em; text-transform: uppercase; letter-spacing: 0.05em; }
blockquote { border-left: 4px solid var(--border); margin-left: 0; padding-left: 14px; }
nav.nav { margin-bottom: 1.5rem; font-family: var(--font-mono); font-size: 0.85rem; text-transform: uppercase; letter-spacing: 0.05em; }
nav.nav a { border: 2px solid var(--border); padding: .3em .6em; }
nav.nav a:hover { border-color: var(--accent); text-decoration: none; }
img { max-width: 100%; height: auto; }
#theme-toggle {
  position: fixed;
  bottom: 1rem;
  right: 1rem;
  z-index: 1000;
  font-family: var(--font-mono);
  font-size: 1rem;
  line-height: 1;
  padding: .5rem .6rem;
  background: var(--bg);
  color: var(--fg);
  border: 2px solid var(--border);
  cursor: pointer;
}
#theme-toggle:hover { border-color: var(--accent); color: var(--accent); }

@media (max-width: 640px) {
  body { padding: 1rem .75rem; font-size: 10.5pt; }
  h1 { font-size: 1.35rem; }
  h2 { font-size: 1.15rem; }
  table { display: block; overflow-x: auto; }
  pre { font-size: 8.5pt; padding: 8px; }
  #theme-toggle { bottom: .75rem; right: .75rem; }
}

@media (max-width: 400px) {
  body { padding: .75rem .5rem; }
  h1 { font-size: 1.2rem; }
}
EOF

cat > "$TMP/head-theme.html" <<'EOF'
<meta name="color-scheme" content="light dark">
<script>
(function () {
  try {
    var t = localStorage.getItem('theme');
    if (t === 'light' || t === 'dark') {
      document.documentElement.setAttribute('data-theme', t);
    }
  } catch (e) {}
})();
</script>
EOF

cat > "$TMP/theme-widget.html" <<'EOF'
<button id="theme-toggle" type="button" aria-label="Basculer entre thème clair et sombre" title="Thème clair / sombre">◐</button>
<script>
(function () {
  var btn = document.getElementById('theme-toggle');
  if (!btn) return;
  btn.addEventListener('click', function () {
    var attr = document.documentElement.getAttribute('data-theme');
    var effective = attr || (window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
    var next = effective === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', next);
    try { localStorage.setItem('theme', next); } catch (e) {}
  });
})();
</script>
EOF

{ printf '<nav class="nav"><a href="../../index.html">← Sommaire</a></nav>\n'; cat "$TMP/theme-widget.html"; } > "$TMP/before-article.html"
cp "$TMP/theme-widget.html" "$TMP/before-index.html"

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
  --metadata pagetitle="Docs tech" \
  --css=style.css \
  --include-in-header="$TMP/head-theme.html" \
  --include-before-body="$TMP/before-index.html" \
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
      --metadata pagetitle="$title" \
      --css=../../style.css \
      --include-in-header="$TMP/head-theme.html" \
      --include-before-body="$TMP/before-article.html" \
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
