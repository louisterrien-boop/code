#!/usr/bin/env bash
# Bundle un projet React/Vite en un unique fichier HTML (bundle.html)
# prêt à être partagé comme artifact claude.ai.
set -euo pipefail

if [ ! -f "index.html" ]; then
  echo "Erreur : index.html introuvable. Lance ce script depuis la racine du projet." >&2
  exit 1
fi

echo "==> Installation des dépendances de bundling"
npm install -D parcel @parcel/config-default parcel-resolver-tspaths html-inline

if [ ! -f ".parcelrc" ]; then
  echo "==> Écriture de .parcelrc"
  cat > .parcelrc <<'EOF'
{
  "extends": "@parcel/config-default",
  "resolvers": ["parcel-resolver-tspaths", "..."]
}
EOF
fi

echo "==> Build avec Parcel (sans source maps)"
rm -rf dist .parcel-cache
npx parcel build index.html --no-source-maps --dist-dir dist --no-cache

echo "==> Inlining des assets dans un unique fichier HTML"
npx html-inline dist/index.html -o bundle.html

echo "==> Terminé. Artifact prêt : ./bundle.html"
