import 'package:flutter/material.dart';
import '../model/address.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddAddressPage extends StatefulWidget {
  @override
  _AddAddressPageState createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController recipientCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController detailCtrl = TextEditingController();

  String? province;
  String? district;
  String? ward;

  double? lat;
  double? lng;

  // Demo data (bạn có thể thay API real)
  List<String> provinces = ["Hà Nội", "TP HCM"];
  Map<String, List<String>> districts = {
    "Hà Nội": ["Cầu Giấy", "Đống Đa"],
    "TP HCM": ["Quận 1", "Quận 7"]
  };
  Map<String, List<String>> wards = {
    "Cầu Giấy": ["Dịch Vọng", "Nghĩa Tân"],
    "Đống Đa": ["Láng Hạ", "Nam Đồng"],
    "Quận 1": ["Bến Nghé", "Đa Kao"],
    "Quận 7": ["Tân Phong", "Phú Mỹ"]
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add New Address")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recipient
              TextFormField(
                controller: recipientCtrl,
                decoration: InputDecoration(
                  labelText: "Recipient Name",
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                val == null || val.isEmpty ? "Enter name" : null,
              ),
              SizedBox(height: 16),
              // Phone
              TextFormField(
                controller: phoneCtrl,
                decoration: InputDecoration(
                  labelText: "Phone Number",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Enter phone number";
                  if (val.length != 10) return "Phone must be 10 digits";
                  return null;
                },
              ),
              SizedBox(height: 16),
              // Province
              DropdownButtonFormField<String>(
                value: province,
                decoration: InputDecoration(
                  labelText: "Province/City",
                  border: OutlineInputBorder(),
                ),
                items: provinces
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    province = val;
                    district = null;
                    ward = null;
                  });
                },
                validator: (val) => val == null ? "Select province" : null,
              ),
              SizedBox(height: 16),
              // District
              DropdownButtonFormField<String>(
                initialValue: district,
                decoration: InputDecoration(
                  labelText: "District",
                  border: OutlineInputBorder(),
                ),
                items: (province != null
                    ? districts[province] ?? []
                    : [])
                    .map((d) => DropdownMenuItem<String>(value: d, child: Text(d)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    district = val;
                    ward = null;
                  });
                },
                validator: (val) => val == null ? "Select district" : null,
              ),
              SizedBox(height: 16),
              // Ward
              DropdownButtonFormField<String>(
                value: ward,
                decoration: InputDecoration(
                  labelText: "Ward",
                  border: OutlineInputBorder(),
                ),
                items: (district != null ? wards[district] ?? [] : [])
                    .map((w) => DropdownMenuItem<String>(value: w, child: Text(w)))
                    .toList(),
                onChanged: (val) => setState(() => ward = val),
                validator: (val) => val == null ? "Select ward" : null,
              ),
              SizedBox(height: 16),
              // Address detail
              TextFormField(
                controller: detailCtrl,
                decoration: InputDecoration(
                  labelText: "Address Details",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) =>
                val == null || val.isEmpty ? "Enter details" : null,
              ),
              SizedBox(height: 16),
              // Map Picker
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: Icon(Icons.map),
                    label: Text("Select on Map"),
                    onPressed: () async {
                      final result = await showMapPicker(context);
                      if (result != null) {
                        setState(() {
                          lat = result["lat"];
                          lng = result["lng"];
                        });
                      }
                    },
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(lat != null
                        ? "Lat: $lat, Lng: $lng"
                        : "No location selected"),
                  )
                ],
              ),
              SizedBox(height: 24),
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Cancel")),
                  SizedBox(width: 12),
                  ElevatedButton(
                    child: Text("Save Address"),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // Save data
                        print("Name: ${recipientCtrl.text}");
                        print("Phone: ${phoneCtrl.text}");
                        print("Province: $province");
                        print("District: $district");
                        print("Ward: $ward");
                        print("Detail: ${detailCtrl.text}");
                        print("Lat: $lat, Lng: $lng");

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Address saved successfully!")),
                        );

                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// Popup Map Picker
Future<Map<String, double>?> showMapPicker(BuildContext context) async {
  return await showDialog<Map<String, double>>(
    context: context,
    barrierDismissible: false,
    builder: (context) => MapPickerDialog(),
  );
}

/// Tách ra StatefulWidget riêng
class MapPickerDialog extends StatefulWidget {
  @override
  _MapPickerDialogState createState() => _MapPickerDialogState();
}

class _MapPickerDialogState extends State<MapPickerDialog> {
  LatLng _center = LatLng(21.0285, 105.8542); // default Hà Nội
  LatLng? _picked;
  Set<Marker> _markers = {};

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Chọn vị trí"),
          actions: [
            TextButton(
              onPressed: () {
                if (_picked != null) {
                  Navigator.pop(context, {
                    "lat": _picked!.latitude,
                    "lng": _picked!.longitude,
                  });
                } else {
                  Navigator.pop(context);
                }
              },
              child: Text("Xong", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
        body: GoogleMap(
          initialCameraPosition: CameraPosition(target: _center, zoom: 14),
          onTap: (pos) {
            setState(() {
              _picked = pos;
              _markers = {
                Marker(
                  markerId: MarkerId("picked"),
                  position: pos,
                )
              };
            });
          },
          markers: _markers,
        ),
      ),
    );
  }
}