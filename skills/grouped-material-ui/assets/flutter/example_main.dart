import 'package:flutter/material.dart';

import 'ui/ui.dart';

/// A plant-care app in the design: read it for how the parts go together.
void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({this.mode = ThemeMode.system, this.hue = 155, super.key});

  final ThemeMode mode;
  final double hue;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  late double hue = widget.hue;
  late ThemeMode mode = widget.mode;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sprig',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(hue: hue, brightness: Brightness.light),
    darkTheme: buildTheme(hue: hue, brightness: Brightness.dark),
    themeMode: mode,
    home: Home(
      hue: hue,
      mode: mode,
      onHue: (v) => setState(() => hue = v),
      onMode: (v) => setState(() => mode = v),
    ),
  );
}

class Plant {
  Plant(this.name, this.job, this.icon, this.hue, this.done);

  final String name;
  final String job;
  final IconData icon;
  final double hue;
  double done;
}

class Home extends StatefulWidget {
  const Home({
    required this.hue,
    required this.mode,
    required this.onHue,
    required this.onMode,
    super.key,
  });

  final double hue;
  final ThemeMode mode;
  final ValueChanged<double> onHue;
  final ValueChanged<ThemeMode> onMode;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int page = 0;
  int light = 0;
  int open = 1;

  final plants = [
    Plant('Monstera', 'Water, 300 ml', Icons.water_drop_rounded, 215, 1),
    Plant('Basil', 'Pick 6 leaves', Icons.eco_rounded, 95, .5),
    Plant('Snake plant', 'Turn to the light', Icons.wb_sunny_rounded, 38, 0),
    Plant('Orchid', 'Mist the roots', Icons.local_florist_rounded, 330, 0),
  ];

  void _tick(BuildContext context, Plant p) {
    final before = p.done;
    setState(() => p.done = before >= 1 ? 0 : 1);
    if (before < 1) {
      showSnack(
        context,
        '${p.name} looked after',
        icon: Icons.check_circle_rounded,
        onAction: () => setState(() => p.done = before),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
    index: page,
    onSelect: (i) => setState(() => page = i),
    pages: [
      ShellPage(
        label: 'Today',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        actions: [
          PageAction(
            label: 'Photo',
            icon: Icons.photo_camera_rounded,
            onTap: () {},
          ),
          PageAction(
            label: 'Add',
            icon: Icons.add_rounded,
            primary: true,
            onTap: () => _addPlant(context),
          ),
        ],
        builder: _today,
      ),
      ShellPage(
        label: 'Light',
        icon: Icons.light_mode_outlined,
        selectedIcon: Icons.light_mode_rounded,
        actions: [
          for (final (i, name) in ['Lamp', 'Sun'].indexed)
            PageAction(
              label: name,
              selected: light == i,
              onTap: () => setState(() => light = i),
            ),
        ],
        builder: _light,
      ),
      ShellPage(
        label: 'Plants',
        icon: Icons.yard_outlined,
        selectedIcon: Icons.yard_rounded,
        builder: _plants,
      ),
      ShellPage(
        label: 'Notes',
        icon: Icons.sticky_note_2_outlined,
        selectedIcon: Icons.sticky_note_2_rounded,
        builder: (context) => ListView(
          children: [
            const PageHeader(title: 'Notes'),
            EmptyState(
              icon: Icons.edit_note_rounded,
              title: 'No notes yet',
              message: 'Write down what a plant liked, and find it next spring.',
              action: FilledButton(
                onPressed: () {},
                child: const Text('Write a note'),
              ),
            ),
          ],
        ),
      ),
      ShellPage(
        label: 'Settings',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        builder: _settings,
      ),
    ],
  );

  /// Every page scrolls the same way: gutters of 16, and clear of the bar.
  Widget _page(BuildContext context, List<Widget> children, Widget header) =>
      ListView(
        padding: EdgeInsets.only(bottom: ShellInset.of(context)),
        children: [
          header,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      );

  Widget _today(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = plants.where((p) => p.done >= 1).length;
    final share = plants.fold(0.0, (s, p) => s + p.done) / plants.length;
    return _page(context, [
      TwoPane(
        lead: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Looked after', style: AppType.cardTitle),
                    ),
                    Text('${(share * 100).round()}%', style: AppType.title),
                  ],
                ),
                const SizedBox(height: Dimens.space12),
                ScoreBar(
                  parts: [
                    for (final p in plants)
                      (ItemColors.of(context, p.hue).solid, p.done),
                  ],
                ),
                const SizedBox(height: Dimens.space8),
                Text(
                  '$done done, ${plants.length - done} left',
                  style: AppType.supporting.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SectionLabel('Due today'),
          Group(
            children: [
              for (final p in plants)
                ItemRow(
                  hue: p.hue,
                  icon: p.icon,
                  title: p.name,
                  status: p.done >= 1
                      ? 'Done'
                      : p.done > 0
                      ? '${p.job}, half done'
                      : p.job,
                  progress: p.done,
                  onTick: () => _tick(context, p),
                ),
            ],
          ),
        ],
        support: [
          SectionLabel('This week', first: isWide(context)),
          Group(
            children: const [
              GroupRow(
                icon: Icons.water_drop_outlined,
                title: '1.8 litres of water',
                subtitle: 'About the same as last week',
              ),
              GroupRow(
                icon: Icons.thermostat_rounded,
                title: 'Cold night on Thursday',
                subtitle: 'Bring the basil in',
                chevron: true,
              ),
            ],
          ),
        ],
      ),
    ], const PageHeader(title: 'Today', subtitle: 'Tuesday, 22 December'));
  }

