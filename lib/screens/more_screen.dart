import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../theme.dart';
import 'bible_help_screen.dart';
import 'icon_viewer.dart';

class MoreScreen extends StatelessWidget {
  final CalendarData data;
  const MoreScreen({super.key, required this.data});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  String _digits(String s) => s.replaceAll(RegExp(r'[^0-9+]'), '');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final credits = data.credits;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          GestureDetector(
            onTap: () => showIcon(context, 'assets/icons/cover.jpg', data.theme),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('assets/icons/cover.jpg'),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Text(data.title,
                    textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(data.theme,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontStyle: FontStyle.italic, color: churchRed)),
              ],
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book, color: churchRed),
              title: const Text('Emergency Phone Numbers'),
              subtitle: const Text('Bible verses for every need'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => BibleHelpScreen(data: data))),
            ),
          ),
          const _Header('The Apostles of the Year'),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: data.saints.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final s = data.saints[i];
                return GestureDetector(
                  onTap: () => showIcon(context, s.image, s.name),
                  child: SizedBox(
                    width: 92,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(s.image,
                              width: 92, height: 110, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 4),
                        Text(monthNames[s.month - 1],
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const _Header('Archdioceses'),
          for (final d in data.dioceses)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(d.bishop,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, color: churchRed)),
                    Text(d.role),
                    const SizedBox(height: 6),
                    _Action(Icons.place, d.address,
                        () => _open('https://maps.google.com/?q=${Uri.encodeComponent(d.address)}')),
                    _Action(Icons.call, 'Tel: ${d.tel}', () => _open('tel:${_digits(d.tel)}')),
                    _Action(Icons.print, 'Fax: ${d.fax}', null),
                    _Action(Icons.email, d.email, () => _open('mailto:${d.email}')),
                    _Action(Icons.language, d.web, () => _open('https://${d.web}')),
                  ],
                ),
              ),
            ),
          _Header('Looking ahead to ${data.nextYear}'),
          Card(
            child: Column(
              children: [
                for (final e in data.nextYearDates)
                  ListTile(
                    dense: true,
                    title: Text(e.value),
                    trailing: Text(e.key,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
          const _Header('Credits'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.brush),
                  title: Text(credits['design'] as String),
                  subtitle: const Text('For suggestions, please get in touch'),
                ),
                _Action(Icons.call, credits['tel'] as String,
                    () => _open('tel:${_digits(credits['tel'] as String)}')),
                _Action(Icons.email, credits['email'] as String,
                    () => _open('mailto:${credits['email']}')),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('© ${credits['copyright']}',
                      style: theme.textTheme.bodySmall),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  const _Action(this.icon, this.text, this.onTap);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Icon(icon, size: 18, color: onTap == null ? Colors.grey : churchRed),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
        child: Text(text.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                letterSpacing: 1.2, color: Theme.of(context).colorScheme.primary)),
      );
}
