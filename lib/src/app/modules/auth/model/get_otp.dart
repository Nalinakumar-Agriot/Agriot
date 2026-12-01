class GetOtp {
  final String? message;
  final String? error;
  final String? otp;

  GetOtp({
        this.message,
        this.error,
        this.otp,
  });

  factory GetOtp.fromJson(Map<String, dynamic> json) => GetOtp(
      message: json['message'],
      error: json['error'],
      otp: json['otp'],
    );

  Map<String, dynamic> toJson() => {
        'message': message,
        'error': error,
        'otp': otp,
      };
}
