import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'home_screen.dart';

enum BluetoothStateEnum { connector, searching, finalConnection }

class BluetoothConnectorScreen extends StatefulWidget {
  const BluetoothConnectorScreen({super.key});

  @override
  State<BluetoothConnectorScreen> createState() => _BluetoothConnectorScreenState();
}

class _BluetoothConnectorScreenState extends State<BluetoothConnectorScreen>
    with TickerProviderStateMixin {
  BluetoothStateEnum _currentState = BluetoothStateEnum.connector;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  List<ScanResult> _scanResults = [];
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanSubscription?.cancel();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  void _startSearching() async {
    await _requestPermissions();
    
    setState(() {
      _currentState = BluetoothStateEnum.searching;
    });

    // Start scanning
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
      _isScanning = true;
      
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        if (mounted) {
          setState(() {
            _scanResults = results;
          });
        }
      });

      // Wait for a bit to simulate searching
      await Future.delayed(const Duration(seconds: 3));
      
      if (mounted) {
        setState(() {
          _currentState = BluetoothStateEnum.finalConnection;
        });
      }
    } catch (e) {
      debugPrint('Error scanning: $e');
      if (mounted) {
        setState(() {
          _currentState = BluetoothStateEnum.connector;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Background patterns
          _buildBackgroundPatterns(),
          
          SafeArea(
            child: Column(
              children: [
                // Top Nav
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: _buildCurrentStateUI(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundPatterns() {
    return Stack(
      children: [
        // Top right ripples
        Positioned(
          top: -100,
          right: -100,
          child: _buildRippleCircles(),
        ),
        // Bottom left ripples
        Positioned(
          bottom: -150,
          left: -150,
          child: _buildRippleCircles(),
        ),
      ],
    );
  }

  Widget _buildRippleCircles() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        double scale = _currentState == BluetoothStateEnum.searching ? _pulseAnimation.value : 1.0;
        return Opacity(
          opacity: 0.15,
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFF6B00),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFF6B00),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFF6B00),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrentStateUI() {
    switch (_currentState) {
      case BluetoothStateEnum.connector:
        return _buildConnectorUI();
      case BluetoothStateEnum.searching:
        return _buildSearchingUI();
      case BluetoothStateEnum.finalConnection:
        return _buildFinalConnectionUI();
    }
  }

  Widget _buildConnectorUI() {
    return Center(
      key: const ValueKey('connector'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _startSearching,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                'Connect',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Please connect to a device',
            style: GoogleFonts.inter(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchingUI() {
    return Center(
      key: const ValueKey('searching'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Searching...',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait a minute',
            style: GoogleFonts.inter(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalConnectionUI() {
    return Column(
      key: const ValueKey('finalConnection'),
      children: [
        const Spacer(),
        Text(
          'Tap to connect',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 18,
          ),
        ),
        const Spacer(),
        // Bottom connection card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bluetooth_connected, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Connect',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
