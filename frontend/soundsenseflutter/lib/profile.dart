
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'config/api_config.dart';
import 'edit_profile.dart';

class ProfilePage extends StatefulWidget {
  final String email;

  const ProfilePage({
    super.key,
    required this.email,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final genderController = TextEditingController();

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    getProfile();
  }

  Future<void> getProfile() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await http.post(
        ApiConfig.endpoint('/profile1/'),
        body: {
          'email': widget.email,
        },
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 &&
          data['status'] == 'success') {
        setState(() {
          nameController.text = data['name']?.toString() ?? '';
          emailController.text = data['email']?.toString() ?? '';
          phoneController.text =
              data['phone_number']?.toString() ?? '';
          dobController.text = data['dob']?.toString() ?? '';
          genderController.text = data['gender']?.toString() ?? '';
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              data['message']?.toString() ?? 'Profile loading failed';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Connection error: $e';
        isLoading = false;
      });
    }
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          email: widget.email,
          profileData: {
            'name': nameController.text,
            'email': emailController.text,
            'phone_number': phoneController.text,
            'dob': dobController.text,
            'gender': genderController.text,
          },
        ),
      ),
    );

    if (result == true) {
      getProfile();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    genderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = nameController.text;
    final initial = name.isNotEmpty
        ? name.trim()[0].toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF17213A),
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: getProfile,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4263EB),
              ),
            )
          : errorMessage != null
              ? _buildError()
              : RefreshIndicator(
                  onRefresh: getProfile,
                  color: const Color(0xFF4263EB),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 35),
                    children: [
                      // Profile header
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF172A55),
                              Color(0xFF4263EB),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              name.isEmpty ? 'SoundSense User' : name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              emailController.text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Registered Account',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 27),

                      const Text(
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF17213A),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Your personal account details',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8993A8),
                        ),
                      ),
                      const SizedBox(height: 15),

                      _infoCard(
                        icon: Icons.person_outline_rounded,
                        title: 'Full Name',
                        value: nameController.text,
                      ),
                      _infoCard(
                        icon: Icons.email_outlined,
                        title: 'Email Address',
                        value: emailController.text,
                      ),
                      _infoCard(
                        icon: Icons.phone_outlined,
                        title: 'Phone Number',
                        value: phoneController.text,
                      ),
                      _infoCard(
                        icon: Icons.calendar_month_outlined,
                        title: 'Date of Birth',
                        value: dobController.text,
                      ),
                      _infoCard(
                        icon: Icons.people_outline_rounded,
                        title: 'Gender',
                        value: genderController.text,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Account Information',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF17213A),
                        ),
                      ),
                      const SizedBox(height: 15),

                      _infoCard(
                        icon: Icons.verified_user_outlined,
                        title: 'Registered Email',
                        value: emailController.text,
                      ),
                      _infoCard(
                        icon: Icons.lock_outline_rounded,
                        title: 'Password',
                        value: 'Protected',
                      ),

                      const SizedBox(height: 25),

                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: openEditProfile,
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text(
                            'Edit Profile',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4263EB),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Center(
                        child: Text(
                          'SoundSense · AI-powered sound intelligence',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFA0A9B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE9EDF5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFE9EEFF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF4263EB),
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF8993A8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    color: Color(0xFF17213A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.lock_outline_rounded,
            color: Color(0xFFB0B8C7),
            size: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_off_outlined,
              size: 55,
              color: Color(0xFF8993A8),
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load profile',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF8993A8),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: getProfile,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}