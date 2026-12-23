# Components

Names are the Flutter kit's; the web class is in brackets.

| Need | Use |
| --- | --- |
| Top of a page | `PageHeader` with `HeaderAction`s |
| Name above a group | `SectionLabel` |
| Rows that belong together | `Group` of `GroupRow` (`.group`, `.row`) |
| A coloured thing that can be done | `ItemRow` in a `Group` (`.row.item`) |
| One thing on its own | `AppCard` (`.card`) |
| Choose one of 2 to 9 | `ChoiceGrid` (`.pieces`) |
| Two answers | `ButtonPair` (`.pieces.tall`) |
| One lone button | `FilledButton` from the theme (`.btn.primary`) |
| Tools side by side | `PieceRow` of `PieceButton` |
| Type something | `Group` of `GroupField` (`.field`) |
| How several things are going | `ScoreBar` (`.score`) |
| How one thing is going | `WaveRing`, `WaveBar` (`.ring`) |
| Done or not | `CookieTick` (`.tick`) |
| A short task over the page | `showAppSheet` |
| Cannot be undone | `confirm(destructive: true)` |
| What just happened | `showSnack` (`ui.snack`) |
| Nothing here yet | `EmptyState` |
| Pages | `AppShell` with `ShellPage` and `PageAction` (`.bar`) |

## Groups

Each row is its own surface, 2 from the next. Do not wrap a group in a card: the
gap must show the page behind it, or the pieces blur into one block. The one
exception is a control inside a row's panel (a `ChoiceGrid` in Settings), which
sits on the card and uses `surfaceContainerHigh`.

A row is a name (16, 600), a line under it (14, quiet) and at most one thing on
the right: a value, a switch, a tick or a chevron. A chevron means "opens
something"; a row that acts at once has none. The whole row is the target.

A part that draws its own surface inside `Group` implements `GroupPiece`, so the
group can hand it its shape. Use this for rows that fill with colour or can be
selected, instead of nesting a Material in a Material.

## Item rows

The row tells the state three ways, so it reads at a glance:

- *open:* card colour, soft tile, an empty ring
- *partly done:* the row fills from the left with the soft tone, as far as it is
  done
- *done:* the whole row in the mid tone, a solid tile, a cookie with a tick

The line under the name says the same in words ("5 glasses to go", "Done").
Ticking pops the cookie, buzzes, and shows a message with Undo.

## Choices

Equal widths, 48 high at least, labels in one or two words. All options in one
row if they fit; otherwise rows of 2 or 3, where a short last row leaves space
rather than stretching. Icons above labels only when the icons help to tell the
options apart.

More than nine options, or long names: open a sheet with a `Group` of rows, the
chosen one `selected`.

Things chosen from a calendar are pieces too: the month is three connected
pieces (back, the name, forward), days are 6-cornered cells 2 apart, and the
chosen day takes the chosen shape. Restyle the time picker the same way: hours
and minutes as two large pieces, AM and PM as a two-piece choice.

## Buttons

- The way on is filled with primary; the way out sits left of it on
  `surfaceContainerHigh`. Red only when it destroys something.
- A button's words are the act: "Add plant", "Delete note". Not "OK", "Submit".
- Actions of a page live in the dock. In the header go things about the page
  itself (search, filter). Never both.

## Fields

A card of the group with the label inside at 12, 600. No outline; on the web the
focused card turns `primaryContainer`. An error keeps the card and adds a red
line of text under the field that says how to fix it. Validate when leaving the
field or on save, not on every letter.

A longer editor is a page, not a sheet: a way out on the left, the title, and a
check on the right, disabled until there is something to save.

## Progress

`ScoreBar` when there are several things to count: a segment each, in its own
colour, 8 high, 4 apart. `WaveRing` or `WaveBar` for one thing. Both waves
flatten in the first and last tenth, so nearly full looks full, and leave a gap
before the track. Put the figure in the ring at 40 or more, with a word or two
under it.

Do not use a wave for loading. For loading, keep the layout and show content as
it arrives, or a plain spinner inside the button that was pressed.

## Sheets and dialogs

A sheet: corners 28, a 36 by 4 grabber, the title centred, content at once. It
ends in a `ButtonPair`, or saves as you go and has none. Messages from inside a
sheet need their own messenger, or they show behind it.

A dialog only asks: an icon tile, a question as the title ("Delete 3 notes?"),
one or two sentences on what will happen, a pair of buttons.

## Messages

What happened in a few words, and Undo as a second piece of the same group, with
a ring that empties as its time runs out. 2.5 seconds, 5 with Undo, 1.5 more for
a long line; with a screen reader, Undo waits. A new message replaces the last.
It floats above the bar and moves with it.

Do not announce what the screen already shows, such as "Settings saved" when the
switch moved.

## Navigation

Up to four pages sit in the bar; with five or more, the first three do and More
opens the rest as a second row of the same group. The first page is home: Back
returns to it, then leaves. Labels are always shown. The bar slides away when a
list is dragged down, comes back when it is dragged up, and hides for the
keyboard.

The dock belongs to the page: one to three `PageAction`s. Either actions (one of
them `primary`) or a choice (each with `selected`), not a mix of both kinds
unless the action follows from the choice (Notes | Journal | Add).

Scrolling pages end with `ShellInset.of(context)` of padding.

## Icons

One rounded set at one weight: 22 in tiles and headers, 18 to 20 beside text.
Outlined at rest and filled when selected, in the navigation only. An icon on
its own needs a tooltip and a label for screen readers.

## Charts

The card is the frame: no box, no axis lines, at most three faint guides. Bars
with round tops, 4 apart, from `chartColor`. The value in view is written as text
above the chart, and picking a bar changes that text. One figure in words
("2 h more than last week") beats a legend. A year of days is a grid of small
rounded squares, Monday first, today ringed.

## Widening the kit

Before writing a part, ask whether it is a group, a choice or a message in
disguise; most are. If it is new: take colours from the scheme, sizes from
`Dimens`, time from `Motion.of`, build its surface from `pieceShape`, give it a
semantic label and a 48 target, and add it to the picture test.
