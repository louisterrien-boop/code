#!/usr/bin/env bash
# Initialise un projet React + TypeScript (Vite) prêt pour un artifact claude.ai :
# Tailwind CSS 3.4.1, thème shadcn/ui, alias de chemin @/, composants shadcn/ui.
set -euo pipefail

if [ -z "${1:-}" ]; then
  echo "Usage: init-artifact.sh <project-name>" >&2
  exit 1
fi

PROJECT_NAME="$1"

if [ -d "$PROJECT_NAME" ]; then
  echo "Erreur : le dossier '$PROJECT_NAME' existe déjà." >&2
  exit 1
fi

echo "==> Création du projet Vite + React + TypeScript : $PROJECT_NAME"

NODE_MAJOR="$(node -v | sed 's/^v//' | cut -d. -f1)"

npm create vite@latest "$PROJECT_NAME" -- --template react-ts

cd "$PROJECT_NAME"

if [ "$NODE_MAJOR" -lt 20 ]; then
  echo "==> Node ${NODE_MAJOR} détecté, on épingle vite@5 pour compatibilité"
  npm install -D vite@5
fi

echo "==> Installation des dépendances de base"
npm install

echo "==> Installation de Tailwind CSS 3.4.1"
npm install -D tailwindcss@3.4.1 postcss autoprefixer
npx tailwindcss init -p

echo "==> Installation des dépendances shadcn/ui"
npm install -D @types/node
npm install class-variance-authority clsx tailwind-merge lucide-react tailwindcss-animate

echo "==> Configuration des alias de chemin (@/ -> src/)"
node <<'NODE'
const fs = require("fs");

for (const file of ["tsconfig.json", "tsconfig.app.json"]) {
  if (!fs.existsSync(file)) continue;
  const json = JSON.parse(fs.readFileSync(file, "utf8"));
  json.compilerOptions = json.compilerOptions || {};
  json.compilerOptions.baseUrl = ".";
  json.compilerOptions.paths = { "@/*": ["./src/*"] };
  fs.writeFileSync(file, JSON.stringify(json, null, 2) + "\n");
}
NODE

cat > vite.config.ts <<'EOF'
import path from "path"
import react from "@vitejs/plugin-react"
import { defineConfig } from "vite"

export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: {
      "@": path.resolve(__dirname, "./src"),
    },
  },
})
EOF

echo "==> Configuration de Tailwind (thème shadcn/ui)"
cat > tailwind.config.js <<'EOF'
/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: ["class"],
  content: ["./index.html", "./src/**/*.{ts,tsx}"],
  theme: {
    container: {
      center: true,
      padding: "2rem",
      screens: { "2xl": "1400px" },
    },
    extend: {
      colors: {
        border: "hsl(var(--border))",
        input: "hsl(var(--input))",
        ring: "hsl(var(--ring))",
        background: "hsl(var(--background))",
        foreground: "hsl(var(--foreground))",
        primary: {
          DEFAULT: "hsl(var(--primary))",
          foreground: "hsl(var(--primary-foreground))",
        },
        secondary: {
          DEFAULT: "hsl(var(--secondary))",
          foreground: "hsl(var(--secondary-foreground))",
        },
        destructive: {
          DEFAULT: "hsl(var(--destructive))",
          foreground: "hsl(var(--destructive-foreground))",
        },
        muted: {
          DEFAULT: "hsl(var(--muted))",
          foreground: "hsl(var(--muted-foreground))",
        },
        accent: {
          DEFAULT: "hsl(var(--accent))",
          foreground: "hsl(var(--accent-foreground))",
        },
        popover: {
          DEFAULT: "hsl(var(--popover))",
          foreground: "hsl(var(--popover-foreground))",
        },
        card: {
          DEFAULT: "hsl(var(--card))",
          foreground: "hsl(var(--card-foreground))",
        },
      },
      borderRadius: {
        lg: "var(--radius)",
        md: "calc(var(--radius) - 2px)",
        sm: "calc(var(--radius) - 4px)",
      },
      keyframes: {
        "accordion-down": {
          from: { height: "0" },
          to: { height: "var(--radix-accordion-content-height)" },
        },
        "accordion-up": {
          from: { height: "var(--radix-accordion-content-height)" },
          to: { height: "0" },
        },
      },
      animation: {
        "accordion-down": "accordion-down 0.2s ease-out",
        "accordion-up": "accordion-up 0.2s ease-out",
      },
    },
  },
  plugins: [require("tailwindcss-animate")],
}
EOF

