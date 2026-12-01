import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:life_os/features/health/domain/cycle_forecast.dart';

/// Stays inside the protected screen so its dates disappear with that screen.
class CycleDatePicker extends StatefulWidget {
  const CycleDatePicker({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onConfirm;
  final VoidCallback onCancel;

  @override
  State<CycleDatePicker> createState() => _CycleDatePickerState();
}

class _CycleDatePickerState extends State<CycleDatePicker> {
  late final _first = cycleCivilDate(widget.firstDate);
  late final _last = cycleCivilDate(widget.lastDate);
  late final _initial = cycleCivilDate(widget.initialDate).isBefore(_first)
      ? _first
      : cycleCivilDate(widget.initialDate).isAfter(_last)
      ? _last
      : cycleCivilDate(widget.initialDate);
  late DateTime _draft = _initial;
  late DateTime _month = _initial;
  bool _choosingYear = false;

  void _stepMonth(int step) => setState(() {
    _month = DateTime.utc(_month.year, _month.month + step);
  });

  Widget _compactCalendar(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final local = MaterialLocalizations.of(context);
    final month = DateTime.utc(_month.year, _month.month);
    final offset = month.weekday - DateTime.monday;
    final count = DateTime.utc(month.year, month.month + 1, 0).day;
    final lastMonth = DateTime.utc(_last.year, _last.month);
    final firstMonth = DateTime.utc(_first.year, _first.month);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mês anterior',
              onPressed: !_choosingYear && month.isAfter(firstMonth)
                  ? () => _stepMonth(-1)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => setState(() => _choosingYear = !_choosingYear),
                child: Text(_choosingYear ? 'Ver dias' : 'Selecionar ano'),
              ),
            ),
            IconButton(
              tooltip: 'Próximo mês',
              onPressed: !_choosingYear && month.isBefore(lastMonth)
                  ? () => _stepMonth(1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        if (_choosingYear)
          SizedBox(
            height: 250,
            child: YearPicker(
              firstDate: _first,
              lastDate: _last,
              currentDate: _last,
              selectedDate: month,
              onChanged: (year) => setState(() {
                final candidate = DateTime.utc(year.year, month.month);
                _month = candidate.isBefore(firstMonth)
                    ? firstMonth
                    : candidate.isAfter(lastMonth)
                    ? lastMonth
                    : candidate;
                _choosingYear = false;
              }),
            ),
          )
        else ...[
          Row(
            children: [
              for (final weekday in ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'])
                Expanded(
                  child: Text(
                    weekday,
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent:
                  MediaQuery.textScalerOf(context).scale(12) * 2 + 8,
            ),
            itemCount: offset + count,
            itemBuilder: (context, index) {
              if (index < offset) return const SizedBox.shrink();
              final day = DateTime.utc(
                month.year,
                month.month,
                index - offset + 1,
              );
              final enabled = !day.isBefore(_first) && !day.isAfter(_last);
              final selected = day == _draft;
              final today = day == _last;
              void select() => setState(() => _draft = day);
              return Semantics(
                label: '${local.formatFullDate(day)}${today ? ', hoje' : ''}',
                selected: selected,
                button: true,
                enabled: enabled,
                excludeSemantics: true,
                onTap: enabled ? select : null,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: enabled ? select : null,
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: selected ? colors.primaryContainer : null,
                      border: today
                          ? Border.all(color: colors.secondary)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '${day.day}',
                        style: text.bodySmall?.copyWith(
                          color: !enabled
                              ? colors.onSurface.withValues(alpha: .46)
                              : selected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final date = DateFormat('dd/MM/yyyy').format(_draft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Escolher data', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(localizations.formatMonthYear(_month)),
        LayoutBuilder(
          builder: (context, constraints) {
            final scaled = MediaQuery.textScalerOf(context).scale(12);
            if (constraints.maxWidth < 282 || scaled > 17) {
              return _compactCalendar(context);
            }
            return CalendarDatePicker(
              initialDate: _draft,
              firstDate: _first,
              lastDate: _last,
              currentDate: _last,
              onDisplayedMonthChanged: (month) =>
                  setState(() => _month = month),
              onDateChanged: (date) =>
                  setState(() => _draft = cycleCivilDate(date)),
            );
          },
        ),
        Semantics(liveRegion: true, child: Text('Data escolhida · $date')),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 10,
          runSpacing: 4,
          children: [
            TextButton(
              onPressed: widget.onCancel,
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => widget.onConfirm(_draft),
              child: const Text('Confirmar data'),
            ),
          ],
        ),
      ],
    );
  }
}
