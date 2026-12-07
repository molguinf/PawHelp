String? normalizePhone(String? value) {
  final compact = (value ?? '').replaceAll(RegExp(r'[\s().-]'), '');
  if (compact.isEmpty) return '';
  if (RegExp(r'^\d{8}$').hasMatch(compact)) return '+591$compact';
  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(compact) ? compact : null;
}

String? validateOptionalPhone(String? value) => normalizePhone(value) == null
    ? 'Ingresa ocho dígitos o un número con prefijo internacional.'
    : null;
