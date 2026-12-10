# YT hotkeys d9k

Userscript for youtube.com (`main.js`).

It adds keyboard shortcuts for the operations that are otherwise a few mouse
clicks deep in the player controls: switching the subtitles language, saving the
video to a playlist and stepping the playback speed.

```
// @match        *://*.youtube.com/*
// @grant        none
```

No Tampermonkey `@grant` is required.

## Keyboard shortcuts

| Keys                 | Action                                                                       |
| -------------------- | ---------------------------------------------------------------------------- |
| `Ctrl` + `Alt` + `E` | Switch subtitles to **E**nglish                                              |
| `Ctrl` + `Alt` + `R` | Switch subtitles to **R**ussian                                              |
| `Ctrl` + `Alt` + `F` | **F**avorite: click the "Save / Добавить в плейлист" button below the player  |
| `Ctrl` + `Alt` + `S` | Open the playback **S**peed sub-menu                                         |
| `Ctrl` + `Alt` + `Q` | Play **[Q]uicker**: increase the speed by one step                            |
| `Ctrl` + `Alt` + `A` | Play c**[A]**lmly: decrease the speed by one step                             |

`Q` and `A` imply the speed panel: they open it first (same path as `S`), then
click the needed button, so they work with the controls hidden as well.

## How it works

Everything is done through the player's own UI, no internal YouTube APIs are used.

## Dependencies

[hotkeys-js v3.13.7](https://github.com/jaywcjlove/hotkeys-js) is inlined into
`main.js` in its `DEPENDENCIES BEGIN` section, so the script is self-contained.

## Notes and caveats

- **You must click inside the page at least once** before any hotkey works — a
  `hotkeys-js` limitation.
- The library's default `filter()` ignores shortcuts while a text field is focused,
  so hotkeys do not fire in the YouTube search box. This is intentional here.
- Requires the video player to be present on the page; otherwise the script logs
  `No player` into the console.
- The speed panel closes on its own; `S` is a no-op if it is already open.
