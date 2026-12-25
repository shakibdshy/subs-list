import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/currency.dart';

Future<String?> showCurrencyPicker(
  BuildContext context, {
  required String selectedCode,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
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
    final currencies = CurrencyCatalog.search(_query);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('currency-search-field'),
                      controller: _searchController,
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        labelText: 'Search currencies',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close currency picker',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      semanticLabel: 'Close currency picker',
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: currencies.isEmpty
                  ? const Center(child: Text('No currencies found.'))
                  : ListView.builder(
                      itemCount: currencies.length,
                      itemBuilder: (context, index) {
                        final currency = currencies[index];
                        final isSelected =
                            currency.code == widget.selectedCode;

                        return ListTile(
                          key: Key('currency-option-${currency.code}'),
                          title: Text(currency.displayLabel),
                          subtitle: Text(currency.symbol),
                          trailing: isSelected
                              ? const Icon(Icons.check)
                              : null,
                          onTap: () =>
                              Navigator.of(context).pop(currency.code),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
