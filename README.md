# AutoCAD LISP Tools

A collection of AutoLISP productivity commands for AutoCAD (macOS & Windows).

## What's Included

| Command | What it does |
|---------|-------------|
| `H` | Associative hatch on layer `3_Hachures` (SOLID pattern, BYLAYER color) |
| `CL` → `CLX` | XLINE construction line on layer `1a_Constructions` |
| `DFF` / `DBB` | Bring selected objects to Front / Back |
| `DF` / `DB` | Bring Above / send Under a reference object |
| `SP` | Re-select the previous selection set |
| `SS` | Select all objects on the same layer(s) |
| `LO` / `LU` | Lock / Unlock layer(s) of selected objects |
| `FO` | Freeze layer(s) of selected objects |
| `LAOFF` | Turn off layer(s) of selected objects |
| `MP` | Place a POINT at the midpoint between two picks |
| `CPL` | Copy objects to another layer |
| `CPH` | Copy objects to layer `3_Hachures` |
| `TTMT` / `MTTT` | Convert TEXT ↔ MTEXT |
| `BP` | Create a boundary polyline from an internal point |
| `TRACKPAD` / `MOUSE` | Switch zoom settings for trackpad vs mouse |

## Quick Install

```bash
# macOS or Windows — requires Python 3
python install.py
```

That's it. Open a new drawing in AutoCAD and the commands are ready.

## Manual Install

If you prefer to do it yourself:

1. **Clone or download** this repo anywhere on your machine.
2. **Add the repo folder** to AutoCAD's support file search path:
   - Run `OPTIONS` → **Files** tab → **Support File Search Path** → **Add**
   - Browse to this repo's folder
3. **Set up the loader:**
   - Copy `acaddoc.lsp` and `acadUser.pgp` into AutoCAD's Support folder:
     - **macOS:** `~/Library/Application Support/Autodesk/AutoCAD <version>/R<build>/roaming/@en@/Support/`
     - **Windows:** `%APPDATA%\Autodesk\AutoCAD <version>\R<build>\<locale>\Support\`
   - Restart AutoCAD (or open a new drawing)

## How It Works

- `acaddoc.lsp` is loaded automatically by AutoCAD on every new drawing.
- The bootstrap (deployed by the installer) points at this repo's `acaddoc.lsp`.
- The repo's `acaddoc.lsp` loads all individual scripts from `lisp/`.
- `acadUser.pgp` defines keyboard aliases (`H`, `CL`, etc.) in UTF-16BE format.

## Uninstall

```bash
python install.py --uninstall
```

This restores your original `acaddoc.lsp` from backup. To fully remove, also delete the alias lines from `acadUser.pgp` if desired.

## Cross-Platform Notes

- **AutoLISP is identical** on Mac and Windows — the scripts work everywhere.
- **macOS quirks handled:** no `vl-*` functions, no top-level `(vl-load-com)`, ASCII-only files.
- **Installer** works on both platforms (Python 3).

## License

MIT — use freely, share widely.