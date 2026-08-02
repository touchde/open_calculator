import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../presentation/app_theme.dart';
import '../models/unit.dart';
import '../viewmodels/converter_viewmodel.dart';

/// Unit & currency converter screen.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final ConverterViewModel _vm = ConverterViewModel();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _vm.state.input);
  }

  @override
  void dispose() {
    _controller.dispose();
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final s = _vm.state;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentDim,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.swap_horiz,
                        color: AppColors.accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Unit & Currency Converter',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              _buildCategorySelector(s),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    _buildCard(
                      title: 'From',
                      icon: Icons.trending_up,
                      unitValue: s.from,
                      onChanged: _vm.selectFrom,
                      value: _buildInputField(s),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: IconButton.filled(
                          onPressed: _vm.swap,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.accentDim,
                            foregroundColor: AppColors.accent,
                          ),
                          icon: const Icon(Icons.swap_vert),
                          tooltip: 'Swap units',
                        ),
                      ),
                    ),
                    _buildCard(
                      title: 'To',
                      icon: Icons.trending_down,
                      unitValue: s.to,
                      onChanged: _vm.selectTo,
                      value: _buildOutput(s),
                    ),
                    if (s.categoryId == 'currency')
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.textFaint,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Static reference rates, updated offline. '
                                'Use for estimates only.',
                                style: TextStyle(
                                  color: AppColors.textFaint,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategorySelector(ConverterState s) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: ConverterViewModel.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = ConverterViewModel.categories[i];
          final selected = cat.id == s.categoryId;
          return ChoiceChip(
            avatar: Text(cat.icon),
            label: Text(cat.name),
            selected: selected,
            onSelected: (_) => _vm.selectCategory(cat.id),
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.accentDim,
            labelStyle: TextStyle(
              color: selected ? AppColors.accent : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: selected ? AppColors.accent : AppColors.border,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Unit unitValue,
    required ValueChanged<Unit?> onChanged,
    required Widget value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.textFaint, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textFaint,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<Unit>(
            initialValue: unitValue,
            isExpanded: true,
            items: [
              for (final u in ConverterViewModel.categories
                  .firstWhere((c) => c.id == unitValue.category)
                  .units)
                DropdownMenuItem(
                  value: u,
                  child: Text(
                    '${u.symbol}  ${u.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
            dropdownColor: AppColors.surfaceHigh,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceHigh,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          value,
        ],
      ),
    );
  }

  Widget _buildInputField(ConverterState s) {
    return TextField(
      controller: _controller,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 28),
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9eE+.\-]')),
      ],
      decoration: InputDecoration(
        hintText: 'Enter value',
        hintStyle: const TextStyle(color: AppColors.textFaint),
        filled: true,
        fillColor: AppColors.surfaceHigh,
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear, color: AppColors.textSecondary),
          tooltip: 'Clear',
          onPressed: () {
            _controller.text = defaultInput;
            _vm.clear();
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: _vm.setInput,
    );
  }

  Widget _buildOutput(ConverterState s) {
    final output = _vm.output;
    final hasInput = output.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                hasInput ? output : '—',
                maxLines: 1,
                style: TextStyle(
                  color: hasInput ? AppColors.accent : AppColors.textFaint,
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (hasInput) ...[
            const SizedBox(width: 8),
            Text(
              s.to.symbol,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
