/// 인증 도메인에서 사용하는 순수 사용자 엔티티입니다.
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
  });

  final String uid;
  final String? email;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthUser && other.uid == uid && other.email == email;
  }

  @override
  int get hashCode => Object.hash(uid, email);
}
