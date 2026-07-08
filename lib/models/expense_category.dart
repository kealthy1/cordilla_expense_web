class ExpenseCategoryModel {
  final String id;
  final String categoryName;
  final bool isActive;
  final List<ExpenseFieldModel> fields;

  ExpenseCategoryModel({
    required this.id,
    required this.categoryName,
    required this.isActive,
    required this.fields,
  });

  factory ExpenseCategoryModel.fromMap(String id, Map<String, dynamic> data) {
    return ExpenseCategoryModel(
      id: id,
      categoryName: data['categoryName'] ?? '',
      isActive: data['isActive'] ?? true,
      fields: (data['fields'] as List<dynamic>? ?? [])
          .map(
            (field) => ExpenseFieldModel.fromMap(
              Map<String, dynamic>.from(field),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryName': categoryName,
      'isActive': isActive,
      'fields': fields.map((field) => field.toMap()).toList(),
    };
  }
}

class ExpenseFieldModel {
  final String key;
  final String label;
  final String type;
  final bool required;
  final List<String> options;

  ExpenseFieldModel({
    required this.key,
    required this.label,
    required this.type,
    required this.required,
    required this.options,
  });

  factory ExpenseFieldModel.fromMap(Map<String, dynamic> data) {
    return ExpenseFieldModel(
      key: data['key'] ?? '',
      label: data['label'] ?? '',
      type: data['type'] ?? 'text',
      required: data['required'] ?? false,
      options: List<String>.from(data['options'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'label': label,
      'type': type,
      'required': required,
      'options': options,
    };
  }
}
