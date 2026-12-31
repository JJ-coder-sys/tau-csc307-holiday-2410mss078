import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/unit_converter.dart';
import '../theme/app_theme.dart';

class _QuickConversion {
  const _QuickConversion({
    required this.value,
    required this.fromId,
    required this.toId,
  });

  final double value;
  final String fromId;
  final String toId;
}

const Map<UnitCategory, List<_QuickConversion>> _quickConversions = {
  UnitCategory.temperature: [
    _QuickConversion(value: 0, fromId: 'c', toId: 'f'),
    _QuickConversion(value: 100, fromId: 'c', toId: 'f'),
    _QuickConversion(value: 0, fromId: 'c', toId: 'k'),
    _QuickConversion(value: 32, fromId: 'f', toId: 'c'),
    _QuickConversion(value: 100, fromId: 'f', toId: 'c'),
    _QuickConversion(value: 1, fromId: 'k', toId: 'c'),
  ],
  UnitCategory.length: [
    _QuickConversion(value: 1, fromId: 'km', toId: 'mi'),
    _QuickConversion(value: 1, fromId: 'mi', toId: 'km'),
    _QuickConversion(value: 1, fromId: 'in', toId: 'cm'),
    _QuickConversion(value: 1, fromId: 'ft', toId: 'cm'),
    _QuickConversion(value: 1, fromId: 'm', toId: 'ft'),
    _QuickConversion(value: 1, fromId: 'cm', toId: 'in'),
  ],
  UnitCategory.weight: [
    _QuickConversion(value: 1, fromId: 'kg', toId: 'lb'),
    _QuickConversion(value: 1, fromId: 'lb', toId: 'kg'),
    _QuickConversion(value: 1, fromId: 'kg', toId: 'g'),
    _QuickConversion(value: 1, fromId: 'oz', toId: 'g'),
    _QuickConversion(value: 1, fromId: 'g', toId: 'oz'),
    _QuickConversion(value: 1, fromId: 'lb', toId: 'oz'),
  ],
};

class _RecentConversion {
  const _RecentConversion(this.text);

  final String text;
}

class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab> {
  final TextEditingController _controller = TextEditingController();
  final List<_RecentConversion> _recent = [];

  UnitCategory _category = UnitCategory.temperature;
  late String _fromId;
  late String _toId;
  bool _showFormula = false;

  @override
  void initState() {
    super.initState();
    final options = unitOptions[_category]!;
    _fromId = options[0].id;
    _toId = options[1].id;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? _validValue() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return null;
    final value = double.tryParse(raw);
    if (value == null || !value.isFinite) return null;
    if (temperatureValidationError(value, _category, _fromId) != null) {
      return null;
    }
    return value;
  }

  void _recordRecent() {
    final raw = _controller.text.trim();
    final value = _validValue();
    if (value == null) return;
    final from = unitById(_category, _fromId);
    final to = unitById(_category, _toId);
    final result = convertUnit(
      value: value,
      category: _category,
      fromId: _fromId,
      toId: _toId,
    );
    final text = '$raw ${from.symbol} → ${formatNumber(result)} ${to.symbol}';
    setState(() {
      _recent.removeWhere((entry) => entry.text == text);
      _recent.insert(0, _RecentConversion(text));
      if (_recent.length > 5) {
        _recent.removeLast();
      }
    });
  }

  void _selectCategory(UnitCategory category) {
    if (category == _category) return;
    _recordRecent();
    setState(() {
      _category = category;
      final options = unitOptions[category]!;
      _fromId = options[0].id;
      _toId = options[1].id;
      _showFormula = false;
    });
  }

  void _swapUnits() {
    _recordRecent();
    setState(() {
      final temp = _fromId;
      _fromId = _toId;
      _toId = temp;
    });
  }

  void _clearInput() {
    _controller.clear();
    setState(() {});
  }

  String _formulaText(UnitOption fromUnit, UnitOption toUnit) {
    if (_category == UnitCategory.temperature) {
      if (_fromId == _toId) return 'No conversion needed.';
      return switch ('$_fromId-$_toId') {
        'c-f' => '°F = (°C × 9/5) + 32',
        'c-k' => 'K = °C + 273.15',
        'f-c' => '°C = (°F − 32) × 5/9',
        'f-k' => 'K = (°F − 32) × 5/9 + 273.15',
        'k-c' => '°C = K − 273.15',
        'k-f' => '°F = (K − 273.15) × 9/5 + 32',
        _ => 'No conversion needed.',
      };
    }
    final factor = convertUnit(
      value: 1,
      category: _category,
      fromId: _fromId,
      toId: _toId,
    );
    return '1 ${fromUnit.name} (${fromUnit.symbol}) = '
        '${formatNumber(factor, maxDecimals: 6)} ${toUnit.symbol}  •  '
        '${toUnit.symbol} = ${fromUnit.symbol} × '
        '${formatNumber(factor, maxDecimals: 6)}';
  }

