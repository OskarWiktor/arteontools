# ArteonTools for JetBrains IDEs

A plugin for WebStorm, PhpStorm, IntelliJ IDEA, PyCharm and other JetBrains IDEs, version 2024.3 or newer. It adds three helpers for people who write web pages.

- **Insert Widget** puts the embed code of a free tool from [ArteonTools](https://arteontools.com/widgets) at the caret. Search more than 300 converters and calculators, choose one of 18 languages and set the theme and color.
- **Convert px to rem** and **Convert rem to px** change the value at the caret, every value in a selection, or values at many carets.
- **Check Contrast of Selected Colors** shows the contrast ratio of two hex colors and the WCAG level.

The actions are in the **Tools** menu and in the context menu of the editor, under **ArteonTools**. Set the root font size of the project in **Settings, Tools, ArteonTools**. The default is 16.

Conversions and contrast are calculated in the IDE without a network connection. An inserted widget loads from arteontools.com when a visitor opens your page. The link to the tool page under a widget is off by default.

## Installation

Download [arteontools-jetbrains-1.0.0.zip](https://github.com/OskarWiktor/arteontools/raw/main/downloads/arteontools-jetbrains-1.0.0.zip), open **Settings, Plugins**, click the gear icon and choose **Install Plugin from Disk**.

## Build and test

You need Gradle 9 and JDK 21.

```
gradle test buildPlugin
```

Add `-PideDir=/path/to/ide` to use an IDE you already have instead of downloading one. Building against 2026.3 needs JDK 25.
