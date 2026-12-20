/// 인증 처리 중 발생한 도메인 예외입니다.
class AppAuthException implements Exception {
  const AppAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
