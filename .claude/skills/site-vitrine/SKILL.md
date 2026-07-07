---
name: site-vitrine
description: Crée ou met à jour un site vitrine pour une entreprise cliente (plombier, chauffagiste, garage auto, artisan local, etc.) en utilisant Claude Design pour le design puis en le convertissant en site statique déployé sur Netlify. Déclenche ce skill dès que l'utilisateur demande de créer un site pour une entreprise/un client, de finaliser ou déployer un design Claude Design existant (fichier .dc.html, projet claude.ai/design/p/...), de mettre à jour un site déjà en ligne, ou de "mettre un site sur Netlify" — même s'il ne mentionne pas explicitement "skill" ou "workflow".
---

# Site vitrine — de Claude Design à Netlify

Ce skill documente le pipeline établi pour livrer un site vitrine à un client : design assisté par Claude Design, conversion en HTML statique propre, rangement dans `livrables/`, déploiement Netlify. Utilisé pour la première fois sur OPTIM' EAU 72 (plombier) et IDEAL AUTOMOBILES (garage auto), à La Guierche (72).

## Pourquoi ce pipeline en deux temps (Claude Design → statique) ?

Claude Design produit des fichiers `.dc.html` : ils dépendent d'un runtime (`support.js`) qui interprète des balises personnalisées (`<x-dc>`, `<helmet>`, `x-import`, `{{ }}`, `sc-if`) pour permettre l'édition visuelle dans l'éditeur. C'est excellent pour itérer sur le design avec l'utilisateur, mais **ce n'est pas déployable tel quel** sur un hébergeur statique classique — il faut le convertir en HTML/CSS/JS ordinaire avant de le mettre sur Netlify.

## Étape 1 — Le brief

Rassemble ce qui est disponible avant de designer (l'utilisateur donne souvent un export Google Maps/Business, une conversation, ou un message direct) :
- Nom de l'entreprise, activité précise, ton de marque
- Coordonnées (adresse, téléphone), horaires
- Avis clients (texte + note), à recopier fidèlement — ne pas inventer d'avis
- Photos (chantiers, véhicules, logo) — demander à l'utilisateur de les fournir si absentes, ne jamais générer de fausses photos de réalisations
- Couleur/identité si une charte existe déjà (logo fourni = en extraire la teinte dominante)

Si des informations manquent (SIREN, réseaux sociaux, zone d'intervention), demande-les plutôt que de les inventer — un site vitrine sert de vitrine légale autant que commerciale.

## Étape 2 — Design dans Claude Design

Utilise les outils `mcp__claude_design__*` (`create_project`/`get_project`, `get_claude_design_prompt` pour charger le prompt système du designer, `write_files`, `render_preview`, etc.). Suis les instructions renvoyées par `get_claude_design_prompt` pour la structure `.dc.html` et la boucle de vérification visuelle (render → gate → fresh eyes).

Points à respecter pour ce type de site (petite entreprise locale) :
- Header sticky avec logo + CTA téléphone toujours visible
- Hero avec accroche, note Google (étoiles) si disponible, CTA clair
- Section services/prestations, section "à propos"/artisan si le contact humain est un argument de vente
- Avis clients repris mot pour mot (ne jamais résumer/reformuler un avis Google)
- Contact : adresse, horaires, téléphone, zone d'intervention
- Rester sobre : pas de stock photos génériques, pas de remplissage — si une section semble vide, demander du contenu réel à l'utilisateur plutôt que d'inventer

Laisse l'utilisateur valider le design dans Claude Design (partage le lien `open_url`) avant de passer à la conversion — la conversion en statique est plus lourde à refaire qu'un ajustement dans l'éditeur.

## Étape 3 — Conversion en HTML statique

Une fois le design validé, convertis le `.dc.html` en un site statique déployable. Dans l'ordre :

### 3.1 Récupérer tous les assets binaires

`read_file` refuse ou tronque les fichiers binaires de plus de 256 Ko (la plupart des photos). Utilise plutôt `render_preview(project_id, path)` sur **chaque fichier** (le `.dc.html`, `support.js`, chaque image référencée) pour obtenir un `serve_url` signé, puis télécharge-le avec `curl -sL -o <chemin_local> "<serve_url>"`. Ne télécharge que les assets réellement référencés dans le HTML (grep `src=` / `url(`) — pas tout le dossier `uploads/` qui contient souvent des versions brutes non utilisées.

Le `serve_url` expire après ~1h et ne doit **jamais** apparaître dans un texte destiné à l'utilisateur ou dans un fichier committé (c'est un lien à token). Seul `open_url` (lien `claude.ai/design/...`) est partageable.

### 3.2 Réécrire le HTML

Pars du `.dc.html` lu et transforme-le :

| Dans le `.dc.html` | Dans le statique |
|---|---|
| `<x-dc>`, `<helmet>`, `<script src="./support.js">` | Supprimés — contenu déplacé dans un `<head>`/`<body>` classique |
| `<x-import component-from-global-scope="image-slot" ... src="images/x.jpg">` | `<img src="images/x.jpg" ...>` classique |
| `style="..." style-hover="couleur:rouge;"` | Remplacé par une classe CSS (`.ma-classe:hover{color:red}`) dans un `<style>` du head — `style-hover` n'existe pas en HTML standard |
| `{{ maVariable }}` | La valeur par défaut trouvée dans `data-props` du script du bas du fichier |
| `<sc-if value="{{ x }}" hint-placeholder-val="{{ true/false }}">...</sc-if>` | Le contenu si la valeur par défaut est `true`, sinon supprimé |
| `<sc-for list="{{ items }}" ...><template>...</template></sc-for>` | Le contenu répété autant de fois que d'éléments réels (ex: avis, annonces) |
| Le `<script type="text/x-dc" data-dc-script">` (classe `Component extends DCLogic`) | Réécrit en JS vanilla à la fin du `<body>` — le cas le plus courant est l'animation d'apparition au scroll (`IntersectionObserver`), à réimplémenter en respectant `prefers-reduced-motion` |

Garde le même système visuel (typographies, couleurs, keyframes CSS) — la conversion ne doit rien changer au rendu, seulement la mécanique.

### 3.3 Vérifier

Ouvre le fichier local dans un navigateur si possible, ou au minimum relis-le pour t'assurer qu'aucune balise `x-*`, `{{ }}`, `sc-if`/`sc-for` ne subsiste — ce sont les signes qu'une conversion est restée incomplète.

## Étape 4 — Ranger dans `livrables/sites-web/`

Respecte la convention du workspace (voir `livrables/README.md`) :

```
livrables/sites-web/AAAA-MM-JJ_nom-du-projet_vN/
├── index.html
├── images/  (ou assets/, selon ce que le design utilisait)
└── .netlify/state.json   ← seulement si mise à jour d'un site existant
```

- **Nouveau site** : nouveau dossier `_v1`, pas de `.netlify/`.
- **Mise à jour d'un site déjà déployé** : crée un nouveau dossier daté avec le numéro de version suivant, et copie `.netlify/state.json` (qui contient le `siteId`) depuis l'ancien dossier livrable vers le nouveau — c'est ce qui permet à Netlify de reconnaître qu'il s'agit du même site plutôt que d'en créer un nouveau. Une fois le nouveau dossier confirmé fonctionnel, l'ancien peut être supprimé du dépôt (avec confirmation de l'utilisateur, voir plus bas).

