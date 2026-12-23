# Platforms

Contents: web, Jetpack Compose, Android home-screen widgets, notifications,
iOS and others.

## Web

`ui.css` has the tokens and parts, `ui.js` the behaviour: theme (`data-set-theme`
buttons, remembered), the ring, the tick, the bar that slides away and
`ui.snack(message, { undo })`. No dependencies, no build.

- Set the accent with `--h` on `:root`, or `data-accent` for one of the presets.
  For any other hue paste the output of `palette.py <hue> --as css`: some hues
  need more than the number changed.
- State is in ARIA, and the CSS follows it: `aria-pressed`, `aria-selected`,
  `aria-current`. Set those and the shape and colour come by themselves.
- Put `ui.js` in the head without `defer`, so the theme is set before the first
  paint.
- With Tailwind or a component library, keep the custom properties and map them
  to its colours; write `.group` and `.pieces` as they are, since utilities
  cannot say "round only at the ends" well.
- Host Lexend yourself in production. `Material Symbols Rounded` shows its icon
  names as words until it loads: `.icon` clips them to one icon's width.

## Jetpack Compose

Not compiled as part of this skill: treat it as a starting point and build it.
`palette.py <hue> --as kotlin` gives the two colour schemes.

```kotlin
val Outer = 24.dp
val Inner = 6.dp
val GroupGap = 2.dp

/** A corner is round only where no other piece touches it on either side. */
fun pieceShape(above: Boolean = false, below: Boolean = false, before: Boolean = false, after: Boolean = false) =
    RoundedCornerShape(
        topStart = if (above || before) Inner else Outer,
        topEnd = if (above || after) Inner else Outer,
        bottomStart = if (below || before) Inner else Outer,
        bottomEnd = if (below || after) Inner else Outer,
    )

@Composable
fun Piece(
    selected: Boolean, before: Boolean, after: Boolean,
    onClick: () -> Unit, modifier: Modifier = Modifier, content: @Composable () -> Unit,
) {
    val alone = !before && !after
    // At an end the chosen piece squares up; between others it rounds out.
    @Composable fun corner(touched: Boolean) = animateDpAsState(
        when {
            !selected || alone -> if (touched) Inner else Outer
            before && after -> Outer
            else -> Inner
        }, tween(250), label = "corner",
    ).value
    Surface(
        selected = selected, onClick = onClick, modifier = modifier.heightIn(min = 48.dp),
        shape = RoundedCornerShape(corner(before), corner(after), corner(after), corner(before)),
        color = if (selected) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceContainerHigh,
        content = content,
    )
}
```

Material 3 Expressive has its own wavy indicators and shapes
(`CircularWavyProgressIndicator`, `MaterialShapes.Cookie9Sided`); prefer those to
drawing them. Check in the current docs whether they are still experimental.

## Android home-screen widgets

A widget can use neither the app's font nor these shapes through RemoteViews, so
**draw the whole widget as one bitmap** with Canvas (Lexend from
`Typeface.createFromAsset`) and lay transparent, labelled click zones over it.

- No plate behind: the pieces float on the wallpaper, 2 apart, 26 outside. In
  dark the cards are a step lighter than in the app, or they vanish on a dark
  wallpaper.
- Android 12 and later: draw light and dark, and set both with
  `RemoteViews.setIcon(id, "setImageIcon", light, dark)`. Draw for each size in
  `OPTION_APPWIDGET_SIZES`.
- All bitmaps of an update share a limit (about 1.5 screens of pixels). Lower the
  scale to fit; do not guess.
- A running clock is a `Chronometer` laid over the picture, not a redraw a
  second.
- Smaller sizes say less, they do not shrink: a list drops its header, a day
  becomes one ring.
- Ticks work without opening the app: record the tick natively, draw it at once,
  and let the app take it in when it next runs, on the day it was made.
- Send a week of data ahead, so the widget is right the next morning.
- In a list, keep the order while everything fits. A row that jumps after a tick
  makes the next tap hit the wrong thing.

## Notifications and system surfaces

One notification for one running thing, drawn from the same accent, with the
chronometer counting by itself and at most two actions named like the app's
buttons. On Android 16 use a Live Update for something with an end.

## iOS and others

The grammar carries over: groups, chosen shapes, one hue, the words. Respect the
platform where people expect it: the back swipe, system share and date sheets on
iOS, menus and shortcuts on desktop. Use continuous corners on iOS if they are
available.
