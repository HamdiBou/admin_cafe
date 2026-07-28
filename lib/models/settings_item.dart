class SettingsItem {
  final String key;
  final String value;

  SettingsItem({
    required this.key,
    required this.value,
  });

  factory SettingsItem.fromJson(Map<String, dynamic> json) {
    return SettingsItem(
      key: json['key'] as String,
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'value': value,
    };
  }
}
