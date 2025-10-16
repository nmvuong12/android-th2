class Address {
  String recipientName;
  String phoneNumber;
  String province;
  String district;
  String ward;
  String detail;
  double? latitude;
  double? longitude;

  Address({
    required this.recipientName,
    required this.phoneNumber,
    required this.province,
    required this.district,
    required this.ward,
    required this.detail,
    this.latitude,
    this.longitude,
  });
}
