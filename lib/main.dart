import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import 'ar_navigation_simple.dart'; // Add this line

void main() {
  runApp(const IndoorNavigatorApp());
}

class IndoorNavigatorApp extends StatelessWidget {
  const IndoorNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EE Building Navigator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? currentLocation;
  String? selectedDestination;
  bool showQRScanner = false;
  
  // CORRECTED EE Building Locations with exact tile positions and sides
  final List<Map<String, dynamic>> locations = [
    {"name": "Male Washroom", "tile": 0, "type": "washroom", "side": "right"},
    {"name": "A1", "tile": 10, "type": "classroom", "side": "right"},
    {"name": "Lab 6", "tile": 14, "type": "lab", "side": "left"},
    {"name": "A2", "tile": 30, "type": "classroom", "side": "right"},
    {"name": "A4", "tile": 33, "type": "classroom", "side": "left"},
    {"name": "A3", "tile": 49, "type": "classroom", "side": "right"},
    {"name": "Faculty Office", "tile": 52, "type": "office", "side": "right"},
    {"name": "Power Systems", "tile": 52, "type": "lab", "side": "right"},
    {"name": "Middle Stairs", "tile": 74, "type": "stairs", "side": "left"},
    {"name": "BCR", "tile": 84, "type": "room", "side": "right"},
    {"name": "A5", "tile": 100, "type": "classroom", "side": "left"},
    {"name": "Engineering Workshop", "tile": 108, "type": "workshop", "side": "right"},
    {"name": "A6", "tile": 120, "type": "classroom", "side": "left"},
    {"name": "Control Lab", "tile": 130, "type": "lab", "side": "right"},
    {"name": "A7", "tile": 132, "type": "classroom", "side": "left"},
    {"name": "Micro Lab", "tile": 137, "type": "lab", "side": "right"},
    {"name": "Stairs", "tile": 150, "type": "stairs", "side": "right"},
    {"name": "Stairs to First Floor", "tile": 160, "type": "stairs", "side": "right"},
    {"name": "Female Washroom", "tile": 168, "type": "washroom", "side": "right"},
    {"name": "A8", "tile": 168, "type": "classroom", "side": "left"},
  ];

  // REAL QR SCANNING FUNCTION
  void handleQRScan(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) return;
    
    final barcode = capture.barcodes.first;
    if (barcode.rawValue == null) return;
    
    final qrData = barcode.rawValue!;
    print('QR Scanned: $qrData');
    
