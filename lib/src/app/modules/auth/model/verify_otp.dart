class VerifyOtp {
  final String? message;
  final String? token;
  final int? farmerID;
  final bool isManager;
  final int? managerID;

  VerifyOtp({
    this.message,
    this.token,
    this.farmerID,
    this.isManager = false,
    this.managerID,
  });

  factory VerifyOtp.fromJson(Map<String, dynamic> json) => VerifyOtp(
      message: json['message'] ?? json['error'],
      token: json['token'],
    );

  Map<String, dynamic> toJson() => {
        'message': message,
        'token': token,
      };
}
