// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

String _formatIsoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.capitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool enabled;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final bool readOnly;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      enabled: enabled,
      textCapitalization: capitalization,
      inputFormatters: inputFormatters,
      autofocus: autofocus,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        suffixIcon: suffixIcon,
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    required this.label,
    this.validator,
    this.prefixIcon,
  });

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final void Function(T?)? onChanged;
  final String label;
  final String? Function(T?)? validator;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final T? selected =
        value != null && items.any((item) => item.value == value)
        ? value
        : null;

    return DropdownButtonFormField<T>(
      items: items,
      initialValue: selected,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon,
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    this.controller,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.onPicked,
    this.validator,
    this.format = _formatIsoDate,
  });

  final String label;
  final TextEditingController? controller;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final void Function(DateTime)? onPicked;
  final String? Function(String?)? validator;
  final String Function(DateTime) format;

  @override
  Widget build(BuildContext context) {
    return _DateField(
      label: label,
      externalController: controller,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      onPicked: onPicked,
      validator: validator,
      format: format,
    );
  }
}

class _DateField extends StatefulWidget {
  const _DateField({
    required this.label,
    this.externalController,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.onPicked,
    this.validator,
    required this.format,
  });

  final String label;
  final TextEditingController? externalController;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final void Function(DateTime)? onPicked;
  final String? Function(String?)? validator;
  final String Function(DateTime) format;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  late final DateTime _firstDate;
  late final DateTime _lastDate;
  DateTime? _picked;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.externalController == null;
    _controller =
        widget.externalController ??
        TextEditingController(
          text: widget.initialDate == null
              ? ''
              : widget.format(widget.initialDate!),
        );
    final now = DateTime.now();
    _firstDate =
        widget.firstDate ?? DateTime(now.year - 10, now.month, now.day);
    _lastDate = widget.lastDate ?? DateTime(now.year + 10, now.month, now.day);
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    var initial = _picked ?? widget.initialDate ?? now;
    if (initial.isBefore(_firstDate)) initial = _firstDate;
    if (initial.isAfter(_lastDate)) initial = _lastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _firstDate,
      lastDate: _lastDate,
    );
    if (!mounted || picked == null) return;

    setState(() {
      _picked = picked;
      _controller.text = widget.format(picked);
    });
    widget.onPicked?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: _controller,
      prefixIcon: Icons.calendar_today_outlined,
      readOnly: true,
      onTap: _pickDate,
      validator: widget.validator,
    );
  }
}
