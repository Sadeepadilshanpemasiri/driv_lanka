import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;
  String? userEmail;
  String? userName;
  String? profileImageUrl;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        userEmail = user.email;
        userName = user.userMetadata?['name'] ?? user.email?.split('@')[0];
        profileImageUrl = user.userMetadata?['avatar_url'];
      });
    }
  }

  Future<void> _uploadProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    setState(() => _uploading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final file = File(pickedFile.path);
      final fileName = 'avatar_${user.id}.jpg';

      // Upload to Supabase Storage
      await supabase.storage
          .from('profile_pics')
          .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

      // Get public URL
      final imageUrl = supabase.storage.from('profile_pics').getPublicUrl(fileName);

      // Update user metadata
      await supabase.auth.updateUser(UserAttributes(
        data: {'avatar_url': imageUrl},
      ));

      setState(() {
        profileImageUrl = imageUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------------- HEADER ----------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _uploadProfileImage,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white24,
                              backgroundImage: profileImageUrl != null
                                  ? NetworkImage(profileImageUrl!)
                                  : const AssetImage('assets/images/profile_placeholder.png')
                                      as ImageProvider,
                              child: profileImageUrl == null
                                  ? const Icon(Icons.person, color: Colors.white)
                                  : null,
                            ),
                            if (_uploading)
                              const CircularProgressIndicator(
                                color: Colors.greenAccent,
                                strokeWidth: 2,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // 👋 User greeting
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${userName ?? "Driver"}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            userEmail ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // 🔔 Notification + Logout
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_none,
                            color: Colors.white,
                            size: 26,),
                            
                      ),
                      IconButton(
                        onPressed: () async {
                          await supabase.auth.signOut();
                          if (!mounted) return;
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        icon: const Icon(Icons.logout, 
                        color: Colors.white70,
                        size: 24,
                        ),
                        tooltip: "Logout",
                      ),
                    ],
                  ),
                ],
              ),

              // (keep the rest of your UI: eco card, car info, inputs, bottom nav)
              const SizedBox(height: 15),
              _ecoCard(),
              const SizedBox(height: 20),
              _carInfo(),
              const SizedBox(height: 20),
              _inputSection(),
              const SizedBox(height: 25),
              const Text(
                'Fuel Updates',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              const SizedBox(height: 10),
              _fuelCard('95 Octane Petrol', '15th July 2025', '12.45 PM', 2300),
              const SizedBox(height: 10),
              _fuelCard('95 Octane Petrol', '20th May 2025', '12.45 PM', 3400),
              const SizedBox(height: 25),
              _bottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  // --- REUSABLE WIDGETS BELOW ---

  Widget _ecoCard() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Row(
          children: [
            Icon(Icons.eco, color: Colors.greenAccent),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "You saved 20% in carbon emissions this week with eco-friendly driving. Every little bit helps!",
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      );

  Widget _carInfo() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CBC 6456',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text('Honda Civic', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.greenAccent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text('Excellent',
                  style: TextStyle(color: Colors.black)),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('15 km/l',
                        style: TextStyle(
                            fontSize: 28,
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold)),
                    Text('12 km/l',
                        style:
                            TextStyle(fontSize: 16, color: Colors.redAccent)),
                    Row(
                      children: [
                        Icon(Icons.directions_car,
                            color: Colors.grey, size: 16),
                        SizedBox(width: 5),
                        Text('123456 km'),
                      ],
                    )
                  ],
                ),
                Image.asset(
                  'assets/images/car.jpg',
                  height: 100,
                  width: 160,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ],
        ),
      );

  Widget _inputSection() => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const Icon(Icons.local_gas_station,
                color: Colors.greenAccent, size: 45),
            const SizedBox(height: 10),
            _inputField('Current mileage'),
            const SizedBox(height: 10),
            _inputField('Fuel Cost'),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

  Widget _inputField(String hint) {
    return TextField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.greenAccent),
          borderRadius: BorderRadius.circular(15),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.greenAccent),
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  Widget _fuelCard(String title, String date, String time, int price) =>
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              offset: const Offset(2, 2),
              blurRadius: 4,
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.local_gas_station,
                    color: Colors.greenAccent, size: 35),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold)),
                    Text('Available on\n$date   $time',
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ],
            ),
            Text('$price/=',
                style: const TextStyle(
                    fontSize: 20,
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      );

  Widget _bottomNav() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _bottomIcon(Icons.home, true),
            _bottomIcon(Icons.location_on_outlined, false),
            _bottomIcon(LucideIcons.list, false),
            _bottomIcon(Icons.favorite_border, false),
            _bottomIcon(Icons.person_outline, false),
          ],
        ),
      );

  Widget _bottomIcon(IconData icon, bool active) {
    return Icon(icon,
        color: active ? Colors.greenAccent : Colors.white70, size: 28);
  }
}
