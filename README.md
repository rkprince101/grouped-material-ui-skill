# Grouped Material UI

**A skill that teaches Claude to design apps that look designed.** It is an
opinionated take on Material 3 Expressive, taken from a real, shipped app:
[Hushroom](https://focusfuse.co.in/hushroom/) by
[Focusfuse](https://focusfuse.co.in).

![Four screens of a plant-care app built with the kit, in green, blue, rust and purple](images/one-kit-four-hues.jpg)

*A made-up plant-care app. Same code, four hues: one number changes everything.*

## Why

Ask an AI for an app screen and you usually get the same one: a stack of equal
cards, grey outlines, a purple button, a "Success!" message. Nothing is wrong
with it, and nobody remembers it.

This skill gives Claude a point of view instead: a small set of rules that hold
together, working code to start from, and a way to look at its own screens before
it shows them to you.

![A group has corners of 24 outside, 6 where pieces meet, and gaps of 2. A chosen piece changes shape](images/the-rule.svg)

## Where it comes from

[![Hushroom: calm focus, habits and notes](images/hushroom-banner.webp)](https://focusfuse.co.in/hushroom/)

Hushroom is a focus timer, habit tracker, todo list, journal and money log in one
calm app. This is its design, with the app taken out.

![Hushroom on a phone: the focus timer, habits, the day on one page, insights, and the dark theme](images/hushroom-phone.webp)

![Hushroom on a tablet: the day beside its insights, and sounds beside the timer](images/hushroom-tablet.webp)

- **See it in use:** [Hushroom on Google Play](https://play.google.com/store/apps/details?id=com.focufuse.focusage), also for Windows at [focusfuse.co.in/hushroom](https://focusfuse.co.in/hushroom/)
- **See it on the web:** [focusfuse.co.in](https://focusfuse.co.in) uses the same look, with a light and dark switch

## Install

### Claude Code

```
/plugin marketplace add rkprince101/grouped-material-ui-skill
/plugin install grouped-material-ui@focusfuse
```

Or copy the folder by hand, for every project:

```bash
git clone https://github.com/rkprince101/grouped-material-ui-skill
cp -r grouped-material-ui-skill/skills/grouped-material-ui ~/.claude/skills/
```

On Windows, in PowerShell:

```powershell
git clone https://github.com/rkprince101/grouped-material-ui-skill
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse grouped-material-ui-skill\skills\grouped-material-ui "$HOME\.claude\skills\"
```

For one project only, copy it to `.claude/skills/` inside that project.

### Claude apps

Download [`dist/grouped-material-ui.skill`](dist/grouped-material-ui.skill) and
upload it where you manage your skills. Skills need to be available on your plan.

## Use it

Just ask. Claude picks the skill up by itself:

> Build me a Flutter app for tracking my plants. Make it feel calm.

> This settings page looks basic. Redesign it.

> Make a landing page for my app in the same style, with a dark mode.

> Our tablet layout is a phone column in the middle of the screen. Fix it.

Or call it by name with `/grouped-material-ui` (installed as a plugin, it is
`/grouped-material-ui:grouped-material-ui`).

## What is inside

| | |
| --- | --- |
| [`SKILL.md`](skills/grouped-material-ui/SKILL.md) | The seven moves, a five-step workflow, a checklist, and what gets sent back in review |
| [`references/`](skills/grouped-material-ui/references) | Tokens, components, page layouts, voice, and other platforms |
| [`assets/flutter/`](skills/grouped-material-ui/assets/flutter) | A starter kit with no packages, an example app, and a test that draws your screens to PNG |
| [`assets/web/`](skills/grouped-material-ui/assets/web) | The same look in one CSS and one JS file, no build |
| [`scripts/palette.py`](skills/grouped-material-ui/scripts/palette.py) | A light and dark palette from any hue, checked for contrast |

### The seven moves

1. Groups instead of cards and dividers
2. A chosen piece changes shape
3. One hue makes every colour
4. One typeface, two weights
5. Navigation floats, and the page's actions dock on it
6. Progress is a wave, finishing is a cookie
7. Plain, kind words

![The tablet layout: a list on the left, the chosen plant on the right, navigation on the right edge](images/tablet.jpg)

*On a tablet both halves work, and the navigation stands under your thumb.*

## Without Claude

The kits are ordinary code, and you can use them on their own.

**Flutter:** copy `assets/flutter/ui/` to `lib/ui/` and `assets/fonts/` to
`fonts/`, then declare the font in `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Lexend
      fonts:
        - asset: fonts/Lexend-Regular.ttf
        - asset: fonts/Lexend-SemiBold.ttf
          weight: 600
```

```dart
import 'ui/ui.dart';

MaterialApp(
  theme: buildTheme(hue: 215, brightness: Brightness.light),
  darkTheme: buildTheme(hue: 215, brightness: Brightness.dark),
);
```

**Web:** open [`assets/web/example.html`](skills/grouped-material-ui/assets/web/example.html)
in a browser. Everything it uses is in `ui.css` and `ui.js`.

**Palette:** Python 3, nothing to install:

```bash
python skills/grouped-material-ui/scripts/palette.py "#1F6FEB"
python skills/grouped-material-ui/scripts/palette.py 215 --as css     # or kotlin, json
```

## How far it is tested

- **Flutter:** built and rendered on Flutter 3.44, in light and dark, on phone and
  tablet sizes, at up to 200% text.
- **Web:** rendered in Chrome, in light and dark, at desktop and phone widths.
- **Palette:** text contrast checked for a hue every 5 degrees, light and dark.
- **Jetpack Compose:** a starting point only. It has not been compiled.

Found something off? Open an issue with a screenshot; the picture is usually the
whole bug report.

## Make it yours

The rules are for everyone. The identity is not: change the hue, the icons, the
hero of your main page, and give your empty pages a character of your own.

## Licence

- Code and text: [MIT](LICENSE). Use it in anything, commercial work included.
- Lexend, in `assets/fonts/`: [SIL Open Font License 1.1](skills/grouped-material-ui/assets/fonts/OFL.txt),
  copyright 2019 The Lexend Project Authors.
- The names Hushroom and Focusfuse, Hushroom's mushroom, and the Hushroom
  pictures on this page are not covered by the licence. Please do not use them
  as your own.

Material Design is Google's. This project is not affiliated with Google or
Anthropic.

---

Made by [Focusfuse](https://focusfuse.co.in). If it helped you, have a look at
[Hushroom](https://focusfuse.co.in/hushroom/): it is where all of this lives.
