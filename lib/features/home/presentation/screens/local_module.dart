import 'package:flutter/material.dart';

enum LocalModule {
  home('/', 'Início', Icons.home_outlined, 'Visão geral do dia'),
  tasks(
    '/tasks',
    'Tarefas',
    Icons.checklist_rounded,
    'Organize sua lista e acompanhe o que falta.',
  ),
  habits(
    '/habits',
    'Hábitos',
    Icons.repeat_rounded,
    'Registre seus hábitos e acompanhe sua frequência.',
  ),
  goals(
    '/goals',
    'Metas',
    Icons.flag_outlined,
    'Acompanhe objetivos e seu progresso.',
  ),
  study(
    '/study',
    'Estudos',
    Icons.school_outlined,
    'Organize provas, disciplinas e revisões.',
  ),
  focus(
    '/focus',
    'Foco',
    Icons.timer_outlined,
    'Reserve tempo para se concentrar.',
  ),
  finance(
    '/finance',
    'Finanças',
    Icons.account_balance_wallet_outlined,
    'Acompanhe receitas, despesas e saldo.',
  ),
  market(
    '/market',
    'Mercado',
    Icons.shopping_cart_outlined,
    'Organize listas e registre compras.',
  ),
  health(
    '/health',
    'Saúde',
    Icons.favorite_border_rounded,
    'Acompanhe hidratação, humor e cuidados.',
  ),
  checkin(
    '/checkin',
    'Check-in',
    Icons.tune_rounded,
    'Registre como seu dia está indo.',
  );

  const LocalModule(this.route, this.title, this.icon, this.description);
  final String route;
  final String title;
  final IconData icon;
  final String description;

  static const defaults = [tasks, habits, finance, market];

  static List<LocalModule> shortcuts(Iterable<Object?> values) {
    final eligible = {
      for (final module in valuesForShortcuts) module.name: module,
    };
    return List.unmodifiable(
      values
          .whereType<String>()
          .map((key) => eligible[key])
          .whereType<LocalModule>()
          .toSet()
          .take(4),
    );
  }

  static Iterable<LocalModule> get valuesForShortcuts => values.skip(1);
}
