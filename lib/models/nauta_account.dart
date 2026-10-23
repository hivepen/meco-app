class NautaAccount {
  final int? id;
  final String username;
  final String domain;
  final String passwordEncrypted;
  final int lastUsed;
  final String iconName;
  final int avatarColor;

  NautaAccount({
    this.id,
    required this.username,
    required this.domain,
    required this.passwordEncrypted,
    int? lastUsed,
    this.iconName = 'Public',
    this.avatarColor = 0xFF2196F3,
  }) : lastUsed = lastUsed ?? DateTime.now().millisecondsSinceEpoch;

  String get fullUsername => '$username$domain';

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'username': username,
      'domain': domain,
      'passwordEncrypted': passwordEncrypted,
      'lastUsed': lastUsed,
      'iconName': iconName,
      'avatarColor': avatarColor,
    };
    if (id != null && id != 0) {
      map['id'] = id;
    }
    return map;
  }

  factory NautaAccount.fromMap(Map<String, dynamic> map) {
    return NautaAccount(
      id: map['id'] as int?,
      username: map['username'] as String? ?? '',
      domain: map['domain'] as String? ?? '@nauta.com.cu',
      passwordEncrypted: map['passwordEncrypted'] as String? ?? '',
      lastUsed: map['lastUsed'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      iconName: map['iconName'] as String? ?? 'Public',
      avatarColor: map['avatarColor'] as int? ?? 0xFF2196F3,
    );
  }
}
