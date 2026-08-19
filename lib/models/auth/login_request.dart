/// TODO: replace with your real login payload (username/password, mobile+OTP,
/// social token, etc). Kept as email/password here as the most common default.
class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}
