import 'package:flutter/material.dart';

/// Pinned codes first in stored order, then the rest of [options] in their
/// original order. Pinned codes missing from [options] are kept.
List<String> orderWithPinned(List<String> options, List<String> pinned) {
  final ordered = <String>[];
  final seen = <String>{};
  for (final code in pinned) {
    if (seen.add(code)) ordered.add(code);
  }
  for (final option in options) {
    if (seen.add(option)) ordered.add(option);
  }
  return ordered;
}

/// Bottom sheet to pick one of [options]; scrollable so long lists (e.g. all
/// ~166 forex currency codes) fit. When [onTogglePinned] is given, rows get a
/// pin button and [pinned] options stay at the top of the list.
Future<void> showOptionSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? selected,
  required Future<void> Function(String) onSelected,
  List<String> pinned = const [],
  Future<void> Function(String)? onTogglePinned,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      return _OptionSheet(
        title: title,
        options: options,
        selected: selected,
        pinned: pinned,
        onSelected: onSelected,
        onTogglePinned: onTogglePinned,
      );
    },
  );
}

class _OptionSheet extends StatefulWidget {
  final String title;
  final List<String> options;
  final String? selected;
  final List<String> pinned;
  final Future<void> Function(String) onSelected;
  final Future<void> Function(String)? onTogglePinned;

  const _OptionSheet({
    required this.title,
    required this.options,
    this.selected,
    required this.pinned,
    required this.onSelected,
    this.onTogglePinned,
  });

  @override
  State<_OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<_OptionSheet> {
  late List<String> _pinned = List<String>.from(widget.pinned);

  @override
  Widget build(BuildContext context) {
    final canPin = widget.onTogglePinned != null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: ListView(
                shrinkWrap: true,
                children: orderWithPinned(widget.options, _pinned).map(
                      (option) {
                    final isSelected = widget.selected == option;
                    Widget? trailing;
                    if (canPin || isSelected) {
                      trailing = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canPin)
                            IconButton(
                              icon: Icon(
                                _pinned.contains(option)
                                    ? Icons.push_pin
                                    : Icons.push_pin_outlined,
                              ),
                              tooltip: _pinned.contains(option)
                                  ? 'Unpin $option'
                                  : 'Pin $option',
                              onPressed: () => _togglePinned(option),
                            ),
                          if (isSelected) const Icon(Icons.check),
                        ],
                      );
                    }
                    return ListTile(
                      title: Text(option),
                      trailing: trailing,
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onSelected(option);
                      },
                    );
                  },
                    ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _togglePinned(String option) async {
    setState(() {
      if (_pinned.contains(option)) {
        _pinned.remove(option);
      } else {
        _pinned.add(option);
      }
    });
    await widget.onTogglePinned?.call(option);
  }
}
