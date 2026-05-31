import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/desktop_filter_popover.dart';
import '../models/service_models.dart';

class ServicesFilters extends StatefulWidget {
  const ServicesFilters({
    super.key,
    required this.query,
    required this.categories,
    required this.onApply,
    required this.onClear,
  });

  final ServicesQuery query;
  final List<ServiceCategoryItem> categories;
  final ValueChanged<ServicesQuery> onApply;
  final VoidCallback onClear;

  @override
  State<ServicesFilters> createState() => _ServicesFiltersState();
}

class _ServicesFiltersState extends State<ServicesFilters> {
  late final TextEditingController _searchController;
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  final GlobalKey _priceRangeButtonKey = GlobalKey();

  static const _searchDecoration = InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    prefixIcon: Icon(Icons.search, size: 20),
    prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 40),
    border: OutlineInputBorder(),
  );

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query.search);
    _minPriceController = TextEditingController(
      text: widget.query.minPrice?.toString() ?? '',
    );
    _maxPriceController = TextEditingController(
      text: widget.query.maxPrice?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant ServicesFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query.search != widget.query.search &&
        _searchController.text != widget.query.search) {
      _searchController.text = widget.query.search;
    }
    if (oldWidget.query.minPrice != widget.query.minPrice) {
      _minPriceController.text = widget.query.minPrice?.toString() ?? '';
    }
    if (oldWidget.query.maxPrice != widget.query.maxPrice) {
      _maxPriceController.text = widget.query.maxPrice?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  ServicesQuery _buildQueryFromInputs(ServicesQuery base) {
    final minPrice = double.tryParse(_minPriceController.text.trim());
    final maxPrice = double.tryParse(_maxPriceController.text.trim());

    return base.copyWith(
      search: _searchController.text,
      minPrice: minPrice,
      maxPrice: maxPrice,
      clearMinPrice: _minPriceController.text.trim().isEmpty,
      clearMaxPrice: _maxPriceController.text.trim().isEmpty,
      page: 1,
    );
  }

  bool get _hasPriceFilter =>
      widget.query.minPrice != null || widget.query.maxPrice != null;

  bool get _hasCategoryFilter => widget.query.categoryId != null;

  bool get _hasStatusFilter => widget.query.isActive != null;

  String _priceRangeLabel() {
    final min = widget.query.minPrice;
    final max = widget.query.maxPrice;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} - ${max.toStringAsFixed(0)} KM';
    }
    if (min != null) {
      return 'From ${min.toStringAsFixed(0)} KM';
    }
    if (max != null) {
      return 'Up to ${max.toStringAsFixed(0)} KM';
    }
    return 'Price Range';
  }

  String? _categoryLabel() {
    final categoryId = widget.query.categoryId;
    if (categoryId == null) {
      return null;
    }

    for (final category in widget.categories) {
      if (category.id == categoryId) {
        return category.name;
      }
    }
    return null;
  }

  String? _statusLabel() {
    final isActive = widget.query.isActive;
    if (isActive == null) {
      return null;
    }
    return isActive ? 'Active' : 'Inactive';
  }

  List<FilterPopoverOption<String?>> get _categoryOptions => [
        const FilterPopoverOption<String?>(
          label: 'All categories',
          value: null,
        ),
        ...widget.categories.map(
          (category) => FilterPopoverOption<String?>(
            value: category.id,
            label: category.name,
          ),
        ),
      ];

  List<FilterPopoverOption<bool?>> get _statusOptions => const [
        FilterPopoverOption<bool?>(
          label: 'All statuses',
          value: null,
        ),
        FilterPopoverOption<bool?>(
          label: 'Active',
          value: true,
        ),
        FilterPopoverOption<bool?>(
          label: 'Inactive',
          value: false,
        ),
      ];

  Future<void> _showPriceRangePopover() async {
    final buttonContext = _priceRangeButtonKey.currentContext;
    if (buttonContext == null) {
      return;
    }

    final buttonBox = buttonContext.findRenderObject()! as RenderBox;
    const popoverWidth = 280.0;

    final result = await showDesktopFilterPopover<_PriceRangeSelection>(
      context: context,
      anchorBox: buttonBox,
      width: popoverWidth,
      builder: (dialogContext) => _PriceRangePopoverPanel(
        minController: TextEditingController(text: _minPriceController.text),
        maxController: TextEditingController(text: _maxPriceController.text),
        onApply: (selection) => Navigator.of(dialogContext).pop(
          FilterPopoverSelection(selection),
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    final selection = result.value;
    if (selection == null) {
      return;
    }

    if (selection.clear) {
      _minPriceController.clear();
      _maxPriceController.clear();
    } else {
      _minPriceController.text = selection.minText;
      _maxPriceController.text = selection.maxText;
    }

    widget.onApply(_buildQueryFromInputs(widget.query));
  }

  void _resetFilters() {
    _searchController.clear();
    _minPriceController.clear();
    _maxPriceController.clear();
    widget.onClear();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 980) {
            return _buildCompactRow();
          }
          return _buildWrappedLayout();
        },
      ),
    );
  }

  Widget _buildCompactRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: TextField(
            controller: _searchController,
            decoration: _searchDecoration.copyWith(
              hintText: 'Search services...',
            ),
            onSubmitted: (_) =>
                widget.onApply(_buildQueryFromInputs(widget.query)),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 170, child: _buildCategoryFilter()),
        const SizedBox(width: 12),
        SizedBox(width: 150, child: _buildStatusFilter()),
        const SizedBox(width: 12),
        _buildPriceRangeButton(),
        const Spacer(),
        TextButton(
          onPressed: _resetFilters,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryBlue,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: const Text('Reset Filters'),
        ),
      ],
    );
  }

  Widget _buildWrappedLayout() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 280,
          child: TextField(
            controller: _searchController,
            decoration: _searchDecoration.copyWith(
              hintText: 'Search services...',
            ),
            onSubmitted: (_) =>
                widget.onApply(_buildQueryFromInputs(widget.query)),
          ),
        ),
        SizedBox(width: 170, child: _buildCategoryFilter()),
        SizedBox(width: 150, child: _buildStatusFilter()),
        _buildPriceRangeButton(),
        TextButton(
          onPressed: _resetFilters,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryBlue,
          ),
          child: const Text('Reset Filters'),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return DesktopFilterPopoverButton<String?>(
      placeholder: 'Category',
      selectedLabel: _categoryLabel(),
      selectedValue: widget.query.categoryId,
      isActive: _hasCategoryFilter,
      popoverTitle: 'Category',
      icon: Icons.category_outlined,
      popoverWidth: 260,
      options: _categoryOptions,
      onSelected: (value) => widget.onApply(
        _buildQueryFromInputs(widget.query).copyWith(
          categoryId: value,
          clearCategory: value == null,
        ),
      ),
    );
  }

  Widget _buildStatusFilter() {
    return DesktopFilterPopoverButton<bool?>(
      placeholder: 'Status',
      selectedLabel: _statusLabel(),
      selectedValue: widget.query.isActive,
      isActive: _hasStatusFilter,
      popoverTitle: 'Status',
      icon: Icons.flag_outlined,
      options: _statusOptions,
      onSelected: (value) => widget.onApply(
        _buildQueryFromInputs(widget.query).copyWith(
          isActive: value,
          clearActive: value == null,
        ),
      ),
    );
  }

  Widget _buildPriceRangeButton() {
    return OutlinedButton.icon(
      key: _priceRangeButtonKey,
      onPressed: _showPriceRangePopover,
      icon: Icon(
        Icons.payments_outlined,
        size: 18,
        color: _hasPriceFilter ? AppTheme.primaryBlue : AppTheme.textMuted,
      ),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              _priceRangeLabel(),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        ],
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            _hasPriceFilter ? AppTheme.primaryBlue : AppTheme.textSecondary,
        side: BorderSide(
          color: _hasPriceFilter ? AppTheme.primaryBlue : AppTheme.borderLight,
        ),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        minimumSize: const Size(0, 44),
      ),
    );
  }
}

