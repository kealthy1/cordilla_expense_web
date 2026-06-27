class ExpenseField {
  final String key;
  final String label;
  final String type; // text | number | date | dropdown
  final bool required;
  final List<String> options;

  ExpenseField({required this.key, required this.label, required this.type, required this.required, this.options = const []});

  factory ExpenseField.fromMap(Map<String, dynamic> data) => ExpenseField(
        key: data['key'] ?? '',
        label: data['label'] ?? '',
        type: data['type'] ?? 'text',
        required: data['required'] ?? false,
        options: List<String>.from(data['options'] ?? const []),
      );
}

class ExpenseCategory {
  final String id;
  final String name;
  final bool isActive;
  final List<ExpenseField> fields;

  ExpenseCategory({required this.id, required this.name, required this.isActive, required this.fields});

  factory ExpenseCategory.fromMap(String id, Map<String, dynamic> data) => ExpenseCategory(
        id: id,
        name: data['name'] ?? id,
        isActive: data['isActive'] ?? true,
        fields: (data['fields'] as List? ?? []).map((e) => ExpenseField.fromMap(Map<String, dynamic>.from(e))).toList(),
      );
}