  @override
  Widget build(BuildContext context) {
    final options = unitOptions[_category]!;
    final fromUnit = unitById(_category, _fromId);
    final toUnit = unitById(_category, _toId);

    final raw = _controller.text.trim();
    String? error;
    double? result;

    if (raw.isNotEmpty) {
      final value = double.tryParse(raw);
      if (value == null || !value.isFinite) {
        error = 'Please enter a valid number.';
      } else {
        final validation = temperatureValidationError(
          value,
          _category,
          _fromId,
        );
        if (validation != null) {
          error = validation;
        } else {
          result = convertUnit(
            value: value,
            category: _category,
            fromId: _fromId,
            toId: _toId,
          );
        }
      }
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Unit Converter',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Convert length, weight and temperature units instantly.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _CategoryPill(
                    key: const Key('category_temperature'),
                    label: 'Temperature',
                    icon: Icons.thermostat_rounded,
                    selected: _category == UnitCategory.temperature,
                    onTap: () => _selectCategory(UnitCategory.temperature),
                  ),
                  _CategoryPill(
                    key: const Key('category_length'),
                    label: 'Length',
                    icon: Icons.straighten_rounded,
                    selected: _category == UnitCategory.length,
                    onTap: () => _selectCategory(UnitCategory.length),
                  ),
                  _CategoryPill(
                    key: const Key('category_weight'),
                    label: 'Weight',
                    icon: Icons.scale_outlined,
                    selected: _category == UnitCategory.weight,
                    onTap: () => _selectCategory(UnitCategory.weight),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: _UnitDropdown(
                            label: 'FROM',
                            valueKey: const Key('fromUnitDropdown'),
                            options: options,
                            selectedId: _fromId,
                            onChanged: (id) {
                              _recordRecent();
                              setState(() => _fromId = id);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _UnitDropdown(
                            label: 'TO',
                            valueKey: const Key('toUnitDropdown'),
                            options: options,
                            selectedId: _toId,
                            onChanged: (id) {
                              _recordRecent();
                              setState(() => _toId = id);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: const Key('converterInput'),
                            controller: _controller,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _recordRecent(),
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 15,
                              ),
                              suffixIcon: raw.isEmpty
                                  ? null
                                  : IconButton(
                                      key: const Key('clearConverterInput'),
                                      tooltip: 'Clear',
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 18,
                                      ),
                                      onPressed: _clearInput,
                                    ),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _SwapButton(
                          key: const Key('swapUnitsButton'),
                          onTap: _swapUnits,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ResultBox(
                            result: result,
                            error: error,
                            toSymbol: toUnit.symbol,
                          ),
                        ),
                      ],
                    ),
                    if (result != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: AppColors.green,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '$raw ${fromUnit.symbol} = '
                              '${formatNumber(result)} ${toUnit.symbol}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const _SectionLabel('QUICK CONVERSIONS'),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 620 ? 4 : 2;
                  const spacing = 10.0;
                  final width =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;
                  final items = _quickConversions[_category]!;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final item in items)
                        SizedBox(
                          width: width,
                          child: _QuickTile(
                            label:
                                '${formatNumber(item.value)} '
                                '${unitById(_category, item.fromId).symbol} =',
                            value:
                                '${formatNumber(convertUnit(value: item.value, category: _category, fromId: item.fromId, toId: item.toId), maxDecimals: 6)} '
                                '${unitById(_category, item.toId).symbol}',
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    InkWell(
                      key: const Key('formulaToggle'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _showFormula = !_showFormula),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _showFormula
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 20,
                              color: AppColors.cyan,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _showFormula ? 'Hide formula' : 'Show formula',
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showFormula)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceRaised,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.cyan.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            _formulaText(fromUnit, toUnit),
                            style: const TextStyle(
                              color: AppColors.cyan,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _SectionLabel('RECENT'),
              const SizedBox(height: 10),
              if (_recent.isEmpty)
                const Text(
                  'No recent conversions yet. Press Enter after typing a value to save it here.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.45,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in _recent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          entry.text,
                          style: const TextStyle(
                            color: AppColors.cyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.cyan.withValues(alpha: 0.14)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.cyan.withValues(alpha: 0.7)
                  : AppColors.border,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? AppColors.cyan : AppColors.muted,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.cyan : AppColors.muted,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.label,
    required this.valueKey,
    required this.options,
    required this.selectedId,
    required this.onChanged,
  });

  final String label;
  final Key valueKey;
  final List<UnitOption> options;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: valueKey,
              value: selectedId,
              isExpanded: true,
              isDense: true,
              dropdownColor: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(vertical: 12),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.muted,
                size: 20,
              ),
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              items: options
                  .map(
                    (unit) => DropdownMenuItem<String>(
                      value: unit.id,
                      child: Text(unit.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) onChanged(value);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SwapButton extends StatelessWidget {
  const _SwapButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceRaised,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            Icons.swap_horiz_rounded,
            color: AppColors.cyan,
            size: 21,
          ),
        ),
      ),
    );
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox({
    required this.result,
    required this.error,
    required this.toSymbol,
  });

  final double? result;
  final String? error;
  final String toSymbol;

  Future<void> _copyResult(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$text copied to clipboard.')));
  }

  @override
  Widget build(BuildContext context) {
    final hasError = error != null;
    final hasResult = result != null;
    final resultText = hasResult ? '${formatNumber(result!)} $toSymbol' : null;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasError
              ? AppColors.coral.withValues(alpha: 0.7)
              : hasResult
              ? AppColors.cyan.withValues(alpha: 0.65)
              : AppColors.border,
        ),
      ),
      child: hasError
          ? Center(
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.coral,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            )
          : hasResult
          ? Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      resultText!,
                      key: const Key('converterResult'),
                      style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _copyResult(context, resultText),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 15,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            )
          : const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '—',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$label\n',
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
