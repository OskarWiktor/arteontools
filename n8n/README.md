# n8n workflow template

`brand-color-contrast.json` is a workflow for [n8n](https://n8n.io). You paste two lists of brand colors into a form, and it shows which text and background pairs are readable under WCAG AA or AAA.

## How to use it

1. In n8n, create a workflow and choose **Import from File** in its menu.
2. Pick `brand-color-contrast.json`.
3. Choose **Execute workflow**, fill in the form and send it.

You do not need an account or an API key. The contrast values come from the free [ArteonTools](https://arteontools.com) MCP server at `https://arteontools.com/mcp`, which accepts 60 requests a minute from one address, so one run checks up to 45 pairs.

Tested on n8n 1.123 and 2.50. You can check a single pair by hand in the [contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).
