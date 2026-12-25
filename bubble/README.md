# ArteonTools Widgets for Bubble

A Bubble plugin with one element that shows a calculator, converter or checker from [arteontools.com](https://arteontools.com) on a page of your app. The element adjusts its height to the tool.

**Install it from the marketplace:** [ArteonTools Widgets](https://bubble.io/plugin/arteontools-widgets-1798235169261x693539521820098600)

## Fields

| Field | What it does |
| --- | --- |
| Tool | A list of popular tools |
| Other tool | The name of any other tool, for example `KG to LB`, or an address from [arteontools.com/widgets](https://arteontools.com/widgets). It accepts dynamic values |
| Language | 18 languages. A tool that is not available in the chosen one opens in English |
| Theme | Light, dark or the setting of the visitor's device |
| Color | Color of buttons and links |
| Corners, Text size | Rounded or square corners, normal or large text |

The state `Height` gives the current height of the tool in pixels.

## Code

The files hold the functions of the element: `initialize.js`, `update.js` and `preview.js`. The plugin is published under the MIT licence.
