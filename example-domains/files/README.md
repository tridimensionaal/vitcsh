# Files domain

File and clipboard related helpers.

## Scripts

### clip-to-image
Save the clipboard image to `image.<format>` in the current directory

Requires a clipboard tool: `wl-paste` on Wayland or `xclip` on X11

```sh
clip-to-image
```

**TODO**: test on X11

---

### mv-lst-file
Move the most recently modified file from an input directory to an existing
directory or a destination filename. The destination's parent must exist.
Existing destination files are replaced, following normal `mv` behavior.

```sh
mv-lst-file --input-dir ~/Downloads --output-dir .
mv-lst-file --input-dir ~/Pictures/Screenshots --output-dir ./image.png
```

---

### touch-f
Create a new file with a starter template based on its extension. Extensionless
names and `.sh` files get an executable, standalone Bash command with strict
mode, `print_usage()`, help handling, and `main()`. Edit the description and body
to implement the command. Python and Markdown get their own small starters;
other extensions create empty files.

```sh
touch-f script
touch-f script.py
touch-f app.js
touch-f tool.sh
touch-f domains/files/scripts/my-command
```

Create the parent directory first. Existing files and symlinks are refused.
Use `touch-f -- -filename` for a filename starting with `-`.

## Functions

No functions in this domain yet.

## Aliases

- `mv-lst-d` — Move the latest file from `~/Downloads` to the current directory (via `mv-lst-file`)
- `mv-lst-pic` — Move the latest screenshot from `~/Pictures/Screenshots` to `./image.png` (via `mv-lst-file`)