  Widget _light(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: Dimens.space24),
        Expanded(
          child: Center(
            child: WaveRing(
              value: .38,
              size: 288,
              label: 'Lamp',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('3:42', style: AppType.display.copyWith(fontSize: 64)),
                  Text(
                    'hours of light left',
                    style: AppType.supporting.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          width: 264,
          child: PieceRow(
            children: [
              (shape) => PieceButton(
                shape: shape,
                label: 'Start over',
                icon: Icons.refresh_rounded,
                iconOnly: true,
                minHeight: 72,
                onTap: () {},
              ),
              (shape) => PieceButton(
                shape: shape,
                label: 'Pause',
                icon: Icons.pause_rounded,
                iconOnly: true,
                minHeight: 72,
                color: scheme.primary,
                ink: scheme.onPrimary,
                onTap: () {},
              ),
              (shape) => PieceButton(
                shape: shape,
                label: 'Lamp settings',
                icon: Icons.tune_rounded,
                iconOnly: true,
                minHeight: 72,
                onTap: () {},
              ),
            ],
          ),
        ),
        SizedBox(height: ShellInset.of(context) + Dimens.space24),
      ],
    );
  }

  Widget _plants(BuildContext context) {
    final wide = isWide(context);
    final p = plants[open];
    final c = ItemColors.of(context, p.hue);
    return _page(
      context,
      [
        TwoPane(
          leadFlex: 4,
          supportFlex: 5,
          lead: [
            Group(
              children: [
                for (final (i, plant) in plants.indexed)
                  GroupRow(
                    leading: IconTile(
                      icon: plant.icon,
                      background: ItemColors.of(context, plant.hue).soft,
                      ink: ItemColors.of(context, plant.hue).ink,
                    ),
                    title: plant.name,
                    subtitle: plant.job,
                    selected: wide && i == open,
                    chevron: !wide,
                    onTap: () => setState(() => open = i),
                  ),
              ],
            ),
          ],
          support: [
            if (wide) ...[
              AppCard(
                color: c.mid,
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    IconTile(icon: p.icon, size: 64, background: c.solid, ink: c.on),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        p.name,
                        style: AppType.screenTitle.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SectionLabel('Care'),
              Group(
                children: const [
                  GroupRow(title: 'Water', value: 'Every 5 days', chevron: true),
                  GroupRow(title: 'Light', value: 'Bright', chevron: true),
                  GroupRow(title: 'Last repotted', value: 'May', chevron: true),
                ],
              ),
            ],
          ],
        ),
      ],
      PageHeader(
        title: 'Plants',
        actions: [
          HeaderAction(
            icon: Icons.search_rounded,
            tooltip: 'Search',
            onPressed: () {},
          ),
          HeaderAction(
            icon: Icons.add_rounded,
            tooltip: 'Add a plant',
            primary: true,
            onPressed: () => _addPlant(context),
          ),
        ],
      ),
    );
  }

  Widget _settings(BuildContext context) => _page(context, [
    const SectionLabel('Appearance', first: true),
    Group(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Theme', style: AppType.cardTitle),
              const SizedBox(height: 12),
              ChoiceGrid(
                options: const [
                  Choice(ThemeMode.system, 'System'),
                  Choice(ThemeMode.light, 'Light'),
                  Choice(ThemeMode.dark, 'Dark'),
                ],
                selected: widget.mode,
                onSelected: widget.onMode,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Colour', style: AppType.cardTitle),
              const SizedBox(height: 12),
              ChoiceGrid(
                columns: 3,
                options: const [
                  Choice(155.0, 'Green'),
                  Choice(215.0, 'Blue'),
                  Choice(12.0, 'Rust'),
                  Choice(275.0, 'Purple'),
                  Choice(192.0, 'Teal'),
                ],
                selected: widget.hue,
                onSelected: widget.onHue,
              ),
            ],
          ),
        ),
      ],
    ),
    const SectionLabel('Reminders'),
    Group(
      children: [
        GroupRow(
          title: 'Morning reminder',
          subtitle: 'What needs water today',
          trailing: Switch(value: true, onChanged: (_) {}),
        ),
        const GroupRow(title: 'Time', value: '08:00', chevron: true),
      ],
    ),
    const SizedBox(height: Dimens.space20),
    Group(
      children: [
        GroupRow(
          icon: Icons.delete_outline_rounded,
          title: 'Remove all plants',
          titleColor: Theme.of(context).colorScheme.error,
          onTap: () => confirm(
            context,
            icon: Icons.delete_rounded,
            title: 'Remove all plants?',
            message: 'Their notes and history go too. This cannot be undone.',
            action: 'Remove all',
            destructive: true,
          ),
        ),
      ],
    ),
  ], const PageHeader(title: 'Settings'));

  void _addPlant(BuildContext context) => showAppSheet<void>(
    context,
    title: 'New plant',
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Group(
          children: [
            GroupField(label: 'Name'),
            GroupField(label: 'Where it stands', hint: 'Kitchen window'),
          ],
        ),
        const SectionLabel('Water it'),
        ChoiceGrid(
          columns: 2,
          options: const [
            Choice(1, 'Every day'),
            Choice(3, 'Every 3 days'),
            Choice(7, 'Every week'),
            Choice(0, 'When dry'),
          ],
          selected: 7,
          onSelected: (_) {},
        ),
        const SizedBox(height: Dimens.space24),
        ButtonPair(
          secondary: 'Cancel',
          onSecondary: () => Navigator.pop(context),
          primary: 'Add plant',
          onPrimary: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