Exemple réel : `2026-07-08_optim-eau-72_v1/` (premier déploiement) et `2026-07-08_ideal-automobiles_v3/` (le site existait déjà en v1/v2, le `.netlify/state.json` de v2 a été copié dans v3 avant déploiement).

## Étape 5 — Déployer sur Netlify

Utilise la CLI (`netlify status` pour vérifier que l'utilisateur est authentifié) :

```bash
cd livrables/sites-web/AAAA-MM-JJ_nom-du-projet_vN

# Nouveau site :
netlify deploy --prod --dir . --create-site <nom-slug-disponible>

# Site existant (le dossier .netlify/state.json a été copié à l'étape précédente) :
netlify deploy --prod --dir .
```

Le nom de slug doit être disponible sur Netlify (`<nom-slug>.netlify.app`) — s'il est pris, propose une variante à l'utilisateur plutôt que d'échouer silencieusement.

## Étape 6 — Vérifier le déploiement

```bash
curl -s -o /dev/null -w "status:%{http_code}\n" https://<nom-slug>.netlify.app
curl -s https://<nom-slug>.netlify.app | grep -o '<title>[^<]*</title>'
```

Un statut 200 et le bon titre suffisent comme vérification minimale. Si possible, ouvre aussi la page dans un navigateur pour un contrôle visuel rapide.

## Étape 7 — Rendre compte

Donne à l'utilisateur :
- L'URL Netlify de production (`https://<nom-slug>.netlify.app`)
- Le chemin du livrable dans `livrables/sites-web/`
- Toute anomalie git rencontrée (fichiers manquants, conflits) — ne jamais supprimer/écraser silencieusement d'anciennes versions sans confirmation explicite, même si elles semblent obsolètes

## Points de vigilance

- **Ne jamais inventer** d'avis clients, de photos de réalisations, de numéro SIREN ou d'adresse — ce sont des informations légales/commerciales réelles. Si elles manquent, demander.
- **Ne jamais committer/partager un `serve_url`** (lien `*.claudeusercontent.com`) — token à courte durée de vie, réservé aux téléchargements internes.
- **Toujours confirmer avant de supprimer** un ancien dossier livrable ou son historique Git (`git status` avant toute suppression, cf. `/commit`).
