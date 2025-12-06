import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

class ARNavigationScreen extends StatefulWidget {
  final String destination;
  final String startLocation;
  
  const ARNavigationScreen({
    Key? key,
    required this.destination,
    required this.startLocation,
  }) : super(key: key);
  
  @override
  _ARNavigationScreenState createState() => _ARNavigationScreenState();
}

class _ARNavigationScreenState extends State<ARNavigationScreen> {
  late ARSessionManager arSessionManager;
  late ARObjectManager arObjectManager;
  late FlutterTts tts;
  bool isNavigating = true;
  int currentStep = 1;
  List<String> instructions = [
    "Walk straight ahead",
    "Turn right at the corridor",
    "Continue to your destination",
    "You have arrived"
  ];
  
  @override
  void initState() {
    super.initState();
    tts = FlutterTts();
    _initializeTTS();
  }
  
  void _initializeTTS() async {
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.9);
    await tts.awaitSpeakCompletion(true);
    
    // Start navigation instructions
    Future.delayed(Duration(seconds: 2), () {
      _speakInstructions();
    });
  }
  
  void _speakInstructions() async {
    if (!isNavigating) return;
    
    for (int i = 0; i < instructions.length; i++) {
      if (!isNavigating) break;
      
      setState(() {
        currentStep = i + 1;
      });
      
      await tts.speak(instructions[i]);
      
      // Add AR arrow direction based on step
      if (i < instructions.length - 1) {
        _updateARDirection(i);
      }
      
      // Wait before next instruction
      if (i < instructions.length - 1) {
        await Future.delayed(Duration(seconds: 5));
      } else {
        // Last instruction - arrival
        _showArrivalNotification();
      }
    }
  }
  
  void _updateARDirection(int stepIndex) {
    // For demo: Change arrow direction based on step
    double rotationY = 0.0;
    
    if (stepIndex == 0) rotationY = 0.0; // Straight
    if (stepIndex == 1) rotationY = 1.5; // Turn right
    
    // In real app, you'd update the AR arrow rotation
    print("Updating AR arrow direction: $rotationY");
  }
  
  void _showArrivalNotification() {
    isNavigating = false;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.green, size: 30),
            SizedBox(width: 10),
            Text(
              "🎉 Destination Reached!",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "You have successfully arrived at:",
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 10),
            Text(
              widget.destination,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 20),
            Icon(Icons.check_circle, color: Colors.green, size: 60),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to home
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text("FINISH NAVIGATION"),
          ),
        ],
      ),
    );
    
    // Speak arrival
    tts.speak("You have arrived at ${widget.destination}. Navigation complete.");
  }
  
  void onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) {
    this.arSessionManager = arSessionManager;
    this.arObjectManager = arObjectManager;
    
    // Configure AR session
    arSessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      customPlaneTexturePath: "Images/triangle.png",
      showWorldOrigin: true,
      handleTaps: false,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("AR Navigation"),
        backgroundColor: Colors.blue,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            isNavigating = false;
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          // AR Camera View
          ARView(
            onARViewCreated: onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontal,
          ),
          
          // Overlay UI
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text(
                    "AR Navigation Active",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "From: ${widget.startLocation}",
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            "To: ${widget.destination}",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Step $currentStep/4",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Controls
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text(
                    instructions[currentStep - 1],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Voice Controls
                      ElevatedButton.icon(
                        icon: Icon(Icons.volume_up, size: 20),
                        label: Text("Repeat"),
                        onPressed: () {
                          if (currentStep <= instructions.length) {
                            tts.speak(instructions[currentStep - 1]);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      
                      // Stop Navigation
                      ElevatedButton.icon(
                        icon: Icon(Icons.stop, size: 20),
                        label: Text("Stop"),
                        onPressed: () {
                          isNavigating = false;
                          tts.stop();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Direction Indicator (Simulated AR Arrow)
          if (isNavigating)
            Positioned(
              top: MediaQuery.of(context).size.height / 2 - 50,
              left: MediaQuery.of(context).size.width / 2 - 50,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                ),
                child: Icon(
                  currentStep == 2 ? Icons.turn_right : Icons.arrow_upward,
                  size: 80,
                  color: Colors.green.withOpacity(0.8),
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    tts.stop();
    isNavigating = false;
    super.dispose();
  }
}