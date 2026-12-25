# ArteonTools Widget for OpenCart 4

Adds a free tool from [arteontools.com](https://arteontools.com/widgets) to any layout of your store: a unit converter on a product page, a contrast checker on an information page or a character counter in the sidebar. There are 342 tools in English and versions in 17 more languages.

## Install

1. Download [`arteontools.ocmod.zip`](../downloads/arteontools.ocmod.zip). Keep the file name, because OpenCart uses it as the extension code.
2. In the admin panel open **Extensions > Installer**, upload the file and press the green install button.
3. Open **Extensions > Extensions**, choose **Modules** and install **ArteonTools Widget**.
4. Add a module, choose the tool and save it.
5. Open **Design > Layouts**, pick a layout and add the module to the position you want.

## Settings

| Setting | What it does |
| --- | --- |
| Language of the tool | Follows the store language or stays with the one you choose. A tool that is missing in the store language is shown in English. |
| Tool | The list has a search field above it. |
| Heading above the tool | Separate for every store language. Optional. |
| Theme, Color, Corners, Text size, Frame line | Fit the tool to your theme. The color takes a preset or your own code. |
| Starting height | Used until the tool loads, then the height adjusts by itself. |
| Link to ArteonTools | One line below the tool with a link to its full page. Off by default. |

Tools run in the visitor's browser. The module loads them in an iframe from arteontools.com and needs no key or account.

Tested on OpenCart 4.0.2.3 and 4.1.0.4 with PHP 8.3.

## License

[MIT](arteontools/LICENSE.txt)
