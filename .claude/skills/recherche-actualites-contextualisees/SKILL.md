# Skill : recherche-actualites-contextualisees

> Veille intelligente filtrée selon le contexte personnel de l'utilisateur.

---

## Quand activer cette skill

Activée automatiquement quand l'utilisateur :
- Lance la commande `/morning`
- Demande "fais-moi un point sur les actualités"
- Demande "donne-moi les news du jour"
- Demande une veille sur un sujet en lien avec ses projets

---

## Mission

Effectuer une veille des actualités du jour, **filtrée selon le contexte personnel** de l'utilisateur, afin de remplacer le scroll matinal par une lecture utile de 30 secondes.

---

## Procédure

### Étape 1 : Charger le contexte utilisateur

Lire silencieusement :
1. `CLAUDE.md`
2. `context/CONTEXT.md`
3. `context/HISTORY.md`

Identifier :
- Le secteur d'activité de l'utilisateur
- Ses objectifs court terme
- Ses projets actifs
- Les technologies, partenaires ou thématiques qui le concernent

### Étape 2 : Définir le périmètre de veille

Par défaut, couvrir :
- **Actualités IA** (modèles, outils, annonces majeures)
- **Secteur d'activité de l'utilisateur** (selon CONTEXT.md)
- **Thématiques liées aux projets actifs**

### Étape 3 : Effectuer la recherche

Utiliser WebSearch pour récupérer les actualités du jour. Privilégier les sources fiables et récentes. Pour chaque thème, viser 2 à 4 actus pertinentes.

### Étape 4 : Filtrer et présenter

Pour chaque actu retenue :
- Pertinente vis à vis du contexte ? Garder.
- Bruit, doublon, marketing ? Écarter.

Format de sortie :

```
**[Thématique]**
- [Titre court de l'actu] : [1 phrase de résumé concrète, avec source]
```

---

## Règles importantes

- Maximum 1 page de sortie, c'est une routine matinale
- Pas de phrases creuses, pas de remplissage
- Toujours nommer la source de l'actu
- Communication en français
- Pas de tirets longs (em dashes)
- Si une actu mérite une action de l'utilisateur, le suggérer en 1 phrase
