# /commit

> Sauvegarde les modifications en cours dans un commit Git propre.

---

## Ce que fait cette commande

1. Lance `git status` pour voir ce qui a changé
2. Propose un message de commit clair basé sur les fichiers modifiés
3. Demande confirmation avant de commiter
4. Commite tous les fichiers modifiés et nouveaux (sauf ceux dans `.gitignore`)

---

## Comportement

- Si rien n'a changé : signale qu'il n'y a rien à commiter
- Si des fichiers sensibles sont détectés (`.env`, `*.key`, `*.pem`) : alerte et n'inclut pas ces fichiers
- Le message de commit doit être en français, concis, et décrire ce qui a changé
- Utilise toujours le format HEREDOC pour le message de commit

## Séquence d'exécution

```bash
git status
git diff --staged
git log --oneline -5
```

Puis, après confirmation :

```bash
git add <fichiers pertinents>
git commit -m "..."
```

## Règles

- Ne jamais inclure `.env` ou tout fichier listé dans `.gitignore`
- Ne jamais utiliser `git add -A` ou `git add .` sans vérifier d'abord ce qui sera inclus
- Toujours préférer ajouter les fichiers un par un ou par dossier explicite
- Ne jamais forcer un push sans confirmation explicite