class _PriceRangeSelection {
  const _PriceRangeSelection({
    this.minText = '',
    this.maxText = '',
    this.clear = false,
  });

  final String minText;
  final String maxText;
  final bool clear;
}

class _PriceRangePopoverPanel extends StatefulWidget {
  const _PriceRangePopoverPanel({
    required this.minController,
    required this.maxController,
    required this.onApply,
  });

  final TextEditingController minController;
  final TextEditingController maxController;
  final ValueChanged<_PriceRangeSelection> onApply;

  @override
  State<_PriceRangePopoverPanel> createState() => _PriceRangePopoverPanelState();
}

class _PriceRangePopoverPanelState extends State<_PriceRangePopoverPanel> {
  static const _fieldDecoration = InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    suffixText: 'KM',
  );

  @override
  void dispose() {
    widget.minController.dispose();
    widget.maxController.dispose();
    super.dispose();
  }

  void _apply() {
    widget.onApply(
      _PriceRangeSelection(
        minText: widget.minController.text.trim(),
        maxText: widget.maxController.text.trim(),
      ),
    );
  }

  void _clear() {
    widget.onApply(const _PriceRangeSelection(clear: true));
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Price Range',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: widget.minController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _fieldDecoration.copyWith(
                  labelText: 'Minimum price',
                ),
                onSubmitted: (_) => _apply(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: widget.maxController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _fieldDecoration.copyWith(
                  labelText: 'Maximum price',
                ),
                onSubmitted: (_) => _apply(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton(
                    onPressed: _clear,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Clear'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _apply,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    child: const Text('Apply'),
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
