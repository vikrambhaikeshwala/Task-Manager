class Validators {
  static String? title(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Title is required';
    if (v.length < 3) return 'Title must be at least 3 characters';
    if (v.length > 100) return 'Title must be under 100 characters';
    return null;
  }

  static String? description(String? value) {
    if ((value ?? '').trim().length > 500) {
      return 'Description must be under 500 characters';
    }
    return null;
  }

  static String? dueDate(DateTime? date) {
    if (date == null) return 'Please select a due date';
    return null;
  }
}