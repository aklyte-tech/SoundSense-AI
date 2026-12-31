
import 'config/api_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

class EditProfilePage extends StatefulWidget {
  final String email;
  final Map<String, dynamic> profileData;

   const EditProfilePage({
    super.key,
    required this.email,
    required this.profileData,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();

  String gender = 'Male';
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController.text = widget.profileData['name'] ?? '';
    emailController.text = widget.email;
    phoneController.text = widget.profileData['phone_number']?.toString() ?? '';
    dobController.text = widget.profileData['dob'] ?? '';
    String savedGender =
    (widget.profileData['gender'] ?? 'Male').toString();

      gender = ['Male', 'Female', 'Other'].firstWhere(
        (value) => value.toLowerCase() == savedGender.toLowerCase(),
        orElse: () => 'Male',
      );
  }

  Future<void> updateProfile() async {

    setState(() {
      isSaving = true;
    });

    try {
      var response = await http.post(
        ApiConfig.endpoint('/editprofile1/'),
        body: {
          'email': widget.email,
          'name': nameController.text,
          'phone': phoneController.text,
          'dob': dobController.text,
          'gender': gender,
        },
      );

      var data = response.body;

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
            content: Text('Profile updated successfully'),
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: $data')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color(0xFF121212),

      appBar: AppBar(
        title: Text('Edit Profile'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: nameController,
              style:  TextStyle(color: Colors.white),
              decoration:  InputDecoration(
                labelText: 'Name',
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),

             SizedBox(height: 20),

            TextField(
              controller: emailController,
              readOnly: true,
              style:  TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Email ID',
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: Colors.white),
              decoration:  InputDecoration(
                labelText: 'Phone Number',
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),

             SizedBox(height: 20),

            TextField(
              controller: dobController,
              readOnly: true,
              style:  TextStyle(color: Colors.white),
              decoration:  InputDecoration(
                labelText: 'Date of Birth (YYYY-MM-DD)',
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.tryParse(dobController.text)
                      ?? DateTime(2000),
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );

                if (picked != null) {
                  dobController.text =
                      '${picked.year.toString().padLeft(4, '0')}-'
                      '${picked.month.toString().padLeft(2, '0')}-'
                      '${picked.day.toString().padLeft(2, '0')}';
                }
              },
            ),

             SizedBox(height: 20),

            DropdownButtonFormField<String>(
              initialValue: gender,
              dropdownColor:  Color(0xFF252525),
              style:  TextStyle(color: Colors.white),
              decoration:  InputDecoration(
                labelText: 'Gender',
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.people),
              ),
              items: ['Male', 'Female', 'Other']
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    gender = value;
                  });
                }
              },
            ),

            SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isSaving ? null : updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: isSaving
                    ? CircularProgressIndicator(
                        color: Colors.white,
                      )
                    :  Text(
                        'Save Changes',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
