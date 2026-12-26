import 'package:caliva/l10n/app_localizations.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('built-in Tamil labels respect user edits and seed plan items', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ta'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final l10n = ctx.l10n;

    // Built-in seed content is translated while it is unchanged.
    final pongal = CulturalRepository.seedEntries.firstWhere(
      (e) => e.id == 'pongal',
    );
    expect(l10n.localizeEntryName('pongal', pongal.name), 'பொங்கல்');
    expect(
      l10n.localizeEntryRegion('pongal', pongal.region),
      isNot(pongal.region),
    );
    expect(
      l10n.localizeEntryDescription('pongal', pongal.description),
      isNot(pongal.description),
    );

    // User-edited content must be shown as edited, not replaced by the
    // built-in translation.
    expect(l10n.localizeEntryName('pongal', 'Thai Pongal'), 'Thai Pongal');
    expect(
      l10n.localizeEntryDescription('pongal', 'My edited description'),
      'My edited description',
    );
    expect(
      l10n.localizeEntrySignificance('pongal', 'My edited significance'),
      'My edited significance',
    );

    // First-launch sample plan items round-trip between Tamil display text
    // and the neutral English stored value.
    const seedTaTitle = 'கலாச்சார பாரம்பரிய கண்காட்சியைப் பார்வையிடுங்கள்';
    const seedEnTitle = 'Visit the cultural heritage exhibition';
    expect(l10n.localizePlanTitle('seed-visit', seedEnTitle), seedTaTitle);
    expect(l10n.normalizePlanTitle('seed-visit', seedTaTitle), seedEnTitle);
    // Edited sample text is preserved in both directions.
    expect(
      l10n.localizePlanTitle('seed-visit', 'My custom title'),
      'My custom title',
    );
    expect(
      l10n.normalizePlanTitle('seed-visit', 'My custom title'),
      'My custom title',
    );
  });
}
