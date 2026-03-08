import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';
import 'emergency_contacts_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'location_screen.dart';
import 'alert_history_screen.dart';

class GestureControlsScreen extends StatefulWidget {
  const GestureControlsScreen({super.key});

  @override
  State<GestureControlsScreen> createState() => _GestureControlsScreenState();
}

class _GestureControlsScreenState extends State<GestureControlsScreen> {
  // Toggle states for gestures
  bool _sosEnabled = true;
  bool _playPauseEnabled = false;
  bool _heartRateEnabled = true;
  bool _cancelSOSEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Background Ripple Patterns
          Positioned(
            top: -100,
            right: -50,
            child: _buildRipplePattern(300, 0.05),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: _buildRipplePattern(400, 0.03),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gesture Controls',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'wristwave.',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                // Gestures List
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      _buildGestureItem(
                        'SOS', 
                        'Shake', 
                        _sosEnabled, 
                        (val) => setState(() => _sosEnabled = val),
                        customIcon: _buildSOSIcon(),
                      ),
                      const SizedBox(height: 16),
                      _buildGestureItem(
                        'Play/Pause', 
                        'Single Tap', 
                        _playPauseEnabled, 
                        (val) => setState(() => _playPauseEnabled = val),
                        customIcon: _buildCircleIcon(),
                      ),
                      const SizedBox(height: 16),
                      _buildGestureItem(
                        'Heart Rate', 
                        'Double Tap', 
                        _heartRateEnabled, 
                        (val) => setState(() => _heartRateEnabled = val),
                        customIcon: _buildDoubleCircleIcon(),
                      ),
                      const SizedBox(height: 16),
                      _buildGestureItem(
                        'Cancel SOS', 
                        'Tap & Hold', 
                        _cancelSOSEnabled, 
                        (val) => setState(() => _cancelSOSEnabled = val),
                        customIcon: _buildHoldIcon(),
                      ),
                    ],
                  ),
                ),

                // Quick Action Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionButton(Icons.phone_enabled_rounded, onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const EmergencyContactsScreen()),
                        );
                      }),
                      _buildActionButton(Icons.touch_app_rounded, isActive: true),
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
                ),

                // Custom Bottom Nav
                _buildBottomNav(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRipplePattern(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFFF6B00).withOpacity(opacity),
          width: 1,
        ),
      ),
      child: Center(
        child: Container(
          width: size * 0.7,
          height: size * 0.7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFFF6B00).withOpacity(opacity * 0.8),
              width: 1,
            ),
          ),
          child: Center(
            child: Container(
              width: size * 0.4,
              height: size * 0.4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFF6B00).withOpacity(opacity * 0.6),
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGestureItem(String title, String subtitle, bool value, ValueChanged<bool> onChanged, {Widget? customIcon}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  color: Colors.white38,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (customIcon != null) ...[
                customIcon,
                const SizedBox(width: 24),
              ],
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.white,
                activeTrackColor: const Color(0xFFFF6B00),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.white12,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Custom UI Icons matching the design
  Widget _buildSOSIcon() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.keyboard_double_arrow_right_rounded, color: Colors.white.withOpacity(0.9), size: 28),
      ],
    );
  }

  Widget _buildCircleIcon() {
    return Container(
      width: 14,
      height: 14,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildDoubleCircleIcon() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 2),
        Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildHoldIcon() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(2),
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
          shape: BoxShape.circle,
          color: isActive ? const Color(0xFFFF6B00) : Colors.transparent,
          border: isActive ? null : Border.all(color: Colors.white24, width: 1),
        ),
        child: Icon(
          icon, 
          color: isActive ? Colors.white : Colors.white70, 
          size: 24
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B00),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'On',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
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
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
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
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
