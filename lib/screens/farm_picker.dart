import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// A tap-only field. Search filters the sheet but can never submit a custom value.
class FarmPicker<T> extends StatelessWidget {
  const FarmPicker({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.decoration,
  });
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final InputDecoration decoration;

  @override
  Widget build(BuildContext context) {
    final current = items.firstWhere((e) => e.value == value);
    final l = AppLocalizations.of(context)!;
    final title = decoration.labelText ?? l.selectLanguage;
    Future<void> open() async {
      String query = '';
      final picked = await showModalBottomSheet<T>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          backgroundColor: const Color(0xfff5f9f3),
          sheetAnimationStyle: AnimationStyle(
              duration: const Duration(milliseconds: 320),
              reverseDuration: const Duration(milliseconds: 220)),
          builder: (sheet) => StatefulBuilder(builder: (context, update) {
                final entries = items
                    .where((e) =>
                        ('${e.child is Text ? (e.child as Text).data : ""} ${e.value}')
                            .toLowerCase()
                            .contains(query))
                    .toList();
                return Padding(
                    padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom),
                    child: SafeArea(
                        child: ConstrainedBox(
                            constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.sizeOf(context).height * .72),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          20, 0, 20, 12),
                                      child: Text(title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge)),
                                  if (items.length > 10)
                                    Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            16, 0, 16, 10),
                                        child: TextField(
                                            decoration: InputDecoration(
                                                prefixIcon:
                                                    const Icon(Icons.search),
                                                hintText: l.filterOptions),
                                            onChanged: (v) => update(() =>
                                                query =
                                                    v.trim().toLowerCase()))),
                                  if (entries.isEmpty)
                                    Padding(
                                        padding: const EdgeInsets.all(18),
                                        child: Text(l.noOptions)),
                                  Flexible(
                                      child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: entries.length,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          itemBuilder: (_, i) {
                                            final e = entries[i];
                                            final chosen = e.value == value;
                                            return Material(
                                                color: chosen
                                                    ? const Color(0xffdcefdc)
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                child: ListTile(
                                                    title: e.child,
                                                    selected: chosen,
                                                    selectedColor:
                                                        const Color(0xff135532),
                                                    trailing: chosen
                                                        ? const Icon(
                                                            Icons.check_circle)
                                                        : null,
                                                    onTap: () => Navigator.pop(
                                                        sheet, e.value)));
                                          }))
                                ]))));
              }));
      if (context.mounted && picked != null) onChanged?.call(picked);
    }

    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Semantics(
            button: true,
            child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onChanged == null ? null : open,
                child: InputDecorator(
                    decoration: decoration.copyWith(
                        enabled: onChanged != null,
                        filled: true,
                        fillColor: const Color(0xfff2f7ef),
                        suffixIcon: const Icon(Icons.expand_more,
                            color: Color(0xff235c39)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14))),
                    child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Align(
                            key: ValueKey(value),
                            alignment: AlignmentDirectional.centerStart,
                            child: current.child))))));
  }
}
