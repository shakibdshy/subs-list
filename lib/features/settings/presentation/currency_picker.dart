import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/features/settings/domain/currency.dart';

Future<String?> showCurrencyPicker(
  BuildContext context, {
  required String selectedCode,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (context) => _CurrencyPickerSheet(selectedCode: selectedCode),
  );
}

class _CurrencyPickerSheet extends StatefulWidget {
  const _CurrencyPickerSheet({required this.selectedCode});

  final String selectedCode;

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final currencies = CurrencyCatalog.search(_query);
    final radius = BorderRadius.vertical(top: Radius.circular(24));

    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: p.cardShadow,
                blurRadius: 32,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: p.glassLowFill.withValues(alpha: 0.94),
                  borderRadius: radius,
                  border: Border.all(color: p.cardBorder),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: p.outlineVariant.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const Key('currency-search-field'),
                                controller: _searchController,
                                autofocus: true,
                                onChanged: (value) =>
                                    setState(() => _query = value),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(AppIcons.search),
                                  labelText: 'Search currencies',
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Close currency picker',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(AppIcons.close),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: currencies.isEmpty
                            ? Center(
                                child: Text(
                                  'No currencies found.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: p.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 16),
                                itemCount: currencies.length,
                                itemBuilder: (context, index) {
                                  final currency = currencies[index];
                                  final isSelected =
                                      currency.code == widget.selectedCode;

                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (index > 0)
                                        Divider(
                                          height: 1,
                                          thickness: 1,
                                          indent: 16,
                                          endIndent: 16,
                                          color: p.outlineVariant.withValues(
                                            alpha: 0.25,
                                          ),
                                        ),
                                      ListTile(
                                        key: Key(
                                          'currency-option-${currency.code}',
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                        minTileHeight: 56,
                                        title: Text(
                                          currency.displayLabel,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(color: p.onSurface),
                                        ),
                                        subtitle: Text(
                                          currency.symbol,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        trailing: isSelected
                                            ? Icon(
                                                AppIcons.check,
                                                color: p.primary,
                                              )
                                            : null,
                                        onTap: () =>
                                            Navigator.of(context)
                                                .pop(currency.code),
                                      ),
                                    ],
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