    try {
      // Try to parse JSON
      final data = json.decode(qrData);
      final locationName = data['name'] as String? ?? data['location'] as String?;
      
      if (locationName != null) {
        // Check if location exists
        bool locationExists = locations.any((loc) => loc["name"] == locationName);
        
        if (locationExists) {
          setState(() {
            currentLocation = locationName;
            showQRScanner = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ QR Scanned: $locationName'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        }
      }
    } catch (e) {
      print('JSON parse error: $e');
    }
    
    // If not JSON, try to match location name directly
    for (var loc in locations) {
      if (qrData.contains(loc["name"] as String)) {
        setState(() {
          currentLocation = loc["name"] as String;
          showQRScanner = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ QR Scanned: ${loc["name"]}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }
    }
    
    // If no match
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ QR not recognized. Use format: {"name": "Location Name"}'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  // Calculate REAL walking path with CORRECT logic
  List<Map<String, dynamic>> calculatePath(String start, String end) {
    List<Map<String, dynamic>> path = [];
    
    final startLoc = locations.firstWhere((loc) => loc["name"] == start);
    final endLoc = locations.firstWhere((loc) => loc["name"] == end);
    
    int startTile = startLoc["tile"] as int;
    int endTile = endLoc["tile"] as int;
    String startSide = startLoc["side"] as String;
    String endSide = endLoc["side"] as String;
    
    // Step 1: Start
    path.add({
      "step": 1,
      "name": "Start at $start",
      "instruction": "Begin navigation from $start (${startSide} side)",
      "distance": 0.0,
      "tiles": 0,
      "type": "start",
      "side": startSide,
    });
    
    // If same side and moving forward (deeper into building)
    if (startSide == endSide && endTile > startTile) {
      // Collect all locations on the same side between start and end
      List<Map<String, dynamic>> sameSideLocs = locations
          .where((loc) => 
              loc["side"] == startSide &&
              (loc["tile"] as int) > startTile &&
              (loc["tile"] as int) <= endTile)
          .toList();
      
      sameSideLocs.sort((a, b) => (a["tile"] as int).compareTo(b["tile"] as int));
      
      int stepCount = 2;
      int prevTile = startTile;
      
      for (var loc in sameSideLocs) {
        int tileDist = (loc["tile"] as int) - prevTile;
        double meterDist = tileDist * 0.9144;
        
        path.add({
          "step": stepCount,
          "name": "Pass ${loc["name"]}",
          "instruction": "Continue straight, ${loc["name"]} is on your ${startSide}",
          "distance": meterDist,
          "tiles": tileDist,
          "type": "pass",
          "side": startSide,
        });
        
        prevTile = loc["tile"] as int;
        stepCount++;
      }
      
      // Final destination
      int finalTileDist = endTile - prevTile;
      if (finalTileDist > 0) {
        path.add({
          "step": stepCount,
          "name": "Arrive at $end",
          "instruction": "Your destination $end is on ${endSide} side",
          "distance": finalTileDist * 0.9144,
          "tiles": finalTileDist,
          "type": "destination",
          "side": endSide,
        });
      }
      
    } 
    // If same side but moving backward (toward entrance)
    else if (startSide == endSide && endTile < startTile) {
      List<Map<String, dynamic>> sameSideLocs = locations
          .where((loc) => 
              loc["side"] == startSide &&
              (loc["tile"] as int) < startTile &&
              (loc["tile"] as int) >= endTile)
          .toList();
      
      sameSideLocs.sort((a, b) => (b["tile"] as int).compareTo(a["tile"] as int));
      
      int stepCount = 2;
      int prevTile = startTile;
      
      for (var loc in sameSideLocs) {
        int tileDist = prevTile - (loc["tile"] as int);
        double meterDist = tileDist * 0.9144;
        
        path.add({
          "step": stepCount,
          "name": "Pass ${loc["name"]}",
          "instruction": "Head back toward entrance, passing ${loc["name"]} on ${startSide}",
          "distance": meterDist,
          "tiles": tileDist,
          "type": "pass",
          "side": startSide,
        });
        
        prevTile = loc["tile"] as int;
        stepCount++;
      }
      
      // Final destination
      int finalTileDist = prevTile - endTile;
      if (finalTileDist > 0) {
        path.add({
          "step": stepCount,
          "name": "Arrive at $end",
          "instruction": "Your destination $end is on ${endSide} side",
          "distance": finalTileDist * 0.9144,
          "tiles": finalTileDist,
          "type": "destination",
          "side": endSide,
        });
      }
    }
    // Different sides - need to cross at nearest point
    else {
      // Find best crossing point (Middle Stairs at tile 74)
      int crossTile = 74;
      String crossPoint = "Middle Stairs";
      
      // Go to crossing point first
      int toCrossTiles = (crossTile - startTile).abs();
      path.add({
        "step": 2,
        "name": "Walk to $crossPoint",
        "instruction": "Walk to $crossPoint to cross corridor",
        "distance": toCrossTiles * 0.9144,
        "tiles": toCrossTiles,
        "type": "walk",
        "side": startSide,
      });
      
      // Cross corridor
      path.add({
        "step": 3,
        "name": "Cross Corridor",
        "instruction": "Cross from ${startSide} side to ${endSide} side",
        "distance": 5.0, // Approx 5m to cross
        "tiles": 5,
        "type": "cross",
        "side": "center",
      });
      
      // Continue to destination
      int crossToDestTiles = (endTile - crossTile).abs();
      path.add({
        "step": 4,
        "name": "Continue to $end",
        "instruction": "Continue on ${endSide} side to your destination",
        "distance": crossToDestTiles * 0.9144,
        "tiles": crossToDestTiles,
        "type": "walk",
        "side": endSide,
      });
      
      // Arrive
      path.add({
        "step": 5,
        "name": "Arrive at $end",
        "instruction": "Your destination $end is on ${endSide} side",
        "distance": 0.0,
        "tiles": 0,
        "type": "destination",
        "side": endSide,
      });
    }
    
    return path;
  }

  @override
  Widget build(BuildContext context) {
    // Show QR Scanner if active
    if (showQRScanner) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Scan QR Code'),
          backgroundColor: Colors.blue,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => showQRScanner = false),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: MobileScanner(
                onDetect: handleQRScan,
                controller: MobileScannerController(
                  detectionSpeed: DetectionSpeed.normal,
                  facing: CameraFacing.back,
                  torchEnabled: false,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.black87,
              child: const Column(
                children: [
                  Text(
                    'Point camera at QR code',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'QR Format: {"name": "Location Name"}',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Example: {"name": "Male Washroom"}',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('EE Building Navigator'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 3,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.architecture, size: 40, color: Colors.blue),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EE BUILDING NAVIGATOR',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            Text(
                              'Ground Floor - Real Navigation',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Current Location Display
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'CURRENT LOCATION',
                            style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentLocation ?? 'Not scanned yet',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (currentLocation != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: locations.firstWhere((loc) => loc["name"] == currentLocation)["side"] == "right"
                                    ? Colors.blue.shade100
                                    : Colors.green.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${locations.firstWhere((loc) => loc["name"] == currentLocation)["side"]} side • Tile ${locations.firstWhere((loc) => loc["name"] == currentLocation)["tile"]}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // QR Scan Button
                    ElevatedButton.icon(
                      icon: const Icon(Icons.qr_code_scanner, size: 24),
                      label: const Text('SCAN QR CODE', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 55),
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          showQRScanner = true;
                        });
                      },
                    ),
                    

                    // In your navigation buttons section, add:
                    const SizedBox(height: 10),

                    ElevatedButton.icon(
                      icon: Icon(Icons.camera_alt, size: 24),
                      label: Text("START AR NAVIGATION", style: TextStyle(fontSize: 16)),
                      onPressed: currentLocation != null && selectedDestination != null
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ARNavigationSimple(
                                    destination: selectedDestination!,
                                    startLocation: currentLocation!,
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 3,
                      ),
                    ),
                    const SizedBox(height: 15),
                    
                    // Test QR Info
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Test QR Codes (for demo):',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          SizedBox(height: 6),
                          Text('• {"name": "Male Washroom"}', style: TextStyle(fontSize: 11)),
                          Text('• {"name": "Lab 6"}', style: TextStyle(fontSize: 11)),
                          Text('• {"name": "A8"}', style: TextStyle(fontSize: 11)),
                          Text('• {"name": "Female Washroom"}', style: TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Destination Selection
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.flag, color: Colors.red, size: 24),
                        SizedBox(width: 10),
                        Text(
                          'SELECT DESTINATION',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Choose where you want to go:', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedDestination,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        hintText: 'Select destination room/lab',
                        prefixIcon: const Icon(Icons.location_searching, color: Colors.blue),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      items: locations.map<DropdownMenuItem<String>>((location) {
                        final side = location["side"] as String;
                        final tile = location["tile"] as int;
                        final type = location["type"] as String;
                        
                        return DropdownMenuItem<String>(
                          value: location["name"] as String,
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: side == "right" ? Colors.blue : Colors.green,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    side == "right" ? "R" : "L",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      location["name"] as String,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$type • Tile $tile • ${side == "right" ? "Right Side" : "Left Side"}',
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          selectedDestination = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Navigation Button
            ElevatedButton(
              onPressed: currentLocation != null && selectedDestination != null
                  ? () {
                      final path = calculatePath(currentLocation!, selectedDestination!);
                      
                      // Calculate totals
                      double totalMeters = 0;
                      int totalTiles = 0;
                      for (var step in path) {
                        totalMeters += step["distance"] as double;
                        totalTiles += step["tiles"] as int;
                      }
                      final estimatedMinutes = (totalMeters / 1.4 / 60).toStringAsFixed(1);
                      
                      // Get start and end sides
                      final startLoc = locations.firstWhere((loc) => loc["name"] == currentLocation);
                      final endLoc = locations.firstWhere((loc) => loc["name"] == selectedDestination);
                      
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Row(
                            children: [
                              Icon(Icons.directions, color: Colors.blue),
                              SizedBox(width: 10),
                              Text('Navigation Instructions', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          content: SizedBox(
                            width: double.maxFinite,
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Summary Card
                                  Card(
                                    color: Colors.blue.shade50,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on, size: 20, color: Colors.blue),
                                              const SizedBox(width: 10),
                                              const Text('From:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                              const SizedBox(width: 10),
                                              Expanded(child: Text(currentLocation!, style: const TextStyle(fontSize: 14))),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                decoration: BoxDecoration(
                                                  color: startLoc["side"] == "right" ? Colors.blue : Colors.green,
                                                  borderRadius: BorderRadius.circular(15),
                                                ),
                                                child: Text(
                                                  startLoc["side"] == "right" ? "Right" : "Left",
                                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              const Icon(Icons.flag, size: 20, color: Colors.red),
                                              const SizedBox(width: 10),
                                              const Text('To:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                              const SizedBox(width: 10),
                                              Expanded(child: Text(selectedDestination!, style: const TextStyle(fontSize: 14))),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                decoration: BoxDecoration(
                                                  color: endLoc["side"] == "right" ? Colors.blue : Colors.green,
                                                  borderRadius: BorderRadius.circular(15),
                                                ),
                                                child: Text(
                                                  endLoc["side"] == "right" ? "Right" : "Left",
                                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          const Divider(height: 1, color: Colors.grey),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text('Total Distance:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                                                  SizedBox(height: 4),
                                                  Text('Estimated Time:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    '${totalMeters.toStringAsFixed(1)} m ($totalTiles tiles)',
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '$estimatedMinutes minutes',
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          if (startLoc["side"] != endLoc["side"]) ...[
                                            const SizedBox(height: 12),
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: Colors.orange.shade50,
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: Colors.orange.shade200),
                                              ),
                                              child: const Row(
                                                children: [
                                                  Icon(Icons.compare_arrows, size: 20, color: Colors.orange),
                                                  SizedBox(width: 10),
                                                  Expanded(
                                                    child: Text(
                                                      'Route includes corridor crossing at Middle Stairs (Tile 74)',
                                                      style: TextStyle(fontSize: 13),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                  
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Step-by-Step Instructions:',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  
                                  // Steps List
                                  ...path.asMap().entries.map((entry) {
                                    var step = entry.value;
                                    
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: _getStepColor(step["type"] as String),
                                              borderRadius: BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.1),
                                                  blurRadius: 2,
                                                  offset: const Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Text(
                                                '${step["step"]}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  step["name"] as String,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  step["instruction"] as String,
                                                  style: const TextStyle(fontSize: 13, color: Color(0xFF616161)),
                                                ),
                                                if ((step["distance"] as double) > 0) ...[
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${(step["distance"] as double).toStringAsFixed(1)} meters (${step["tiles"]} tiles)',
                                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  
                                  const SizedBox(height: 20),
                                  
                                  // Building Layout Info
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'EE Building Layout Notes:',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                        SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.square, color: Colors.blue, size: 16),
                                            SizedBox(width: 8),
                                            Text('Right Side: Washrooms, A1-A3, Faculty Office, Labs'),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(Icons.square, color: Colors.green, size: 16),
                                            SizedBox(width: 8),
                                            Text('Left Side: Lab 6, A4-A7, A8, Middle Stairs'),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(Icons.stairs, color: Colors.orange, size: 16),
                                            SizedBox(width: 8),
                                            Text('Middle Stairs (Tile 74): Main corridor crossing point'),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(Icons.square_foot, color: Colors.grey, size: 16),
                                            SizedBox(width: 8),
                                            Text('1 tile = 36 inches = 0.9144 meters'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('CLOSE', style: TextStyle(color: Colors.grey)),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('🚀 Navigation started! Follow the instructions.'),
                                    backgroundColor: Colors.green,
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.navigation, size: 20),
                                  SizedBox(width: 6),
                                  Text('START'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: currentLocation != null && selectedDestination != null
                    ? Colors.green
                    : Colors.grey.shade400,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 3,
              ),
              child: const Text(
                'GET NAVIGATION INSTRUCTIONS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            
            const SizedBox(height: 25),
            
            // Building Layout Visualization
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.map, color: Colors.blue, size: 24),
                        SizedBox(width: 10),
                        Text(
                          'EE BUILDING LAYOUT',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text('Ground Floor - Tile-based positioning', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 15),
                    
                    // Simple Layout Diagram
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade50,
                      ),
                      child: Stack(
                        children: [
                          // Corridor
                          Positioned(
                            left: 120,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              width: 60,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: RotatedBox(
                                  quarterTurns: 1,
                                  child: Text(
                                    'MAIN CORRIDOR',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          
                          // Right Side Rooms
                          Positioned(
                            left: 20,
                            top: 20,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildRoomBox("Male Washroom", 0, Colors.blue),
                                _buildRoomBox("A1", 10, Colors.blue),
                                _buildRoomBox("A2", 30, Colors.blue),
                                _buildRoomBox("A3", 49, Colors.blue),
                                _buildRoomBox("Faculty Office", 52, Colors.blue),
                                _buildRoomBox("BCR", 84, Colors.blue),
                                _buildRoomBox("Eng Workshop", 108, Colors.blue),
                                _buildRoomBox("Control Lab", 130, Colors.blue),
                                _buildRoomBox("Micro Lab", 137, Colors.blue),
                                _buildRoomBox("Stairs", 150, Colors.blue),
                                _buildRoomBox("Stairs 1F", 160, Colors.blue),
                                _buildRoomBox("Female Washroom", 168, Colors.blue),
                              ],
                            ),
                          ),
                          
                          // Left Side Rooms
                          Positioned(
                            right: 20,
                            top: 30,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildRoomBox("Lab 6", 14, Colors.green),
                                _buildRoomBox("A4", 33, Colors.green),
                                _buildRoomBox("Middle Stairs", 74, Colors.orange),
                                _buildRoomBox("A5", 100, Colors.green),
                                _buildRoomBox("A6", 120, Colors.green),
                                _buildRoomBox("A7", 132, Colors.green),
                                _buildRoomBox("A8", 168, Colors.green),
                              ],
                            ),
                          ),
                          
                          // Tile Number Labels
                          Positioned(
                            left: 140,
                            bottom: 10,
                            child: const Text(
                              '← Tile numbers increase →',
                              style: TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    // Legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          children: [
                            Container(width: 12, height: 12, color: Colors.blue, margin: const EdgeInsets.only(right: 6)),
                            const Text('Right Side', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        Row(
                          children: [
                            Container(width: 12, height: 12, color: Colors.green, margin: const EdgeInsets.only(right: 6)),
                            const Text('Left Side', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        Row(
                          children: [
                            Container(width: 12, height: 12, color: Colors.orange, margin: const EdgeInsets.only(right: 6)),
                            const Text('Cross Point', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRoomBox(String name, int tile, Color color) {
    return Container(
      width: 80,
      height: 24,
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          name,
          style: TextStyle(
            fontSize: 9,
            color: color,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
  
  Color _getStepColor(String type) {
    switch (type) {
      case "start":
        return Colors.green;
      case "destination":
        return Colors.red;
      case "cross":
        return Colors.orange;
      case "walk":
        return Colors.blue;
      case "pass":
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
