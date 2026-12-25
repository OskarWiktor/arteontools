# ArteonTools für REDAXO

Dieses AddOn zeigt kostenlose Tools von [arteontools.com](https://arteontools.com/de/widgets) in REDAXO-Artikeln, zum Beispiel einen Einheitenumrechner, einen Wortzähler oder einen Kontrast-Checker. Auf Deutsch gibt es 283 Tools, dazu Versionen in 17 weiteren Sprachen.

## Installation

1. Lade [`arteontools-redaxo-1.0.0.zip`](https://github.com/OskarWiktor/arteontools/raw/main/downloads/arteontools-redaxo-1.0.0.zip) herunter und entpacke den Ordner `arteontools` nach `redaxo/src/addons/`.
2. Installiere **arteontools** im Backend unter **AddOns**.

## Verwendung

Öffne die Seite **ArteonTools** im Backend, wähle ein Tool und kopiere den Code. Füge ihn in ein Textmodul ein:

```
[arteontool px-to-rem]
```

Auf derselben Seite legst du das Aussehen aller Tools fest. Für ein einzelnes Tool änderst du es im Code:

```
[arteontool px-to-rem lang=en theme=dark color=1a73e8 corners=square text=large border=yes credit=yes height=640]
```

| Option | Werte |
| --- | --- |
| `lang` | Ein Sprachcode wie `de`, `en` oder `fr`. Ohne diese Option folgt das Tool der Sprache des Artikels, danach Englisch. |
| `theme` | `light`, `dark`, `auto` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` oder ein Code wie `1a73e8` |
| `corners` | `rounded`, `square` |
| `text` | `normal`, `large` |
| `border` | `yes`, `no` |
| `credit` | `yes` zeigt unter dem Tool eine Zeile mit einem Link zu seiner Seite. Standardmäßig aus. |
| `height` | Höhe in Pixeln, bis das Tool geladen ist, von 200 bis 3000. Danach passt sie sich selbst an. |

Einen falschen Wert übergeht das AddOn und nimmt den aus den Einstellungen. Codes in `<code>` und `<pre>` bleiben Text. Im Backend siehst du immer den Code, das Tool erscheint nur auf der Website.

Das Tool läuft im Browser der Besucher, in einem iframe von arteontools.com. Ein Konto oder einen Schlüssel brauchst du nicht.

Getestet mit REDAXO 5.21.7 und PHP 8.3. Die Einstellungen gibt es auf Deutsch, Englisch und Spanisch.

## Lizenz

[MIT](LICENSE)
