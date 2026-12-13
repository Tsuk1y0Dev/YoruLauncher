class AppInfo {
  final String label;
  final String packageName;
  final String className;
  final int userSerial;
  final bool isShelter;

  AppInfo({
    required this.label,
    required this.packageName,
    required this.className,
    required this.userSerial,
    required this.isShelter,
  });

  factory AppInfo.fromMap(Map<dynamic, dynamic> map) {
    return AppInfo(
      label: map['label'] as String,
      packageName: map['packageName'] as String,
      className: map['className'] as String,
      userSerial: (map['userSerial'] as num).toInt(),
      isShelter: map['isShelter'] as bool,
    );
  }
  Map<String, dynamic> toJson() => {
    'label': label,
    'packageName': packageName,
    'className': className,
    'userSerial': userSerial,
    'isShelter': isShelter,
  };
}
