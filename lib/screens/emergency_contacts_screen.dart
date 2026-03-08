import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'gesture_controls_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'location_screen.dart';
import 'alert_history_screen.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  String? _userNickname;

  @override
  void initState() {
    super.initState();
    _fetchUserNickname();
  }

  Future<void> _fetchUserNickname() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          _userNickname = doc.data()?['nickname'];
        });
      }
    }
  }

  bool _isAdding = false;

  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF161616),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Emergency Contact',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'A permission request will be sent to this number.',
                style: GoogleFonts.inter(
                  color: Colors.white38,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildTextField(nameController, 'Name', Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(phoneController, 'Phone Number', Icons.phone_outlined),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isAdding 
                  ? null 
                  : () async {
                      setModalState(() => _isAdding = true);
                      await _addContact(nameController.text, phoneController.text);
                      if (mounted) setModalState(() => _isAdding = false);
                    },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                child: _isAdding
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        'Send Request',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: GoogleFonts.inter(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: Colors.white38),
        prefixIcon: Icon(icon, color: const Color(0xFFFF6B00), size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFFF6B00), width: 1),
        ),
      ),
    );
  }

  Future<void> _addContact(String name, String phone) async {
    if (name.isEmpty || phone.isEmpty) {
      debugPrint('Name or phone is empty');
      return;
    }

    final user = _auth.currentUser;
    if (user != null) {
      debugPrint('Adding contact for user: ${user.uid}');
      try {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('emergency_contacts')
            .add({
          'name': name,
          'phone': phone,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint('Contact added successfully to Firestore. Attempting to launch SMS...');
        if (mounted) Navigator.pop(context);
        
        // Open real SMS app
        final String message = 'Hi, I\'m adding you as my emergency contact on WristWave. Please reply "YES" if you approve.';
        // Using string construction for SMS URI to ensure compatibility across all dialers/SMS apps
        final String url = 'sms:$phone?body=${Uri.encodeComponent(message)}';
        final Uri smsUri = Uri.parse(url);

        try {
          debugPrint('Launching SMS URI: $url');
          final bool launched = await launchUrl(
            smsUri,
            mode: LaunchMode.externalApplication,
          );
          
          if (launched) {
            debugPrint('SMS app launched successfully');
          } else {
            debugPrint('launchUrl returned false for: $url');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not open SMS app automatically. Please message them manually.')),
              );
            }
          }
        } catch (e) {
          debugPrint('Exception while launching SMS app: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error opening SMS app: $e')),
            );
          }
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Permission request initiated for $name'),
              backgroundColor: const Color(0xFFFF6B00),
            ),
          );
        }
      } catch (e) {
        debugPrint('Error adding contact to Firestore: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding contact: $e')),
          );
        }
      }
    } else {
      debugPrint('User is null in _addContact');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in to add contacts')),
        );
      }
    }
  }

  Future<void> _simulateApproval(String docId) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('emergency_contacts')
          .doc(docId)
          .update({'status': 'approved'});
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Background Ripple Patterns
          Positioned(
            top: -50,
            right: -100,
            child: _buildRippleCircles(3),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: _buildRippleCircles(2),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _userNickname != null ? "$_userNickname's Wave" : "Zerek's Wave",
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _buildLogo(),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Contact List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _firestore
                          .collection('users')
                          .doc(user?.uid)
                          .collection('emergency_contacts')
                          .orderBy('createdAt', descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B00)));
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: IconButton(
                              icon: const Icon(Icons.add_rounded, size: 64, color: Color(0xFFFF6B00)),
                              onPressed: _showAddContactDialog,
                            ),
                          );
                        }

                        return ListView.separated(
                          itemCount: snapshot.data!.docs.length + 1,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index == snapshot.data!.docs.length) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  child: IconButton(
                                    icon: const Icon(Icons.add_rounded, size: 40, color: Color(0xFFFF6B00)),
                                    onPressed: _showAddContactDialog,
                                  ),
                                ),
                              );
                            }

                            final doc = snapshot.data!.docs[index];
                            final data = doc.data() as Map<String, dynamic>;
                            final isPending = data['status'] == 'pending';

                            return _buildContactCard(
                              doc.id,
                              data['name'] ?? 'Unknown',
                              data['phone'] ?? '',
                              isPending,
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // Bottom Buttons Simulation
                  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildActionButton(Icons.phone_enabled_rounded, isActive: true),
                    _buildActionButton(Icons.touch_app_rounded, onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const GestureControlsScreen()),
                      );
                    }),
                    _buildActionButton(Icons.location_on_rounded, onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const LocationScreen()),
                      );
                    }),
                    _buildActionButton(Icons.warning_amber_rounded, onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const AlertHistoryScreen()),
                      );
                    }),
                  ],
                ),
                  const SizedBox(height: 20),
                  _buildBottomNav(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(String docId, String name, String phone, bool isPending) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPending ? Colors.white.withOpacity(0.05) : const Color(0xFFFF6B00).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.inter(
                    color: isPending ? Colors.white38 : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  phone,
                  style: GoogleFonts.inter(
                    color: Colors.white24,
                    fontSize: 13,
                  ),
                ),
                if (isPending)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Waiting for approval...',
                      style: GoogleFonts.inter(
                        color: const Color(0xFFFF6B00),
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isPending)
            TextButton(
              onPressed: () => _simulateApproval(docId),
              child: Text(
                'Simulate\nApproval',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.white54, fontSize: 10),
              ),
            )
          else
            const Icon(Icons.check_circle_rounded, color: Color(0xFFFF6B00), size: 24),
        ],
      ),
    );
  }

  Widget _buildRippleCircles(int count) {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(count, (index) {
          return Container(
            width: 100.0 + (index * 80.0),
            height: 100.0 + (index * 80.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFF6B00).withOpacity(0.15),
                width: 1,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'wristwave',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          '.',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFFF6B00),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, {bool isActive = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFF6B00) : Colors.transparent,
          shape: BoxShape.circle,
          border: isActive ? null : Border.all(color: Colors.white24, width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B00),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'On',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              },
              child: Text(
                'Profile',
                style: GoogleFonts.inter(
                  color: Colors.white54,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
              child: Text(
                'Settings',
                style: GoogleFonts.inter(
                  color: Colors.white54,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
