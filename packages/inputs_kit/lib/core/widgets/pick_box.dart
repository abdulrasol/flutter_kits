import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';
import 'responsive_builder.dart';

/// One box of [InputDateField] / other field widgets: type into it or pick
/// from a list — a menu under the box on desktop and tablet, a bottom sheet on
/// phones.
class InputPickBox extends StatelessWidget {
  final Key boxKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool hasError;

  /// The values to list for what's typed so far.
  final Iterable<int> Function(String query) options;
  final String Function(int value) label;
  final int? Function() selected;
  final TextInputType keyboardType;
  final int? maxLength;

  /// The text changed, by typing or picking.
  final VoidCallback onChanged;

  /// Moves on to the next box; null for the last one.
  final VoidCallback? onNext;

  const InputPickBox({
    super.key,
    required this.boxKey,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.hasError,
    required this.options,
    required this.label,
    required this.selected,
    required this.onChanged,
    this.onNext,
    this.keyboardType = TextInputType.number,
    this.maxLength,
  });

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        var query = '';
        return StatefulBuilder(
          builder: (context, setSheet) {
            final shown = options(query).toList();
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: TextField(
                        keyboardType: keyboardType,
                        decoration: InputDecoration(labelText: hint),
                        onChanged: (v) => setSheet(() => query = v),
                        onSubmitted: (_) {
                          if (shown.isNotEmpty) {
                            Navigator.of(context).pop(shown.first);
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, i) => ListTile(
                          title: Text(
                            label(shown[i]),
                            textAlign: TextAlign.center,
                          ),
                          selected: shown[i] == selected(),
                          onTap: () => Navigator.of(context).pop(shown[i]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (picked == null || !context.mounted) return;
    controller.text = label(picked);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isMobile = ResponsiveBuilder.isMobile(context);

    Widget field(
      TextEditingController controller,
      FocusNode focusNode, [
      VoidCallback? onSubmitted,
    ]) =>
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: AppRadius.pillAll,
            border: Border.all(
              color: hasError
                  ? cs.error
                  : focusNode.hasFocus
                      ? cs.primary.withValues(alpha: 0.3)
                      : Colors.transparent,
            ),
          ),
          child: TextField(
            key: boxKey,
            controller: controller,
            focusNode: focusNode,
            readOnly: isMobile,
            onTap: () {
              if (isMobile) {
                _openSheet(context);
              } else {
                controller.selection = TextSelection(
                  baseOffset: 0,
                  extentOffset: controller.text.length,
                );
              }
            },
            keyboardType: keyboardType,
            textInputAction:
                onNext == null ? TextInputAction.done : TextInputAction.next,
            inputFormatters: [
              if (maxLength != null)
                LengthLimitingTextInputFormatter(maxLength),
            ],
            style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              suffixIcon: Icon(
                Icons.arrow_drop_down,
                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              suffixIconConstraints: const BoxConstraints(),
            ),
            onChanged: (_) => onChanged(),
            onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
          ),
        );

    if (isMobile) return field(controller, focusNode);

    return RawAutocomplete<int>(
      textEditingController: controller,
      focusNode: focusNode,
      optionsBuilder: (value) => options(value.text),
      displayStringForOption: (v) => label(v),
      onSelected: (_) {
        onChanged();
        onNext?.call();
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          field(controller, focusNode, onSubmitted),
      optionsViewBuilder: (context, onSelected, shown) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          elevation: 4,
          color: cs.surfaceContainerHigh,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 200),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final option = shown.elementAt(i);
                final highlighted =
                    AutocompleteHighlightedOption.of(context) == i;
                if (highlighted) {
                  // Keep the arrow-key position on screen.
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) {
                      Scrollable.ensureVisible(context, alignment: 0.5);
                    }
                  });
                }
                return InkWell(
                  canRequestFocus: false,
                  onTap: () => onSelected(option),
                  child: Container(
                    color:
                        highlighted ? cs.primary.withValues(alpha: 0.12) : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Text(label(option), style: tt.bodyMedium),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
