import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';

/// Renders a field label with a red `*` whenever the label marks a required field.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final trimmed = label.trimRight();
    final hasStar = trimmed.endsWith('*');
    final baseText = hasStar
        ? trimmed.substring(0, trimmed.length - 1).trimRight()
        : label;

    return Text.rich(
      TextSpan(
        text: baseText,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        children: hasStar
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.overdue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ]
            : null,
      ),
    );
  }
}

/// Compact enterprise text/numeric input (40px height for single-line, 8px radius).
class LedgerTextField extends StatelessWidget {
  const LedgerTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.prefixIcon,
    this.prefixText,
    this.suffixText,
    this.suffixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.onChanged,
    this.isNumeric = false,
    this.isCurrency = false,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? prefixIcon;
  final String? prefixText;
  final String? suffixText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool isNumeric;
  final bool isCurrency;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, color: labelColor),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLines: maxLines,
          textCapitalization: textCapitalization,
          validator: validator,
          onChanged: onChanged,
          inputFormatters:
              inputFormatters ??
              (isCurrency ? const [IndianCurrencyInputFormatter()] : null),
          style: TextStyle(
            fontSize: 13,
            fontWeight: (isNumeric || isCurrency)
                ? FontWeight.w600
                : FontWeight.w500,
            fontFeatures: (isNumeric || isCurrency)
                ? const [FontFeature.tabularFigures()]
                : null,
          ),
          decoration: InputDecoration(
            isDense: true,
            constraints: maxLines == 1
                ? const BoxConstraints(minHeight: 40)
                : null,
            contentPadding: EdgeInsets.only(
              left: prefixIcon != null ? 0 : 10,
              right: 10,
              top: 10,
              bottom: 10,
            ),
            hintText: hint,
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 10, right: 6),
                    child: Icon(prefixIcon, size: 16),
                  )
                : null,
            prefixIconConstraints: prefixIcon != null
                ? const BoxConstraints(
                    minWidth: 32,
                    maxWidth: 32,
                    minHeight: 32,
                  )
                : null,
            prefixText: prefixText,
            suffixText: suffixText,
            suffixIcon: suffixIcon,
            suffixIconConstraints: suffixIcon != null
                ? const BoxConstraints(
                    minWidth: 36,
                    maxWidth: 36,
                    minHeight: 36,
                    maxHeight: 36,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Custom compact single-select dropdown (40px height, 8px radius) that opens
/// as a floating root-overlay menu on top of all UI with a built-in search bar.
class LedgerDropdown<T> extends StatefulWidget {
  const LedgerDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.itemLabel,
    required this.onChanged,
    this.itemSubtitle,
    this.itemLeading,
    this.hint = 'Select...',
    this.searchable = false,
    this.enabled = true,
    this.validator,
  });

  final String label;
  final List<T> items;
  final T? value;
  final String Function(T item) itemLabel;
  final String Function(T item)? itemSubtitle;
  final Widget Function(T item)? itemLeading;
  final ValueChanged<T?> onChanged;
  final String hint;
  final bool searchable;
  final bool enabled;
  final String? Function(T?)? validator;

  @override
  State<LedgerDropdown<T>> createState() => _LedgerDropdownState<T>();
}

