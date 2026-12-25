# ArteonTools pour SPIP

Ce plugin affiche dans un article SPIP un outil gratuit de [arteontools.com](https://arteontools.com/fr/widgets) : un convertisseur d'unités, un compteur de caractères, un vérificateur de contraste et bien d'autres. 288 outils existent en français, et SPIP les affiche dans la langue de l'article quand elle est disponible.

## Installation

1. Téléchargez [`arteontools-spip-1.0.0.zip`](../downloads/arteontools-spip-1.0.0.zip) et décompressez le dossier `arteontools` dans `plugins/`.
2. Activez le plugin dans **Configuration > Gestion des plugins**.

## Utilisation

Écrivez dans le texte d'un article :

```
<arteontools|outil=px-to-rem>
```

Le nom de l'outil est la dernière partie de l'adresse du widget, que vous trouverez sur [arteontools.com/fr/widgets](https://arteontools.com/fr/widgets).

| Paramètre | Valeurs | Par défaut |
| --- | --- | --- |
| `outil` | nom de l'outil, obligatoire | |
| `langue` | `fr`, `en`, `de`, `es`, `it`, `pt`, `pl`, `cs`, `ar`, `el`, `hi`, `id`, `ja`, `ro`, `th`, `tr`, `uk`, `vi` | langue de l'article, puis anglais |
| `theme` | `clair`, `sombre`, `auto` | `clair` |
| `couleur` | `vert`, `bleu`, `violet`, `rouge`, `orange`, `rose`, `graphite` ou un code comme `1a73e8` | `vert` |
| `coins` | `arrondis`, `carres` | `arrondis` |
| `texte` | `normal`, `grand` | `normal` |
| `bordure` | `oui`, `non` | `non` |
| `hauteur` | hauteur en pixels avant le chargement, de 200 à 3000 | `640` |
| `credit` | `oui`, `non` : une ligne sous l'outil avec un lien vers sa page | `non` |

Si une valeur ne convient pas, l'espace privé affiche un message avec les valeurs possibles. Le site public utilise la valeur par défaut.

L'outil s'affiche dans une iframe et fonctionne dans le navigateur du visiteur. Le plugin ne demande ni compte ni clé.

Testé avec SPIP 4.4.34 et PHP 8.3.

## Licence

[MIT](arteontools/LICENSE)
