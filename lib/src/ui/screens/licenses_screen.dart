import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/common.dart';

class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key, required this.versionLabel});

  final String versionLabel;

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late final _packages = _loadPackages();

  Future<List<MapEntry<String, List<LicenseEntry>>>> _loadPackages() async {
    final packages = <String, List<LicenseEntry>>{};
    await for (final license in LicenseRegistry.licenses) {
      for (final package in license.packages.toSet()) {
        (packages[package] ??= []).add(license);
      }
    }
    if (packages.isEmpty) return [];
    final entries = packages.entries.skip(1).toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
    return [packages.entries.first, ...entries];
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: subPageAppBar(context, title: '许可'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: FutureBuilder<List<MapEntry<String, List<LicenseEntry>>>>(
            future: _packages,
            builder: (context, snapshot) {
              final packages = snapshot.data ?? const [];
              return ListView.builder(
                padding: pagePadding,
                itemCount: snapshot.hasData ? packages.length + 1 : 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          Text('物语 Assetly', style: textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (widget.versionLabel.isNotEmpty)
                                widget.versionLabel,
                              'MIT License · Local-First',
                            ].join(' · '),
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Powered by Flutter',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return Center(
                      child: snapshot.hasError
                          ? const Text('无法加载许可')
                          : const Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                    );
                  }
                  final package = packages[index - 1];
                  return ListTile(
                    minTileHeight: 48,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(
                      package.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      localizations.licensesPackageDetailText(
                        package.value.length,
                      ),
                      maxLines: 1,
                      textAlign: TextAlign.end,
                      style: textTheme.bodySmall,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _LicenseDetails(
                          package: package.key,
                          licenses: package.value,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LicenseDetails extends StatelessWidget {
  const _LicenseDetails({required this.package, required this.licenses});

  final String package;
  final List<LicenseEntry> licenses;

  @override
  Widget build(BuildContext context) {
    final count = MaterialLocalizations.of(
      context,
    ).licensesPackageDetailText(licenses.length);
    return Scaffold(
      appBar: subPageAppBar(context, title: package),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SelectionArea(
            child: ListView.separated(
              padding: pagePadding,
              itemCount: licenses.length + 1,
              separatorBuilder: (_, index) => index == 0
                  ? const SizedBox(height: 8)
                  : const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Hairline(),
                    ),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Text(
                    count,
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final paragraph in licenses[index - 1].paragraphs)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start:
                              paragraph.indent ==
                                  LicenseParagraph.centeredIndent
                              ? 0
                              : paragraph.indent.clamp(0, 4) * 8.0,
                          bottom: 8,
                        ),
                        child: Text(
                          paragraph.text,
                          textAlign:
                              paragraph.indent ==
                                  LicenseParagraph.centeredIndent
                              ? TextAlign.center
                              : TextAlign.start,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
