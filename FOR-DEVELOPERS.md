# Notes for the developers — things I ran into while translating

**From:** Bohan — [youtube.com/@bohanyt](https://youtube.com/@bohanyt)
**Game build:** Steam `23785927` (public branch)
**Platform:** Windows 11

Hello Polychroma! I've been building an unofficial Indonesian translation of
Until Then. Doing that meant spending a lot of time inside the game's files, and
along the way I ran into a handful of things that look like genuine bugs — some
of which affect *all* your official localizations, not just my fan one.

I'm writing them down here in case they're useful. Everything below is either
reproducible in the untouched English build or provable from your shipped files.
I checked each item against vanilla English before listing it, so none of these
are caused by my patch.

---

## 1. Scene Select: the UI tick sound machine-guns while drag-scrolling, and Back steals focus

**Where:** Main menu → Scene Select
**Reproduce (clean English install):**

1. Left-click and hold on the chapter list, then drag up or down.
2. The UI tick sound fires over and over for as long as the mouse keeps moving.
3. Let go — the Back button is now focused, even though the cursor never touched it.

**What's happening,** based on the shipped scripts:

- `ui/components/CoolScrollContainer.gd` → `_input()`: while `_dragging`, every
  `InputEventMouseMotion` calls `_release_focus_from_owner()`. Focus is dropped
  on *every* mouse-move event.
- `ui/components/Game/SceneSelectPage/SceneSelectPage.gd` → `_process()`: every
  frame, `if get_viewport().gui_get_focus_owner() == null: back_btn.grab_focus()`.
- `ui/components/Game/FocusableControl.gd` → `focus_entered` plays
  `ui/sfx/tick.wav`. Back is a `FocusableButton`, which uses that script.

So a drag becomes a loop: release focus → re-grab onto Back → play tick →
release again, at input/frame rate. The audible spam and the focus landing on
Back are the same bug.

Possible directions: skip the `back_btn.grab_focus()` fallback while the scroll
container is dragging, or suppress the tick for focus changes the player didn't
initiate.

---

## 2. The localized story scripts are out of sync with the English ones — in every language

This is the one I'd most want you to see, because it affects your paying
players in **all seven official locales**, and it isn't a text problem — it's
missing *engine commands*.

I compared the Ink bytecode string tables of `assets/story/**` against
`assets/story/locales/<lang>/**`, file by file. The same files come out
structurally different in every locale, and the differences are commands.

**English has commands the localized files don't:**

| File | EN | de | es | fil | fr | Missing from every locale |
|---|---|---|---|---|---|---|
| `10/2/$.inkb` | 145 | 139 | 139 | 139 | 139 | 2× `$ flip_h MarkBorja false` |
| `5/2/PostJustinPerf.1d.inkb` | 122 | 116 | 116 | 116 | 116 | 2× `$ flip_h MarkBorja false` |
| `lo/11/Ripples.inkb` | 51 | 45 | 45 | 45 | 45 | `$ F MarkBorja default`, `$ flip_h MarkBorja true` |
| `5/2/$.inkb` | 237 | 231 | 231 | 231 | 231 | same class of commands |
| `10/10b/Highway/1d.inkb` | 173 | 171 | 171 | 171 | 171 | same class of commands |

`$ flip_h` sets sprite facing and `$ F` sets the facial expression. When those
are absent, the character keeps whatever facing/expression it had — so
non-English players are seeing Mark face the wrong way in those beats.

**And the reverse — locales carry commands English lacks:**

| File | EN | de | Only in the localized file |
|---|---|---|---|
| `5/3/Explanation.1d.inkb` | 155 | 156 | `$ play_sound DropPebbleFloor` |
| `2/4/Painting.1d.inkb` | 741 | 742 | 1 extra entry |
| `6/8/RidelConvo.1d.inkb` | 114 | 115 | 1 extra entry |
| `5/10b/Sidewalk.inkb` | 68 | 69 | 1 extra entry |
| `lo/8/1/Rooftop.1d.inkb` | 303 | 306 | 3 extra entries |

Files affected per locale: **de 13 · es 13 · fr 14 · it 13 · fil 7 · ja 7 · zh-CN 8.**

Seven of them are broken in *every* locale, which is what makes me think this is
an export-pipeline issue rather than per-language editing:
`10/2/$.inkb`, `5/2/$.inkb`, `5/2/PostJustinPerf.1d.inkb`,
`10/10b/Highway/1d.inkb`, `5/10b/Sidewalk.inkb`, `5/3/Explanation.1d.inkb`,
`lo/11/Ripples.inkb`.

It reads like the localized `.inkb` files were exported from a different
revision of the story than the English build that shipped — English later gained
`flip_h`/`F` fixes that never reached the localization export, and at least one
sound cue only ever existed on the localized side.

---

## 3. Locked thumbnails that are already dark render as solid black

![Scene select with a black thumbnail](screenshots/01-scene-select-black-thumbnail.png)

In Scene Select, the locked entry **"Butterflies in the Rain" (4.3b)** reads as a
missing image rather than a locked one. The thumbnail file is present and loads
fine — it's a night-and-rain shot, and the locked-state grayscale/darken pass
(`dark = 0.2`) pushes it to near-black. Brighter thumbnails survive the same
treatment, so only this one looks broken.

A slightly higher floor on the darkening, or a lock icon overlay, would make it
obvious the scene is locked rather than failing to load.

---

## 4. Small observations, not necessarily bugs

**The Filipino locale ships fewer story files.** `locales/fil` has **1014**
story `.inkb` files while `de/es/fr/it` have **1206** (`ja`/`zh-CN` have 1205).
The rest presumably fall back to English. Very possibly intentional, since parts
of the script are already Taglish — just flagging it.

**Riderless motorbike in the Ch4 rain scene.** During the "Kayak gimana?" /
"How so?" beat, the motorbike in the background has no rider. I couldn't
confirm whether that's intended framing, so treat this as a question rather than
a bug report.

![Rain scene with riderless motorbike](screenshots/04-rain-scene-riderless-motorbike.png)

---

## Things I checked and ruled out, so you can skip them

**Sprite layering in the Ch4 Christmas Eve street.** The NPCs by the fence read
as standing in front of the railings. It's identical in the untouched English
build, so it's the intended 2.5D y-sort behaviour, not something my patch did.

| Indonesian build | English build |
|---|---|
| ![ID](screenshots/02-ch4-street-sprite-layering-ID.png) | ![EN](screenshots/03-ch4-street-sprite-layering-EN.png) |

**"Untranslated" story files.** An early pass of my own tooling flagged ~47
files as shipped-untranslated in every locale. That was my false positive —
those files (`_main.inkb`, `5/10b/Mom*.inkb`, `5/5/Swerve.inkb`, …) contain only
YAML metadata and engine commands with no player-facing text. Nothing wrong there.

---

## About the translation itself

It's a free, unofficial fan translation, distributed as a patch only — no game
files are redistributed, and players need to own the game. If you'd rather it
didn't exist, say the word and I'll take it down. And if you'd ever want it as
an official locale, I'd be glad to hand over the whole thing.

Happy to share the extraction and diff scripts, per-file diffs, or to test a fix
build. Thank you for making this game — the only reason I'm this deep in its
files is that I wanted friends who don't read English to be able to feel it too.
