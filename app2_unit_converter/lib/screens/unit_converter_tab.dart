import 'package:material_ui/material_ui.dart';

import '../logic/unit_converter.dart';

class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab> {
  final TextEditingController _controller = TextEditingController();

  UnitCategory _category = UnitCategory.temperature;
  late String _fromId;
  late String _toId;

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

  void _selectCategory(UnitCategory category) {
    if (category == _category) return;
    setState(() {
      _category = category;
      final options = unitOptions[category]!;
      _fromId = options[0].id;
      _toId = options[1].id;
    });
  }

  void _swapUnits() {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
        final validation = temperatureValidationError(value, _category, _fromId);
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
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Convert between common units instantly.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<UnitCategory>(
                  segments: const [
                    ButtonSegment(
                      value: UnitCategory.temperature,
                      label: Text('Temperature'),
                      icon: Icon(Icons.thermostat_outlined),
                    ),
                    ButtonSegment(
                      value: UnitCategory.length,
                      label: Text('Length'),
                      icon: Icon(Icons.straighten_rounded),
                    ),
                    ButtonSegment(
                      value: UnitCategory.weight,
                      label: Text('Weight'),
                      icon: Icon(Icons.scale_outlined),
                    ),
                  ],
                  selected: {_category},
                  onSelectionChanged: (selection) {
                    _selectCategory(selection.first);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('converterInput'),
                        controller: _controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Value',
                          hintText: 'e.g. 100',
                          prefixIcon: const Icon(Icons.edit_outlined),
                          suffixIcon: raw.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear',
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: _clearInput,
                                ),
                          errorText: error,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _UnitDropdown(
                              label: 'From',
                              options: options,
                              selectedId: _fromId,
                              onChanged: (id) {
                                setState(() => _fromId = id);
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: IconButton.filledTonal(
                              key: const Key('swapUnitsButton'),
                              tooltip: 'Swap units',
                              onPressed: _swapUnits,
                              icon: const Icon(Icons.swap_horiz_rounded),
                            ),
                          ),
                          Expanded(
                            child: _UnitDropdown(
                              label: 'To',
                              options: options,
                              selectedId: _toId,
                              onChanged: (id) {
                                setState(() => _toId = id);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: error != null
                      ? theme.colorScheme.errorContainer
                      : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      'Result',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (error != null)
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      )
                    else if (result == null)
                      Text(
                        'Enter a value to convert',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      )
                    else ...[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${formatNumber(result)} ${toUnit.symbol}',
                          key: const Key('converterResult'),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$raw ${fromUnit.symbol} = ${formatNumber(result)} ${toUnit.symbol}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '1 ${fromUnit.label} = '
                '${formatNumber(convertUnit(value: 1, category: _category, fromId: _fromId, toId: _toId))} '
                '${toUnit.symbol}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onChanged,
  });

  final String label;
  final List<UnitOption> options;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedId,
          isExpanded: true,
          items: options
              .map(
                (unit) => DropdownMenuItem<String>(
                  value: unit.id,
                  child: Text(
                    unit.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}