class _LedgerDropdownState<T> extends State<LedgerDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  bool get _isOpen => _overlayEntry != null;

  @override
  void dispose() {
    _removeOverlay(notify: false);
    super.dispose();
  }

  void _toggleOverlay(FormFieldState<T> field) {
    if (!widget.enabled || widget.items.isEmpty) return;
    if (_isOpen) {
      _removeOverlay();
    } else {
      _showOverlay(field);
    }
  }

  void _removeOverlay({bool notify = true}) {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (notify && mounted) {
      setState(() {});
    }
  }

  void _showOverlay(FormFieldState<T> field) {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final menuBg = isDark ? AppColors.darkSurface : Colors.white;

    final entry = OverlayEntry(
      builder: (overlayContext) {
        final box = context.findRenderObject() as RenderBox?;
        final fieldSize = box?.size ?? renderBox.size;
        final fieldOffset = box?.localToGlobal(Offset.zero) ?? Offset.zero;
        final media = MediaQuery.of(overlayContext);
        final topSafe = media.padding.top + 8;
        final bottomSafe =
            (media.viewInsets.bottom > media.viewPadding.bottom
                ? media.viewInsets.bottom
                : media.viewPadding.bottom) +
            8;

        final availableBelow =
            (media.size.height -
                    bottomSafe -
                    (fieldOffset.dy + fieldSize.height) -
                    4)
                .clamp(0.0, double.infinity);
        final availableAbove = (fieldOffset.dy - topSafe - 4).clamp(
          0.0,
          double.infinity,
        );

        final openUpwards =
            availableBelow < 180 && availableAbove > availableBelow;
        final rawMaxHeight = openUpwards ? availableAbove : availableBelow;
        final maxMenuHeight = rawMaxHeight.clamp(0.0, 260.0);

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: openUpwards
                  ? Alignment.topLeft
                  : Alignment.bottomLeft,
              followerAnchor: openUpwards
                  ? Alignment.bottomLeft
                  : Alignment.topLeft,
              offset: Offset(0, openUpwards ? -4 : 4),
              child: Material(
                elevation: 0,
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: fieldSize.width,
                    minWidth: fieldSize.width,
                    maxHeight: maxMenuHeight,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: menuBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x240F172A),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _SearchableOverlayMenu<T>(
                        items: widget.items,
                        selectedValue: widget.value,
                        itemLabel: widget.itemLabel,
                        itemSubtitle: widget.itemSubtitle,
                        itemLeading: widget.itemLeading,
                        showSearch:
                            widget.searchable || widget.items.length > 5,
                        onSelect: (val) {
                          _removeOverlay();
                          field.didChange(val);
                          widget.onChanged(val);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context, rootOverlay: true).insert(entry);
    setState(() {
      _overlayEntry = entry;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final fillColor = isDark ? AppColors.darkSurface : Colors.white;
    final defaultBorder = isDark
        ? AppColors.darkBorder
        : const Color(0xFFCBD5E1);
    final activeColor = isDark
        ? AppColors.primaryDarkAccent
        : AppColors.primary;

    return FormField<T>(
      initialValue: widget.value,
      validator: widget.validator,
      builder: (field) {
        final current = widget.value;
        final hasError = field.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FieldLabel(label: widget.label, color: labelColor),
            const SizedBox(height: 5),
            CompositedTransformTarget(
              link: _layerLink,
              child: InkWell(
                onTap: widget.enabled ? () => _toggleOverlay(field) : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: widget.enabled
                        ? fillColor
                        : fillColor.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasError
                          ? AppColors.overdue
                          : (_isOpen ? activeColor : defaultBorder),
                      width: _isOpen ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (current != null && widget.itemLeading != null) ...[
                        widget.itemLeading!(current),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          current != null
                              ? widget.itemLabel(current)
                              : widget.hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: current != null ? 13 : 14,
                            fontWeight: current != null
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: current != null
                                ? null
                                : (isDark
                                      ? AppColors.darkTextSecondary.withValues(
                                          alpha: 0.72,
                                        )
                                      : AppColors.lightTextSecondary.withValues(
                                          alpha: 0.72,
                                        )),
                          ),
                        ),
                      ),
                      Icon(
                        _isOpen
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: widget.enabled
                            ? labelColor
                            : Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.overdue,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SearchableOverlayMenu<T> extends StatefulWidget {
  const _SearchableOverlayMenu({
    required this.items,
    required this.selectedValue,
    required this.itemLabel,
    this.itemSubtitle,
    this.itemLeading,
    required this.showSearch,
    required this.onSelect,
  });

  final List<T> items;
  final T? selectedValue;
  final String Function(T item) itemLabel;
  final String Function(T item)? itemSubtitle;
  final Widget Function(T item)? itemLeading;
  final bool showSearch;
  final ValueChanged<T> onSelect;

  @override
  State<_SearchableOverlayMenu<T>> createState() =>
      _SearchableOverlayMenuState<T>();
}

class _SearchableOverlayMenuState<T> extends State<_SearchableOverlayMenu<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? widget.items
        : widget.items
              .where(
                (e) =>
                    widget.itemLabel(e).toLowerCase().contains(normalized) ||
                    (widget.itemSubtitle
                            ?.call(e)
                            .toLowerCase()
                            .contains(normalized) ??
                        false),
              )
              .toList(growable: false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showSearch) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 34,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      color: isDark
                          ? AppColors.darkTextSecondary.withValues(alpha: 0.72)
                          : AppColors.lightTextSecondary.withValues(
                              alpha: 0.72,
                            ),
                    ),
                    prefixIcon: const Icon(Icons.search, size: 15),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: isDark
                        ? AppColors.darkSurfaceSubtle
                        : const Color(0xFFF1F5F9),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
        ],
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: [
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      'No matches found',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (item) => _OverlayOptionRow(
                    label: widget.itemLabel(item),
                    subtitle: widget.itemSubtitle?.call(item),
                    leading: widget.itemLeading?.call(item),
                    selected: widget.selectedValue == item,
                    onTap: () => widget.onSelect(item),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverlayOptionRow extends StatelessWidget {
  const _OverlayOptionRow({
    required this.label,
    this.subtitle,
    this.leading,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColors.primaryDarkAccent
        : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: selected ? activeColor : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 16, color: activeColor),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact date picker field (40px height, 8px radius) matching [LedgerDropdown].
class LedgerDateField extends StatelessWidget {
  const LedgerDateField({
    super.key,
    required this.label,
    required this.formattedDate,
    required this.onTap,
  });

  final String label;
  final String formattedDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final fillColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, color: labelColor),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: labelColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
