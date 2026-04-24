import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/component.dart';
import '../theme/app_theme.dart';

class InteractiveLabScreen extends StatefulWidget {
  final ComponentModel component;

  const InteractiveLabScreen({super.key, required this.component});

  @override
  State<InteractiveLabScreen> createState() => _InteractiveLabScreenState();
}

class _InteractiveLabScreenState extends State<InteractiveLabScreen> {
  int _viewIndex = 0; 
  _LabContent? _selectedLab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        leading: IconButton(
          icon: Icon(_viewIndex == 0 ? Icons.close : Icons.arrow_back_ios_new, size: 20),
          onPressed: () {
            if (_viewIndex == 0) Navigator.pop(context);
            else if (_viewIndex == 2 || _viewIndex == 3) setState(() => _viewIndex = 1);
            else setState(() => _viewIndex = 0);
          },
        ),
      ),
      body: AnimatedSwitcher(
        duration: 400.ms,
        child: _buildCurrentView(),
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_viewIndex) {
      case 0: return '${widget.component.name.toUpperCase()} HUB';
      case 1: return 'SELECT PROJECT';
      case 2: return _selectedLab?.title.toUpperCase() ?? 'PROJECT';
      case 3: return 'E-LEARNING LINK';
      default: return 'LAB';
    }
  }

  Widget _buildCurrentView() {
    switch (_viewIndex) {
      case 0: return _buildHub();
      case 1: return _buildProjectList();
      case 2: return _buildProjectDetail();
      case 3: return _buildConnectionSimulation();
      default: return _buildHub();
    }
  }

  
  Widget _buildHub() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabHeader(),
          const SizedBox(height: 32),
          Text("CHOOSE YOUR TRACK", 
            style: TextStyle(color: AppTheme.cyan.withOpacity(0.5), fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2)),
          const SizedBox(height: 16),
          _hubCard(
            title: "Practical Projects",
            desc: "Multiple hands-on hardware experiments from Novice to Expert levels.",
            icon: Icons.rocket_launch,
            color: AppTheme.cyan,
            onTap: () => setState(() => _viewIndex = 1),
          ),
          const SizedBox(height: 16),
          _hubCard(
            title: "E-Learning Connection",
            desc: "Visual blueprint virtualization. Learn exactly how signals flow without damaging hardware.",
            icon: Icons.hub,
            color: AppTheme.purple,
            onTap: () => setState(() {
               _selectedLab = _getAllLabs()[0]; 
               _viewIndex = 3;
            }),
          ),
        ],
      ),
    );
  }

  Widget _hubCard({required String title, required String desc, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.4)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white10, size: 16),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  
  Widget _buildProjectList() {
    final labs = _getAllLabs();
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: labs.length,
      itemBuilder: (context, index) {
        final lab = labs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GestureDetector(
            onTap: () => setState(() {
              _selectedLab = lab;
              _viewIndex = 2;
            }),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(lab.title, style: TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold, fontSize: 16)),
                      _chip(lab.difficulty, lab.difficulty == "NOVICE" ? Colors.green : (lab.difficulty == "INTERMEDIATE" ? Colors.orange : Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(lab.description, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 14, color: AppTheme.cyan.withOpacity(0.5)),
                      const SizedBox(width: 6),
                      Text(lab.time, style: TextStyle(color: AppTheme.cyan.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0);
      },
    );
  }

  
  Widget _buildProjectDetail() {
    if (_selectedLab == null) return const Center(child: Text("Error loading lab"));
    final lab = _selectedLab!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rocket_launch, color: AppTheme.purple, size: 20),
              const SizedBox(width: 12),
              const Text("LAB ASSIGNMENT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          _buildConnectionGuide(lab),
          const SizedBox(height: 32),
          _buildCodeSnippet(lab),
          const SizedBox(height: 40),
        ],
      ),
    ).animate().fadeIn();
  }

  
  Widget _buildConnectionSimulation() {
    final lab = _selectedLab!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.cyan.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                const Icon(Icons.hub, color: AppTheme.cyan, size: 48),
                const SizedBox(height: 16),
                const Text("VIRTUAL BLUEPRINT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 1)),
                const SizedBox(height: 8),
                const Text("Follow the sequence to map the Neural Links correctly.", 
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 14)),
              ],
            ),
          ).animate().scale(),
          const SizedBox(height: 32),
          const Text("STEP-BY-STEP SIMULATION", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.cyan)),
          const SizedBox(height: 16),
          ...lab.connections.asMap().entries.map((e) => _simulationStep(e.key + 1, e.value)).toList(),
          const SizedBox(height: 40),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(16)),
            child: const Center(child: Text("SIMULATION VERIFIED", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2))),
          ),
        ],
      ),
    );
  }

  Widget _simulationStep(int step, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: Text("$step", style: const TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(data['desc'], style: const TextStyle(color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 12),
                Container(
                  height: 4, width: double.infinity,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(2)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1.0, 
                    child: Container(decoration: BoxDecoration(color: AppTheme.cyan, borderRadius: BorderRadius.circular(2))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (step * 200).ms).slideX(begin: 0.1, end: 0);
  }

  
  Widget _buildLabHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.cyan.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.biotech, color: AppTheme.cyan, size: 32),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("CORE OBJECTIVE", style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 4),
                Text("Complete ${widget.component.name} modules to gain practical mastery.", 
                     style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionGuide(_LabContent lab) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("NEURAL LINK: WIRING", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        ...lab.connections.asMap().entries.map((e) => _connectionStep(e.key + 1, e.value['title'], e.value['desc'], e.value['icon'])).toList(),
      ],
    );
  }

  Widget _connectionStep(int step, String title, String desc, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: Text("$step", style: const TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
          Icon(icon, color: Colors.white10, size: 24),
        ],
      ),
    );
  }

  Widget _buildCodeSnippet(_LabContent lab) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("FIRMWARE CODE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
          child: Text(lab.code, style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12)),
        ),
      ],
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.3))),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  
  List<_LabContent> _getAllLabs() {
    final id = widget.component.id.toLowerCase();
    
    if (id.contains('servo')) {
      return [
        _LabContent(
          title: "Precision Sweep",
          description: "Program a servo to sweep through its full 180-degree range to build robotic scanners.",
          difficulty: "NOVICE", time: "10 MIN",
          connections: [
            {"title": "VCC Matrix", "desc": "RED wire to 5V pin.", "icon": Icons.power},
            {"title": "Ground Link", "desc": "BROWN wire to GND pin.", "icon": Icons.cable},
            {"title": "PWM Controller", "desc": "ORANGE wire to Digital Pin 9.", "icon": Icons.settings_input_component},
          ],
          code: "#include <Servo.h>\nServo s;\nvoid setup() { s.attach(9); }\nvoid loop() {\n  for(int p=0; p<=180; p++){ s.write(p); delay(15); }\n}",
        ),
        _LabContent(
          title: "Serial Angle Hub",
          description: "Control the servo position directly via Serial Monitor commands.",
          difficulty: "INTERMEDIATE", time: "15 MIN",
          connections: [
            {"title": "Standard Link", "desc": "Wired the same as 'Sweep' protocol.", "icon": Icons.hub},
            {"title": "Serial Sync", "desc": "Connect USB for data transmission.", "icon": Icons.usb},
          ],
          code: "#include <Servo.h>\nServo s;\nvoid setup() { s.attach(9); Serial.begin(9600); }\nvoid loop() {\n  if(Serial.available() > 0) {\n    int pos = Serial.parseInt();\n    s.write(pos);\n  }\n}",
        ),
        _LabContent(
          title: "Knob Interactive",
          description: "Map a potentiometer's analog input to the servo's angular position.",
          difficulty: "EXPERT", time: "25 MIN",
          connections: [
            {"title": "Servo Path", "desc": "Signal to Pin 9, VCC/GND to Rails.", "icon": Icons.settings_input_component},
            {"title": "Knob Link", "desc": "Potentiometer Output to Analog A0.", "icon": Icons.radio_button_checked},
          ],
          code: "#include <Servo.h>\nServo s; \nvoid setup() { s.attach(9); }\nvoid loop() {\n  int val = analogRead(A0);\n  val = map(val, 0, 1023, 0, 180);\n  s.write(val);\n  delay(15);\n}",
        ),
      ];
    }
    
    if (id.contains('arduino_uno')) {
      return [
        _LabContent(
          title: "Blink Protocol",
          description: "Master digital output by pulsing the onboard LED.",
          difficulty: "NOVICE", time: "5 MIN",
          connections: [{"title": "USB Link", "desc": "Connect to PC for power.", "icon": Icons.usb}],
          code: "void setup() { pinMode(LED_BUILTIN, OUTPUT); }\nvoid loop() { digitalWrite(LED_BUILTIN, HIGH); delay(1000); }",
        ),
        _LabContent(
          title: "SOS Matrix",
          description: "Create an emergency SOS light pattern using delay variations.",
          difficulty: "INTERMEDIATE", time: "10 MIN",
          connections: [{"title": "Signal Path", "desc": "Uses internal Pin 13.", "icon": Icons.flash_on}],
          code: "void loop() {\n  // SOS code logic here\n}",
        ),
      ];
    }

    // Default Fallback
    return [
      _LabContent(
        title: "General Module",
        description: "Learn basic interfacing for ${widget.component.name}.",
        difficulty: "NOVICE", time: "5 MIN",
        connections: [
          {"title": "VCC", "desc": "Power terminal to 5V rail.", "icon": Icons.power},
          {"title": "GND", "desc": "Common ground link.", "icon": Icons.cable},
        ],
        code: "void setup() { pinMode(13, OUTPUT); }",
      ),
    ];
  }
}

class _LabContent {
  final String title;
  final String description;
  final String difficulty;
  final String time;
  final List<Map<String, dynamic>> connections;
  final String code;

  _LabContent({
    required this.title,
    required this.description,
    required this.difficulty,
    required this.time,
    required this.connections,
    required this.code,
  });
}
