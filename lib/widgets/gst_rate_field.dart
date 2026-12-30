import 'package:flutter/material.dart';

class GstRateField extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final bool isDense;
  final String labelText;

  static const List<double> presetRates = [0.0, 5.0, 12.0, 18.0, 28.0];

  const GstRateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.isDense = false,
    this.labelText = 'GST %',
  });

  @override
  State<GstRateField> createState() => _GstRateFieldState();
}

class _GstRateFieldState extends State<GstRateField> {
  late final TextEditingController _ctrl;

  String _formatRate(double rate) {
    return rate % 1 == 0 ? rate.toInt().toString() : rate.toString();
  }

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _formatRate(widget.value));
  }

  @override
  void didUpdateWidget(covariant GstRateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentParsed = double.tryParse(_ctrl.text.trim());
    if (widget.value != oldWidget.value && currentParsed != widget.value) {
      _ctrl.text = _formatRate(widget.value);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: widget.labelText,
        suffixText: '%',
        border: const OutlineInputBorder(),
        isDense: widget.isDense,
        contentPadding: widget.isDense
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 28,
          minHeight: 28,
        ),
        suffixIcon: PopupMenuButton<double>(
          tooltip: 'Select preset GST %',
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          onSelected: (rate) {
            _ctrl.text = _formatRate(rate);
            _ctrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _ctrl.text.length),
            );
            widget.onChanged(rate);
          },
          itemBuilder: (context) => GstRateField.presetRates.map((rate) {
            return PopupMenuItem<double>(
              value: rate,
              child: Text('${_formatRate(rate)}% GST'),
            );
          }).toList(),
        ),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Required';
        final parsed = double.tryParse(v.trim());
        if (parsed == null || parsed < 0 || parsed > 100) {
          return '0-100';
        }
        return null;
      },
      onChanged: (v) {
        final parsed = double.tryParse(v.trim());
        if (parsed != null && parsed >= 0 && parsed <= 100) {
          widget.onChanged(parsed);
        }
      },
    );
  }
}
