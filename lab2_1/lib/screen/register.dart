import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'otp.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController fullNameCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController passCtrl = TextEditingController();
  TextEditingController confirmPassCtrl = TextEditingController();
  TextEditingController birthCtrl = TextEditingController();

  String gender = "";
  bool acceptedTerms = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Đăng ký tài khoản",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              "Tạo tài khoản để bắt đầu trải nghiệm",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.person_add, color: Colors.white),
            onPressed: () {
              // Xử lý khi bấm vào icon
              print("Thêm tài khoản");
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Họ & tên
              TextFormField(
                controller: fullNameCtrl,
                decoration: InputDecoration(
                    labelText: "Họ & tên",
                    hintText: "Nguyễn Văn A",
                    hintStyle: TextStyle(
                      color: Colors.grey, // màu mờ
                      fontSize: 14,       // có thể nhỏ hơn text thường
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                validator: (val) =>
                val == null || val.isEmpty ? "Nhập họ tên" : null,
              ),
              SizedBox(height: 16), // <-- tạo khoảng cách
              // Email
              TextFormField(
                controller: emailCtrl,
                decoration: InputDecoration(
                  labelText: "Email",
                  hintText: "example@gmail.com",
                  hintStyle: TextStyle(
                    color: Colors.grey, // màu mờ
                    fontSize: 14,       // có thể nhỏ hơn text thường
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Nhập email";
                  final regex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
                  if (!regex.hasMatch(val)) return "Email không hợp lệ";
                  return null;
                },
              ),
              SizedBox(height: 16), // <-- tạo khoảng cách
              // Số điện thoại
              TextFormField(
                controller: phoneCtrl,
                decoration: InputDecoration(
                  labelText: "Số điện thoại",
                  hintText: "0123456789",
                  hintStyle: TextStyle(
                    color: Colors.grey, // màu mờ
                    fontSize: 14,       // có thể nhỏ hơn text thường
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                keyboardType: TextInputType.phone,
                // maxLength: 10,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Nhập số điện thoại";
                  if (val.length != 10 || !RegExp(r'^\d+$').hasMatch(val)) {
                    return "SĐT phải 10 chữ số";
                  }
                  return null;
                },
              ),
              SizedBox(height: 16), // <-- tạo khoảng cách
              // Mật khẩu
              TextFormField(
                controller: passCtrl,
                decoration: InputDecoration(
                  labelText: "Mật khẩu",
                  hintText: "Ít nhất 6 kí tự",
                  hintStyle: TextStyle(
                    color: Colors.grey, // màu mờ
                    fontSize: 14,       // có thể nhỏ hơn text thường
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),),
                obscureText: true,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Nhập mật khẩu";
                  if (val.length < 6) return "Mật khẩu ≥ 6 ký tự";
                  return null;
                },
              ),
              SizedBox(height: 16), // <-- tạo khoảng cách
              // Xác nhận mật khẩu
              TextFormField(
                controller: confirmPassCtrl,
                decoration: InputDecoration(
                  labelText: "Xác nhận mật khẩu",
                  hintText: "Nhập lại mật khẩu",
                  hintStyle: TextStyle(
                    color: Colors.grey, // màu mờ
                    fontSize: 14,       // có thể nhỏ hơn text thường
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),),
                obscureText: true,
                validator: (val) {
                  if (val != passCtrl.text) return "Mật khẩu không khớp";
                  return null;
                },
              ),
              SizedBox(height: 16), // <-- tạo khoảng cách
              // Ngày sinh
              TextFormField(
                controller: birthCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Ngày sinh",
                  hintText: "dd/mm/yyyy",
                  hintStyle: TextStyle(color: Colors.grey), // chữ mờ
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixIcon: Icon(Icons.calendar_today), // icon lịch bên phải
                ),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(2000),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    birthCtrl.text = "${picked.day}/${picked.month}/${picked.year}";
                  }
                },
                validator: (val) =>
                val == null || val.isEmpty ? "Chọn ngày sinh" : null,
              ),
              SizedBox(height: 16),
              // Giới tính
              Text("Giới tính:"),
              Row(
                children: [
                  Radio(
                      value: "Nam",
                      groupValue: gender,
                      onChanged: (val) => setState(() => gender = val!)),
                  Text("Nam"),
                  Radio(
                      value: "Nữ",
                      groupValue: gender,
                      onChanged: (val) => setState(() => gender = val!)),
                  Text("Nữ"),
                  Radio(
                      value: "Khác",
                      groupValue: gender,
                      onChanged: (val) => setState(() => gender = val!)),
                  Text("Khác"),
                ],
              ),
              if (gender.isEmpty)
                Text("Vui lòng chọn giới tính",
                    style: TextStyle(color: Colors.red, fontSize: 12)),
              // Checkbox
              CheckboxListTile(
                value: acceptedTerms,
                onChanged: (val) => setState(() => acceptedTerms = val ?? false),
                title: RichText(
                  text: TextSpan(
                    style: TextStyle(color: Colors.black), // style mặc định
                    children: [
                      TextSpan(text: "Tôi đồng ý với "),
                      TextSpan(
                        text: "điều khoản",
                        style: TextStyle(color: Colors.blue),
                      ),
                      TextSpan(text: " sử dụng"),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    print("Gender: $gender");
                    print("Terms: $acceptedTerms");
                    print("Form valid: ${_formKey.currentState!.validate()}");

                    if (gender.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Vui lòng chọn giới tính")));
                      return;
                    }

                    if (!acceptedTerms) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Vui lòng đồng ý với điều khoản")));
                      return;
                    }

                    if (_formKey.currentState!.validate()) {
                      SharedPreferences prefs = await SharedPreferences.getInstance();
                      await prefs.setString("name", fullNameCtrl.text);
                      await prefs.setString("email", emailCtrl.text);
                      await prefs.setString("phone", phoneCtrl.text);
                      await prefs.setString("birthday", birthCtrl.text);
                      await prefs.setString("gender", gender);


                      String? name = prefs.getString("name");
                      String? email = prefs.getString("email");
                      String? phone = prefs.getString("phone");
                      String? birthday = prefs.getString("birthday");
                      String? genderOut = prefs.getString("gender");
                      print(name);
                      print(email);
                      print(phone);
                      print(birthday);
                      print(genderOut);

                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => OtpPage()),
                      );
                    }
                  },
                  child: Text(
                    "Đăng ký",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
