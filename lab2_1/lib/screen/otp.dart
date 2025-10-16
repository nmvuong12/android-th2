import 'package:flutter/material.dart';

class OtpPage extends StatefulWidget {
  @override
  _OtpPageState createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  TextEditingController otpCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Xác minh OTP")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Nhập mã OTP (6 số)"),
            TextField(
              controller: otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(hintText: "OTP"),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (otpCtrl.text == "123456") {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Đăng ký thành công")));
                  // Có thể chuyển sang HomePage
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Sai OTP, thử lại")));
                }
              },
              child: Text("Xác minh"),
            )
          ],
        ),
      ),
    );
  }
}
