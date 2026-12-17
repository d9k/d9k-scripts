# VK hotkeys d9k

Userscript for vk.ru (`main.js`).

It adds keyboard shortcuts for the frequent music actions on the track page.

```
// @match        *://*.vk.ru/*
// @grant        none
```

No Tampermonkey `@grant` is required.

## Keyboard shortcuts

| Keys                 | Action                                        |
| -------------------- | --------------------------------------------- |
| `Ctrl` + `Alt` + `R` | **R**epost the track (opens the share dialog) |
| `Ctrl` + `Alt` + `A` | **A**dd the track to a playlist               |
| `Ctrl` + `Alt` + `L` | **L**ike the track                            |
| `Ctrl` + `Alt` + `E` | **E**xploding head reaction                   |
| `Ctrl` + `Alt` + `F` | **F**ind in chat (opens search)               |
| `Ctrl` + `Alt` + `Y` | **Y**es, confirm                              |

## Dependencies

[hotkeys-js v3.13.7](https://github.com/jaywcjlove/hotkeys-js) is inlined into
`main.js` in its `DEPENDENCIES` section.

## Notes and caveats

- **You must click inside the page at least once** before any hotkey works — a
  `hotkeys-js` limitation.
- If `clickMusicAddButton()` fails, `ctrl+alt+a` retries with the fallback
  `clickMusicAddButton2()`.
