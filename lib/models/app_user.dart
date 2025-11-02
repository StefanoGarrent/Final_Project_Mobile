class AppUser {
  final String id;
  String username; 
  final String email;
  String? nomorHp;
  String? kesanPesan;
  String? avatarUrl; 

  AppUser({
    required this.id,
    required this.username,
    required this.email,
    this.nomorHp,
    this.kesanPesan,
    this.avatarUrl,
  });

  
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'nomor_hp': nomorHp, 
      'kesan_pesan': kesanPesan,
      'avatar_url': avatarUrl,
    };
  }
  
  
  
  Map<String, dynamic> toMapForDb(String passwordHash) {
     return {
      'id': id,
      'username': username,
      'email': email,
      'password_hash': passwordHash, 
      'nomor_hp': nomorHp,
      'kesan_pesan': kesanPesan,
      'avatar_url': avatarUrl,
    };
  }

  
  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      nomorHp: map['nomor_hp'],
      kesanPesan: map['kesan_pesan'],
      avatarUrl: map['avatar_url'],
    );
  }
}