# ArteonTools for CMSimple_XH

A plugin for [CMSimple_XH](https://www.cmsimple-xh.org) that shows free tools from [arteontools.com](https://arteontools.com) on your pages.

1. Download [arteontools-cmsimple-1.0.0.zip](https://github.com/OskarWiktor/arteontools/raw/main/downloads/arteontools-cmsimple-1.0.0.zip) and upload the `arteontools` folder to `plugins/`.
2. Open **Plugins**, **Arteontools**, find a tool and copy its code.
3. Paste the code into the text of a page, for example `{{{arteontools('px-to-rem')}}}`.

You set the colour, the scheme and the size in the configuration of the plugin, or in the code of a single tool: `{{{arteontools('px-to-rem', 'theme=dark lang=de')}}}`.

The plugin is tested on CMSimple_XH 1.7.6 and 1.8. `plugin_arteontools.xml` is the file that the plugin repository of CMSimple_XH reads.
