# Layouts

Contents: the rules, a day, a list and its detail, one focused thing, settings,
an editor, an empty page, wide screens, a website.

## The rules

- One lead per page. It is the largest or the only tinted thing.
- Order by what the person needs next, not by data type.
- Phone content is one column, at most 720 wide; gutters 16.
- Secondary things fold: finished items are one row, "Completed, 4", that opens.
- A page earns a chart or a statistic only if it changes what someone does.

## A day (home)

```
Today                         title, date under it
[ how it is going: % and a score bar ]
Due today                     section label
[ item | item | item | item ] one group, each in its colour
Focus
[ 1h 20m focused            > ]
[ Start a session             ]  one group
[ Photo        |     + Add  ]  dock
[ Today  Focus  Todos  More ]  bar
```

The first group is what to do now. Things with nothing to say today leave
instead of showing a zero.

## A list and its detail

Phone: a group of rows; a row opens a page. Wide: the list on the left, the
detail on the right, the open row in its chosen shape. The right pane starts with
something true for the whole list (insights, totals, the first item) and changes
when a row is picked. Closing the detail returns to it.

Search is a filled 24 field at the top; filters are a `ChoiceGrid`, or chips that
scroll if there are many. Long lists get section labels (Pinned, This week).

## One focused thing (timer, player, reader)

No title and no cards. The thing in the middle, its controls as three connected
pieces under it (the middle one filled with primary), tools in one connected row
at the top, the mode in the dock. While it runs, fade everything but the thing
and its main control.

Wide: it stands alone in the centre. A tool opens as a pane on the left and the
thing slides over to make room, rather than being covered.

## Settings

Section labels over groups. In order: the account, how it looks, how each part
behaves, reminders, data, about. Values on the right with a chevron, switches
where it is yes or no, `ChoiceGrid` in the row itself for two to six options, so
nothing opens a page to show three choices. The red row (delete everything) is a
group of its own at the end.

Wide: sections as a list on the left, the chosen one on the right.

## An editor

A page with a way out, a title and a check. Fields and rows as groups in the
order someone would say them: what, when, how often, the rest. The common case
needs only the first field; everything else has a default that shows.

Related choices share a line: Today | Due time | No date.

## An empty page

The app's own character or an icon tile, a title that says what goes here, one
line on why it is worth it, one button. If a search found nothing, say what was
searched for and offer to clear it.

## Wide screens

`isWide`: landscape, 900 or wider, shortest side 600 or more. A tablet upright
and a phone sideways keep the phone layout (centred, at most 720).

- **Navigation on the right edge**, under the thumb: the page's actions at the
  top, pages at the bottom, nothing between. It is quiet, so colour stays with
  the content.
- **Two panes, 32 apart, starting level.** 5:4 where the left leads, 4:5 where
  the left is only a list. Use both sides; a page that cannot fill the second
  pane shows its summary or its next step there.
- Icon and word under it, 68 square. A word too long for that stands alone,
  turned to read from bottom to top, 56 by 112.
- Do not add a third pane, a drawer or a top bar.
- Check 1024 x 768 as well as 1280 x 800, and with More open.

On a desktop the same layout works. Add hover (a step up the surface scale) and
visible keyboard focus.

## A website in this look

- A sticky bar of the page's own colour: name on the left, links as connected
  pieces in the middle, a sun | moon pair and one filled button on the right. On
  a phone, the links move to the floating bar.
- The first screen shows the product working, not a picture of it: a timer that
  runs, rows that tick, colours that change the page.
- Sections alternate between a group (features as connected tiles, facts as a
  row of pieces) and one tinted lead card of 32 radius. Space, not lines, parts
  them: 72 above and below.
- Choose on the left, see it on the right, for features and screenshots.
- Both themes, chosen by the system until the person picks, and remembered.
- Headings up to 18 characters a line, text up to 60.
- Legal pages use the same groups: contents on top, a card a clause.
