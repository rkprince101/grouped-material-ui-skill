---
name: grouped-material-ui
description: Design and build app screens, widgets and websites in the Hushroom look, an opinionated take on Material 3 Expressive - connected "grouped" pieces with 24 outside and 6 inside corners, chosen pieces that change shape, a whole palette from one hue, a floating bar with a dock, wavy progress, cookie ticks, Lexend, calm copy. Ships tested Flutter and web kits, a palette checker and a screen renderer. Use it whenever someone wants an app, page, screen, settings, form, sheet, snackbar, tablet layout, home-screen widget or landing page that should look designed rather than stock; says a UI looks basic, plain, cluttered or generic; asks for grouped corners, "like Hushroom", "match our app", "the same UI", or a Material 3, Material You or expressive redesign; or starts a new Flutter app and gives no other style. Not for questions about Material's own specs or stock Compose components.
---

# Grouped Material UI

A calm, tactile take on Material 3. It keeps Material's colour roles, touch
targets and accessibility, and replaces its default look (lone cards, outlines,
dividers, shadows) with one idea: **things that belong together are one shape,
cut into pieces.**

It was worked out on a shipped app, [Hushroom](https://focusfuse.co.in/hushroom/),
and its website, [focusfuse.co.in](https://focusfuse.co.in). Look at either to
see it at full size. The kits here are that code with the app taken out of it.

## The look, in seven moves

If a screen has these, it reads as this design. If it is missing two or more, it
reads as stock Material with a tint.

1. **Groups, not cards and dividers.** Rows, buttons, segments, fields: pieces
   2 apart, corners 24 on the outside of the group, 6 where pieces meet. The gap
   does the dividing, so there is never a line, an outline or a shadow.
2. **A chosen piece changes shape.** One at an end or corner squares up (6 all
   round); one between others rounds out (24 all round); it morphs in 250ms. The
   shape says "this one" even without colour. A piece that only acts keeps its
   shape.
3. **One hue makes everything.** Page, cards, text and accent are tones of a
   single hue, so nothing sits on a grey that belongs to another palette. Things
   the person made (a habit, a category) keep their own hue on top.
4. **One family, two weights.** Lexend 400 and 600, seven sizes. Hierarchy is
   size and weight; quiet text is a colour role, never opacity.
5. **Navigation floats, and the page's actions dock on it.** An 80dp bar near
   the thumb; above it, joined as one group, the one to three things you most
   often do on this page. No floating action button.
6. **Progress is a wave, finishing is a cookie.** A wavy line for what is under
   way; a circle that blooms into a nine-lobed cookie when something is done.
   These are the only flourishes. Used elsewhere they stop meaning anything.
7. **Plain, kind words.** Sentence case, no exclamation marks, no emoji, no
   blame. A button says what it does.

## Workflow

### 1. Understand the screen before drawing it

Write down, in a sentence each: what the person came to do, the one thing they
should see first, the one to three actions they repeat, and what is secondary.
Those answers fill the layout directly: the lead, the dock, the fold. A screen
that looks cluttered nearly always skipped this step.

If the project already has a design system, read it first. Reuse its components
and bring in the moves above through them. A second way of doing the same thing
is a bug.

### 2. Pick the hue

Take it from the brand, or ask for a feeling and choose. Then check it:

```bash
python scripts/palette.py 215            # or "#1F6FEB"; report with contrast
python scripts/palette.py 215 --as css   # or kotlin, json
```

Do not hand-pick lighter and darker shades. The formula darkens teals and
yellows, and quietens greens, which is where hand-made palettes fail. Details:
`references/tokens.md`.

### 3. Start from a kit

| Building | Do this |
| --- | --- |
| Flutter | Copy `assets/flutter/ui/` to `lib/ui/`, `assets/fonts/` to `fonts/`, declare both Lexend weights in `pubspec.yaml`, import `ui/ui.dart`. Read `assets/flutter/example_main.dart` once: it is a whole small app. |
| Web | Copy `assets/web/ui.css` and `ui.js`, load Lexend and Material Symbols Rounded. Read `assets/web/example.html` once. |
| Compose, Android widgets, other | `references/platforms.md` |

The Flutter kit was built and tested on Flutter 3.44 and needs no packages (an
older Flutter may lack `SnackBar.persist` or null-aware list elements). Keep the
kit's files as they are where you can and write screens with them; when a screen
needs a part the kit lacks, add it to the kit so the next screen has it.

In an existing app, bring in `tokens.dart`, `palette.dart` and `theme.dart`
first (everything shifts at once), then replace components one kind at a time:
lists, choices, buttons, sheets, messages, navigation.

### 4. Compose the screen

Read `references/layouts.md` for the shape of each kind of page (a day, a list
and its detail, one focused thing, settings, a form, empty, tablet, website),
and `references/components.md` when choosing or making a part. In short:

- Page title 28 with its actions beside it. Gutters 16. Lead card, then groups,
  each under a 16 SemiBold label with 20 above and 8 below.
- Two to four options: a `ChoiceGrid`, all visible. A dropdown hides the answer.
- Two buttons: a `ButtonPair`, the way out on the left.
- Every deletion shows a message with Undo, or asks first if it cannot be undone.
- Wide: use both halves. The first pane leads, the second supports it, and the
  navigation stands on the right.

### 5. Look at it

Never hand over a screen you have not seen. For Flutter, copy
`assets/flutter/visual_check_test.dart`, list your screens in it, run

```bash
flutter test --update-goldens test/visual_check_test.dart
```

and open the pictures: light, dark, 360 wide at 130% text, and 1280 x 800. For
the web, take the same four in a headless browser. Then go through the list
below against the pictures, not the code.

## What to check

- **Squint:** is there one clear first thing? Do groups read as groups?
- **Corners:** 24 outside and 6 inside at every end, including a short last row
  of a grid and the place where the dock meets the bar. A wrong corner is the
  most visible mistake in this design.
- **Chosen states:** visible in greyscale (shape), and on this hue (colour).
- **Dark:** cards still separate from the page. Over a wallpaper or a very large
  page they go a step *lighter* than the page.
- **Large text:** nothing cut off; rows grow, so heights are minimums.
- **The end of the list** clears the floating bar.
- **Words:** read every label aloud. See `references/voice.md`.
- **Reduced motion, screen reader:** the kits handle both; new parts must too.
  A tick inside a row is a control of its own, with its own label.

## Taste: what gets sent back

Corrections from real reviews of this design. They are the difference between
correct and good.

- **"It looks basic."** The parts are right but the page is a stack of equal
  cards. Give the page a lead, use the thing's own colour across the whole row
  when it is done, and let shape carry state.
- **"It looks cluttered."** Fold what is finished into one row, remove any
  button that is already in the dock, and cut helper text that repeats a label.
- **Wasted sides on a tablet.** A phone column in the middle of a wide screen is
  the most common failure. Show the choice and its detail side by side, and
  start with something useful in the detail pane instead of "Select an item".
- **Duplicate ways in.** If the statistics are already on screen, there is no
  Statistics button.
- **Pickers from another design.** The stock date and time dialogs, dropdowns
  and snackbars break the look at once. Restyle them with the first screen, not
  at the end.
- **Fields with outlines.** A field is a card of its group with the label
  inside. No line, focused or not.
- **Options wrapped over several lines** when they fit in one: date, time and
  "no date" are one row of three pieces.
- **Messages that never leave.** Flutter keeps a snackbar with an action until
  it is tapped. `showSnack` in the kit sets the time; use nothing else.
- **Long words on a narrow rail.** Drop the icon and turn the word a quarter, to
  read from bottom to top. Never cut it.

## Making it this app's own

The grammar above stays. These should change, or every app looks like Hushroom:
the hue; what the lead card shows; the hero of the focus page; the icons (one
set, one weight); a character or illustration of the app's own for empty states.
Do not reuse Hushroom's mushroom, name or artwork in another product.

## Files

- `references/tokens.md`: colour formula, type, spacing, shape, motion, touch
- `references/components.md`: every part, when to use it, how it is built
- `references/layouts.md`: page recipes for phone, tablet and web
- `references/voice.md`: copy rules with before and after
- `references/platforms.md`: web kit, Compose, Android widgets and notifications
- `scripts/palette.py`: a palette from a hue, checked for contrast
- `assets/flutter/`, `assets/web/`: the kits and an example of each
- `assets/fonts/`: Lexend Regular and SemiBold (SIL Open Font License 1.1)
