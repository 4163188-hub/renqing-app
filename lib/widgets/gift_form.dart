import 'package:flutter/material.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/constants/app_theme.dart';

class GiftForm extends StatefulWidget {
  final String? initialName;
  final String? initialAmount;
  final GiftDirection? initialDirection;
  final String? initialOccasion;
  final DateTime? initialDate;
  final String? initialNote;
  final List<String> occasions;
  final Future<void> Function(String name, double amount, GiftDirection direction,
      String occasion, DateTime date, String? note)? onSave;

  const GiftForm({
    super.key,
    this.initialName,
    this.initialAmount,
    this.initialDirection,
    this.initialOccasion,
    this.initialDate,
    this.initialNote,
    this.occasions = const [],
    this.onSave,
  });

  @override
  State<GiftForm> createState() => _GiftFormState();
}

class _GiftFormState extends State<GiftForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late GiftDirection _direction;
  String? _occasion;
  late DateTime _date;
  bool _useCustomOccasion = false;
  late final TextEditingController _customOccasionController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _amountController = TextEditingController(text: widget.initialAmount);
    _noteController = TextEditingController(text: widget.initialNote);
    _direction = widget.initialDirection ?? GiftDirection.sent;
    _occasion = widget.initialOccasion;
    _date = widget.initialDate ?? DateTime.now();
    _customOccasionController = TextEditingController();
    _useCustomOccasion = widget.initialOccasion != null &&
        !widget.occasions.contains(widget.initialOccasion);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _customOccasionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        children: [
          // ── Direction toggle ──────────────────────
          Row(
            children: [
              Expanded(
                child: _DirectionButton(
                  label: '随礼',
                  selected: _direction == GiftDirection.sent,
                  color: AppTheme.sentColor,
                  onTap: () => setState(() => _direction = GiftDirection.sent),
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: _DirectionButton(
                  label: '敬收',
                  selected: _direction == GiftDirection.received,
                  color: AppTheme.receivedColor,
                  onTap: () =>
                      setState(() => _direction = GiftDirection.received),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),

          // ── Name ──────────────────────────────────
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: '姓名',
              hintText: '对方姓名',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? '请输入姓名' : null,
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // ── Amount ────────────────────────────────
          TextFormField(
            controller: _amountController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: '金额',
              hintText: '0.00',
              prefixText: '¥ ',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return '请输入金额';
              final amount = double.tryParse(v);
              if (amount == null || amount <= 0) return '金额必须大于 0';
              return null;
            },
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // ── Occasion ──────────────────────────────
          _useCustomOccasion
              ? TextFormField(
                  controller: _customOccasionController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: '自定义事由',
                    hintText: '输入事由',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? '请输入事由' : null,
                )
              : DropdownButtonFormField<String>(
                  initialValue: _occasion,
                  decoration: const InputDecoration(labelText: '事由'),
                  items: [
                    ...widget.occasions.map(
                      (o) => DropdownMenuItem(value: o, child: Text(o)),
                    ),
                    const DropdownMenuItem(
                      value: '__custom__',
                      child: Text('自定义...'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v == '__custom__') {
                      setState(() => _useCustomOccasion = true);
                    } else {
                      setState(() => _occasion = v);
                    }
                  },
                  validator: (v) => v == null ? '请选择事由' : null,
                ),
          const SizedBox(height: AppTheme.spaceXs),
          TextButton(
            onPressed: () =>
                setState(() => _useCustomOccasion = !_useCustomOccasion),
            child: Text(
              _useCustomOccasion ? '选择预设事由' : '使用自定义事由',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // ── Date ──────────────────────────────────
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 20, color: AppTheme.textSecondary),
                  const SizedBox(width: AppTheme.spaceSm),
                  const Text('日期',
                      style: TextStyle(
                          fontSize: 15, color: AppTheme.textSecondary)),
                  const Spacer(),
                  Text(
                    '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                        fontSize: 15, color: AppTheme.textPrimary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // ── Note ──────────────────────────────────
          TextFormField(
            controller: _noteController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: '备注',
              hintText: '可选',
            ),
            maxLines: 2,
          ),
          const SizedBox(height: AppTheme.spaceXl),

          // ── Submit ────────────────────────────────
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text('保存', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final name = _nameController.text.trim();
    final amount = double.parse(_amountController.text.trim());
    final occasion = _useCustomOccasion
        ? _customOccasionController.text.trim()
        : _occasion!;
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();

    try {
      await widget.onSave?.call(name, amount, _direction, occasion, _date, note);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}

class _DirectionButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _DirectionButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: selected ? Colors.white : color,
        backgroundColor: selected ? color : null,
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}
