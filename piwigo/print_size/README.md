# Print Size for Piwigo

A plugin for the [Piwigo](https://piwigo.org) photo gallery. Under the dimensions of each photo it shows:

- how large the photo can be printed at one or two resolutions, 300 and 150 DPI by default,
- its aspect ratio, for example 3:2 or 16:9,
- the number of megapixels.

The plugin turns on the "Dimensions" field on the photo page while it is active. Visitors who read the gallery in American English see inches and everyone else sees centimetres. You can change the unit and the resolutions in the settings of the plugin. The texts are translated into 18 languages.

Everything is calculated on your server from the stored width and height. The plugin contacts no external service and loads no scripts. It was tested on Piwigo 16.5 with the Modus, Elegant, Smartpocket and default themes.

To work out the resolution for a chosen paper size, use the [centimetres to pixels converter](https://arteontools.com/print-and-screen/pixels-and-dpi/cm-to-px-converter) from ArteonTools.

## Installation

Download [print_size-16.a.zip](https://github.com/OskarWiktor/arteontools/raw/main/downloads/print_size-16.a.zip), unpack it in the `plugins` folder of your gallery and activate it in **Plugins**.
