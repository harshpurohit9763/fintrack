import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/settings_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final platform = Get.find<SettingsController>().platform;
    return AppPage(title: AppStrings.aboutApp, children: [
      Glass(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(AppStrings.app, style: context.t.title),
          FutureBuilder(
              future: platform.version(),
              builder: (_, v) =>
                  Text(AppStrings.versionLine(v.data ?? ''), style: context.t.caption)),
          const SizedBox(height: AppDimens.xs),
          Text(AppStrings.offline, style: context.t.body),
        ]),
      ),
      const SizedBox(height: AppDimens.lg),
      Neu(
        child: Column(children: [
          ListRow(
              icon: Icons.privacy_tip_rounded,
              title: AppStrings.privacyPolicy,
              onTap: () => Get.to(() => const PrivacyPage())),
          ListRow(
              icon: Icons.description_rounded,
              title: AppStrings.licences,
              onTap: () => Get.to(() => const LicencesPage())),
          if (AppConstants.supportEmail.isNotEmpty)
            ListRow(
                icon: Icons.mail_rounded,
                title: AppStrings.contact,
                subtitle: AppConstants.supportEmail,
                onTap: () async {
                  if (!await platform.email(AppConstants.supportEmail, AppStrings.app, '')) {
                    AppOverlay.toast(AppStrings.noMailApp, tone: ToastTone.bad);
                  }
                }),
        ]),
      ),
    ]);
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(title: AppStrings.privacyPolicy, children: [
        for (final (title, body) in AppStrings.privacySections) ...[
          Text(title, style: context.t.strong),
          const SizedBox(height: AppDimens.xxs),
          Text(body, style: context.t.body.copyWith(color: context.c.inkSoft)),
          const SizedBox(height: AppDimens.lg),
        ],
      ]);
}

class LicencesPage extends StatefulWidget {
  const LicencesPage({super.key});
  @override
  State<LicencesPage> createState() => _LicencesPageState();
}

class _LicencesPageState extends State<LicencesPage> {
  late final _all = _load();

  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final out = <String, List<LicenseEntry>>{};
    await for (final l in LicenseRegistry.licenses) {
      for (final p in l.packages) {
        (out[p] ??= []).add(l);
      }
    }
    return Map.fromEntries(out.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase())));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: _all,
      builder: (context, s) => AppPage(title: AppStrings.licences, children: [
            for (final e in (s.data ?? const <String, List<LicenseEntry>>{}).entries)
              ListRow(
                  icon: Icons.description_rounded,
                  title: e.key,
                  onTap: () => AppOverlay.sheet(
                      title: e.key,
                      child: Text(
                          e.value
                              .expand((l) => l.paragraphs)
                              .map((p) => p.text)
                              .join('\n\n'),
                          style: context.t.caption))),
          ]));
}