echo "==> Feuille de style globale (variables CSS shadcn/ui)"
cat > src/index.css <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  :root {
    --background: 0 0% 100%;
    --foreground: 222.2 84% 4.9%;
    --card: 0 0% 100%;
    --card-foreground: 222.2 84% 4.9%;
    --popover: 0 0% 100%;
    --popover-foreground: 222.2 84% 4.9%;
    --primary: 222.2 47.4% 11.2%;
    --primary-foreground: 210 40% 98%;
    --secondary: 210 40% 96.1%;
    --secondary-foreground: 222.2 47.4% 11.2%;
    --muted: 210 40% 96.1%;
    --muted-foreground: 215.4 16.3% 46.9%;
    --accent: 210 40% 96.1%;
    --accent-foreground: 222.2 47.4% 11.2%;
    --destructive: 0 84.2% 60.2%;
    --destructive-foreground: 210 40% 98%;
    --border: 214.3 31.8% 91.4%;
    --input: 214.3 31.8% 91.4%;
    --ring: 222.2 84% 4.9%;
    --radius: 0.5rem;
  }

  .dark {
    --background: 222.2 84% 4.9%;
    --foreground: 210 40% 98%;
    --card: 222.2 84% 4.9%;
    --card-foreground: 210 40% 98%;
    --popover: 222.2 84% 4.9%;
    --popover-foreground: 210 40% 98%;
    --primary: 210 40% 98%;
    --primary-foreground: 222.2 47.4% 11.2%;
    --secondary: 217.2 32.6% 17.5%;
    --secondary-foreground: 210 40% 98%;
    --muted: 217.2 32.6% 17.5%;
    --muted-foreground: 215 20.2% 65.1%;
    --accent: 217.2 32.6% 17.5%;
    --accent-foreground: 210 40% 98%;
    --destructive: 0 62.8% 30.6%;
    --destructive-foreground: 210 40% 98%;
    --border: 217.2 32.6% 17.5%;
    --input: 217.2 32.6% 17.5%;
    --ring: 212.7 26.8% 83.9%;
  }

  * {
    @apply border-border;
  }
  body {
    @apply bg-background text-foreground;
  }
}
EOF

echo "==> Utilitaire cn() (src/lib/utils.ts)"
mkdir -p src/lib
cat > src/lib/utils.ts <<'EOF'
import { clsx, type ClassValue } from "clsx"
import { twMerge } from "tailwind-merge"

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
EOF

echo "==> Initialisation de shadcn/ui"
npx --yes shadcn@latest init -d -y --base-color slate || true

echo "==> Ajout des composants shadcn/ui"
npx --yes shadcn@latest add --all -y --overwrite || \
npx --yes shadcn@latest add accordion alert alert-dialog aspect-ratio avatar badge \
  breadcrumb button calendar card carousel checkbox collapsible command context-menu \
  dialog drawer dropdown-menu form hover-card input input-otp label menubar \
  navigation-menu pagination popover progress radio-group resizable scroll-area \
  select separator sheet skeleton slider sonner switch table tabs textarea toast \
  toggle toggle-group tooltip -y --overwrite

echo "==> Config Parcel (utilisée par bundle-artifact.sh)"
cat > .parcelrc <<'EOF'
{
  "extends": "@parcel/config-default",
  "resolvers": ["parcel-resolver-tspaths", "..."]
}
EOF

echo "==> Projet prêt : ./$PROJECT_NAME"
echo "    cd $PROJECT_NAME && npm run dev   # pour développer"
