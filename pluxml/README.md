# ArteonTools pour PluXml

Ce plugin affiche un outil gratuit d'[arteontools.com](https://arteontools.com/fr/widgets) dans un article ou une page statique : un convertisseur d'unités, un compteur de mots, un vérificateur de contraste et près de 300 autres outils en français.

## Installation

1. Téléchargez [`arteontools-pluxml-1.0.0.zip`](../downloads/arteontools-pluxml-1.0.0.zip) et décompressez le dossier `arteontools` dans `plugins/`.
2. Dans l'administration, ouvrez **Paramètres**, puis **Plugins**, et activez **ArteonTools**.

## Utilisation

Ouvrez la configuration du plugin, choisissez un outil et copiez le code. Collez-le dans un article ou une page statique :

```
[arteontool px-to-rem]
```

La configuration fixe aussi l'apparence de tous les outils. Vous pouvez la changer pour un seul outil dans son code :

```
[arteontool px-to-rem lang=de theme=dark color=1a73e8 corners=square text=large border=yes credit=yes height=640]
```

| Option | Valeurs |
| --- | --- |
| `lang` | Un code de langue comme `fr`, `en` ou `de`. Sans cette option, l'outil suit la langue du site, puis l'anglais. |
| `theme` | `light`, `dark`, `auto` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` ou un code comme `1a73e8` |
| `corners` | `rounded`, `square` |
| `text` | `normal`, `large` |
| `border` | `yes`, `no` |
| `credit` | `yes` ajoute sous l'outil une ligne avec un lien vers sa page. Désactivé par défaut. |
| `height` | Hauteur en pixels avant le chargement de l'outil, de 200 à 3000. Elle s'ajuste ensuite toute seule. |

Le plugin ignore une valeur incorrecte et garde celle de la configuration. Les codes placés dans `<code>` et `<pre>` restent du texte, tout comme ceux des commentaires. Le flux RSS ne contient pas les outils, car les lecteurs de flux n'affichent pas les iframes.

L'outil fonctionne dans le navigateur du visiteur, dans une iframe chargée depuis arteontools.com. Le plugin ne demande ni compte ni clé.

Testé sur PluXml 5.8.23 avec PHP 8.3. La configuration existe en français, en anglais, en allemand et en espagnol.

## Licence

[MIT](arteontools/LICENSE)
