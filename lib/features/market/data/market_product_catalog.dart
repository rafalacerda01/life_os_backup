const marketQuickProducts = <String>[
  'Arroz',
  'Feijão',
  'Café',
  'Açúcar',
  'Macarrão',
  'Molho de tomate',
  'Extrato de tomate',
  'Farinha de trigo',
  'Farinha de mandioca',
  'Óleo',
  'Sal',
  'Leite',
  'Ovos',
  'Pão',
  'Margarina',
  'Manteiga',
  'Queijo',
  'Presunto',
  'Biscoitos',
  'Aveia',
  'Temperos',
  'Alho',
  'Cebola',
  'Detergente',
  'Papel higiênico',
];

String marketNameKey(String value) {
  const accents = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'ê': 'e',
    'è': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };
  return value
      .toLowerCase()
      .trim()
      .replaceAllMapped(
        RegExp('[áàâãäéêèëíìîïóòôõöúùûüç]'),
        (match) => accents[match[0]]!,
      )
      .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
      .replaceAll(RegExp(r'\s+'), ' ');
}
