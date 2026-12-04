# Resilient LLMs in Public Health

The follow repository is a series of documents to help people get started with safely using LLMs for public health.

If you are just getting started, take a loot at [[decision-tree]]

## Exporting the Decision Tree diagram

The decision tree source is [`docs/Decision Tree.mmd`](docs/Decision%20Tree.mmd). Its `%%{init}%%` header sets the `redux-color` theme, so exports always render in light mode regardless of your OS/browser theme.

Static exports live in [`out/`](out/). To regenerate them (requires Node.js; the first run downloads the CLI and uses a cached headless Chrome):

```bash
mkdir -p out

# SVG — vector, infinitely zoomable (equivalent to MdKite's "Export SVG")
npx -y @mermaid-js/mermaid-cli -i "docs/Decision Tree.mmd" -o "out/decision-tree.svg"

# PDF — vector, automatically fit to the diagram's dimensions
npx -y @mermaid-js/mermaid-cli -i "docs/Decision Tree.mmd" -o "out/decision-tree.pdf"

# PNG — 2x scale raster with an explicit white background
npx -y @mermaid-js/mermaid-cli -i "docs/Decision Tree.mmd" -o "out/decision-tree.png" -b white -s 2
```

Notes:

- Do not pass `-t dark` or rely on the viewer's theme; the file's own `redux-color` directive is what keeps the output light.
- If the PNG comes out blank or clipped (very tall diagrams can exceed Chrome's canvas limits), lower the scale: retry with `-s 1.5` or `-s 1`.
- Prefer the PDF or SVG for printing — the diagram is ~4300×8800 px, so the PNG is only readable when zoomed in.
