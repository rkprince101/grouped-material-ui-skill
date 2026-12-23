# Tokens

Contents: colour, coloured things, type, spacing, shape, motion, touch.
In Flutter these are `tokens.dart`, `palette.dart` and `motion.dart`; on the web
they are the custom properties at the top of `ui.css`.

## Colour

Everything is `hsl(H S% L%)` with one hue H. Because the page and the cards
carry a little of the accent's hue, the accent looks at home on them.

| Role | Light S, L | Dark S, L | Used for |
| --- | --- | --- | --- |
| surface | 30, 96 | 14, 7 | the page |
| surfaceContainerLowest (card) | 40, 99 | 14, 5 | cards, rows, fields |
| surfaceContainer | 32, 93 | 14, 15 | the floating bar, dock, rail |
| surfaceContainerHigh | 28, 91 | 12, 18 | unchosen pieces, round header buttons |
| surfaceContainerHighest | 24, 88 | 12, 22 | tracks of bars and rings |
| onSurface | 15, 11 | 10, 93 | text |
| onSurfaceVariant | 8, 36 | 8, 68 | quiet text and icons |
| primary | 55, 40 or darker | 86, 82 | the way on, waves, links |
| onPrimary | white | 60, 13 | text on primary |
| primaryContainer | 88, 91 | 40, 27 | the chosen piece, the lead card |
| onPrimaryContainer | 62, 17 | 90, 92 | text on it |
| secondaryContainer | 34, 87 | 14, 25 | neutral tiles in dialogs |
| outlineVariant | 14, 84 | 8, 28 | the sheet's grabber, little else |
| inverseSurface | 12, 20 | 10, 90 | messages |
| error (always hue 356) | 64, 44 | 90, 78 | overdue, delete, failed |

**Where the formula bends:**

- *Primary, light:* 40 is the lightest it may be. It steps darker until white
  reads on it and it reads on the page, both at 4.5:1. Blue, purple and rust stay
  at 40; teal and amber land at 36; yellows near 32.
- *Greens (130 to 175):* at these strengths a green turns to heavy mint and its
  pale container disappears into the page. Primary is 40, 30; container 38,
  about 86; in dark, primary 45, 70 and container 28, 27.
- *Dark cards* are darker than the page: wells, not tiles, which stays calm on a
  phone. Where the page is very large (a website) or is not yours (a wallpaper),
  use 12, 11 to 14, 15 so they lift off it.
- *Pure black (OLED), if offered:* page 000000, cards 0C0C0E, then 131315,
  1A1A1D, 222225.

`python scripts/palette.py --all` checks every hue. If you change the formula in
one place (script, Dart, CSS), change it in all three and run it again.

**Rules**

- Take roles, not values. A hex literal in a screen is a bug, except for data
  the person picked and artwork.
- Quiet text is `onSurfaceVariant`. Never fade `onSurface`: opacity fails
  contrast on one of the surfaces sooner or later.
- One primary-filled thing in view at a time, the way on. Everything else that
  is active is `primaryContainer`.
- Colour is never the only signal. Shape, a tick or a word goes with it.

### Hues that work well

Rust 12, amber 38, green 155, teal 192, blue 215, purple 275, plum 330, rose 345.
Offer a few as an accent choice; the whole app follows from the number.

## Coloured things

Something the person made and gave a colour (a habit, a tag, an account) keeps
that hue whatever the accent. Five tones, from `ItemColors`:

| Tone | Light | Dark | Where |
| --- | --- | --- | --- |
| solid | 48, 40 | 50, 66 | the tile and tick once done, its bar or ring |
| on | white | 40, 12 | the mark on solid |
| mid | 48, 82 | 30, 30 | the whole row once done |
| soft | 55, 92 | 22, 19 | the tile while open, the filled part of a row |
| ink | 50, 24 | 60, 84 | text and icons on soft and mid |

Store the hue, not the colour. Offer 275, 215, 192, 150, 95, 38, 12, 330: far
enough apart to tell on a chart, in an order where neighbours differ.

## Type

Lexend, line height 1.3 (1.5 for body), no letter spacing.

| Style | Size, weight | Use |
| --- | --- | --- |
| display | 40, 600 | a big figure or input |
| screenTitle | 28, 600 | the page's name, a hero number |
| title | 22, 600 | sheet and dialog titles, stat values |
| cardTitle | 16, 600 | names in rows, section labels |
| body | 16, 400 | paragraphs, fields |
| supporting | 14, 400 | the line under a name |
| label | 14, 600 | buttons, segments |
| caption, captionStrong | 12, 400 / 600 | nav labels, field labels |
| tiny | 11, 600 | weekday and month names |

Only a timer's digits go above 40. Use tabular figures for anything that counts.
On a website, headings grow with the window (`clamp`), up to about 64.

If the app must keep its own typeface, keep the sizes and the two weights.
Bundle fonts; a design that waits for the network flashes on first launch.

## Spacing

A 4 grid: 4, 8, 12, 16, 20, 24, 32, 48. The one exception is the 2 between
pieces.

| Gap | Where |
| --- | --- |
| 2 | pieces of a group; a name and the line under it |
| 4 | segments of a score bar; a section label's inset |
| 8 | separate cards; icon and text; label and its group |
| 12 | tile and text; text and what is on its right |
| 16 | page sides, inside cards and rows |
| 20 | above a section label; sheet sides |
| 24 | inside a lead card; after the last item |
| 32 | between two panes |

Sizes: touch target 48, row 56, item row 68, tile 44 (corner 14, icon 22), tick
40, dock piece 56, bar 80 tall and at most 480 wide, rail piece 76.

## Shape

| Radius | Where |
| --- | --- |
| 24 | cards, the outside of a group (26 on Android home-screen widgets) |
| 6 | where two pieces meet |
| 14 | a 44 tile; in general 32% of its side |
| 28 | sheets and dialogs |
| 8 | small chips, tooltips |
| pill | a lone button, the selected nav mark, bars |

**A corner is round only where no other piece touches it on either side.** That
one rule covers rows, columns, grids with a short last row and the dock over the
bar. `pieceShape(above:, below:, before:, after:)` is the rule in code.

**The chosen shape** follows from the resting one. If any of its corners is 24
(an end or a corner of the group), it becomes 6 all round. If none is, 24 all
round. If all four are (it is alone), it stays.

## Motion

| Change | Time | Curve |
| --- | --- | --- |
| colour, opacity, icon | 150 | standard |
| selection, toggle | 200 | standard |
| a piece changing shape | 250 | standard |
| the bar sliding away | 240 | ease in-out cubic |
| changing tab: cross-fade | 220 | linear |
| panel, or a page pushed: slide 1/8 of the width with a fade | 300 | fast out, slow in |
| a figure or a bar settling | 500 | emphasised decelerate |
| ticking something off: a pop from 82% | spring | stiffness 800, damping .6 |

Things that move or grow use the spring; colour never bounces. The wave travels
only while something is really running, one turn of its pattern in about 2.8
seconds on a ring. Under reduced motion everything arrives at once.

## Touch

Picking one of several: selection click. A toggle: light. Starting or pausing:
medium. Finishing something: medium, then light 90ms later. About to delete:
heavy. The same act always feels the same; nothing vibrates while scrolling.
