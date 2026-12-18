# themes/ — HERM visual identity

| path | what it is |
| --- | --- |
| `herm-logo/herm-logo.svg` | the mark: hexagon outline with the HERM "N" |
| `herm-logo/herm-logo.png` | 1024px raster of the same mark, transparent |
| `herm-wallpaper/herm-wallpaper-2560x1440.png` | the default wallpaper |
| `herm-wallpaper/generate-wallpaper.py` | the generator that produced it (reproducible) |
| `herm-theme/` | GTK 3 + GTK 4 dark theme `Herm-Dark` |
| `herm-plymouth/` | boot splash (Plymouth script theme) |

Palette: background `#0b0f14`, panel `#101c24`, accent `#2de1c2`, deep accent
`#1e88a8`, text `#e6f1f1`.

Regenerate the images:

```bash
python3 themes/herm-wallpaper/generate-wallpaper.py
```

Requires Pillow with Raqm support so the Arabic wordmark is shaped correctly.
The GTK theme is a real GTK stylesheet built on GTK's bundled Adwaita dark sheet;
it is not an image mockup.
