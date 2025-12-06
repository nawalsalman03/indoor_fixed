// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter_tts/flutter_tts.dart';

// class ARNavigationSimple extends StatefulWidget {
//   final String destination;
//   final String startLocation;
  
//   const ARNavigationSimple({
//     Key? key,
//     required this.destination,
//     required this.startLocation,
//   }) : super(key: key);
  
//   @override
//   _ARNavigationSimpleState createState() => _ARNavigationSimpleState();
// }

// class _ARNavigationSimpleState extends State<ARNavigationSimple> with SingleTickerProviderStateMixin {
//   late CameraController _cameraController;
//   late FlutterTts _tts;
//   bool _isCameraInitialized = false;
//   bool _isNavigating = true;
//   int _currentStep = 0;
  
//   final List<Map<String, dynamic>> _navigationSteps = [
//     {
//       'instruction': 'Start walking straight ahead',
//       'icon': Icons.arrow_upward,
//       'distance': '15 meters',
//       'duration': 5,
//       'voice': 'Start walking straight ahead for 15 meters'
//     },
//     {
//       'instruction': 'Turn right at the corridor',
//       'icon': Icons.turn_right,
//       'distance': 'Right turn',
//       'duration': 3,
//       'voice': 'Turn right at the corridor'
//     },
//     {
//       'instruction': 'Continue straight to destination',
//       'icon': Icons.arrow_upward,
//       'distance': '10 meters',
//       'duration': 4,
//       'voice': 'Continue straight for 10 meters'
//     },
//     {
//       'instruction': 'You have arrived!',
//       'icon': Icons.flag,
//       'distance': 'Destination reached',
//       'duration': 2,
//       'voice': 'You have arrived at your destination'
//     }
//   ];
  
//   late AnimationController _animationController;
//   late Animation<double> _animation;
  
//   @override
//   void initState() {
//     super.initState();
//     _initializeCamera();
//     _initializeTTS();
//     _initializeAnimations();
//   }
  
//   void _initializeCamera() async {
//     try {
//       final cameras = await availableCameras();
//       final firstCamera = cameras.firstWhere(
//         (camera) => camera.lensDirection == CameraLensDirection.back,
//         orElse: () => cameras.first,
//       );
      
//       _cameraController = CameraController(
//         firstCamera,
//         ResolutionPreset.medium,
//       );
      
//       await _cameraController.initialize();
      
//       if (mounted) {
//         setState(() {
//           _isCameraInitialized = true;
//         });
//       }
      
//       // Start navigation after camera is ready
//       _startNavigation();
      
//     } catch (e) {
//       print('Camera initialization error: $e');
//       // If camera fails, still start navigation with fallback UI
//       _startNavigation();
//     }
//   }
  
//   void _initializeTTS() async {
//     _tts = FlutterTts();
//     await _tts.setLanguage("en-US");
//     await _tts.setSpeechRate(0.85);
//     await _tts.setVolume(1.0);
//   }
  
//   void _initializeAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat(reverse: true);
    
//     _animation = Tween<double>(begin: -10, end: 10).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeInOut,
//       ),
//     );
//   }
  
//   void _startNavigation() async {
//     await Future.delayed(Duration(seconds: 2));
    
//     for (int i = 0; i < _navigationSteps.length; i++) {
//       if (!_isNavigating) break;
      
//       setState(() {
//         _currentStep = i;
//       });
      
//       // Speak instruction
//       await _tts.speak(_navigationSteps[i]['voice'] as String);
      
//       // Wait for step duration
//       if (i < _navigationSteps.length - 1) {
//         await Future.delayed(Duration(seconds: _navigationSteps[i]['duration'] as int));
//       } else {
//         // Final step - arrival
//         await Future.delayed(Duration(seconds: 2));
//         _showArrivalDialog();
//       }
//     }
//   }
  
//   void _showArrivalDialog() {
//     _isNavigating = false;
//     _animationController.stop();
    
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.celebration, color: Colors.green),
//             SizedBox(width: 10),
//             Text('Destination Reached!', style: TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 60),
//             SizedBox(height: 20),
//             Text(
//               widget.destination,
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 10),
//             Text(
//               'Navigation completed successfully',
//               style: TextStyle(color: Colors.grey),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//         actions: [
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context); // Close dialog
//               Navigator.pop(context); // Return to home
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//               foregroundColor: Colors.white,
//             ),
//             child: Text('Finish Navigation'),
//           ),
//         ],
//       ),
//     );
//   }
  
//   void _repeatInstruction() {
//     if (_currentStep < _navigationSteps.length) {
//       _tts.speak(_navigationSteps[_currentStep]['voice'] as String);
//     }
//   }
  
//   @override
//   Widget build(BuildContext context) {
//     final currentStep = _navigationSteps[_currentStep];
    
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('AR Navigation'),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () {
//             _isNavigating = false;
//             _tts.stop();
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           // Camera Background (or fallback)
//           if (_isCameraInitialized)
//             CameraPreview(_cameraController)
//           else
//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.blue.shade900,
//                     Colors.black,
//                   ],
//                 ),
//               ),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.camera_alt, size: 80, color: Colors.white54),
//                     SizedBox(height: 20),
//                     Text(
//                       'Live Camera View\n(AR Mode)',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(color: Colors.white54, fontSize: 18),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
          
//           // AR Overlay
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.transparent,
//                   Colors.black.withOpacity(0.1),
//                   Colors.black.withOpacity(0.3),
//                 ],
//               ),
//             ),
//           ),
          
//           // Direction Indicator
//           Positioned(
//             top: MediaQuery.of(context).size.height * 0.3,
//             left: 0,
//             right: 0,
//             child: AnimatedBuilder(
//               animation: _animation,
//               builder: (context, child) {
//                 return Transform.translate(
//                   offset: Offset(0, _animation.value),
//                   child: Column(
//                     children: [
//                       Container(
//                         width: 120,
//                         height: 120,
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.6),
//                           shape: BoxShape.circle,
//                           border: Border.all(color: Colors.green, width: 3),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.green.withOpacity(0.3),
//                               blurRadius: 20,
//                               spreadRadius: 5,
//                             ),
//                           ],
//                         ),
//                         child: Icon(
//                           currentStep['icon'] as IconData,
//                           size: 60,
//                           color: Colors.green,
//                         ),
//                       ),
//                       SizedBox(height: 15),
//                       Container(
//                         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.7),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: Colors.blue),
//                         ),
//                         child: Text(
//                           currentStep['distance'] as String,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
          
//           // Navigation Info Panel
//           Positioned(
//             top: 50,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.all(15),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.7),
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: Colors.blue.shade400),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'AR Navigation Active',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Container(
//                         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: Colors.blue,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           'Step ${_currentStep + 1}/${_navigationSteps.length}',
//                           style: TextStyle(color: Colors.white),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Icon(Icons.location_on, color: Colors.green, size: 16),
//                       SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           'To: ${widget.destination}',
//                           style: TextStyle(color: Colors.white, fontSize: 14),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Instruction Panel
//           Positioned(
//             bottom: 150,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.8),
//                 borderRadius: BorderRadius.circular(15),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.blue.withOpacity(0.3),
//                     blurRadius: 15,
//                     spreadRadius: 3,
//                   ),
//                 ],
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.volume_up, color: Colors.blue.shade300),
//                       SizedBox(width: 8),
//                       Text(
//                         'VOICE GUIDANCE',
//                         style: TextStyle(
//                           color: Colors.blue.shade300,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     currentStep['instruction'] as String,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Controls
//           Positioned(
//             bottom: 30,
//             left: 20,
//             right: 20,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 ElevatedButton.icon(
//                   icon: Icon(Icons.replay, size: 20),
//                   label: Text('Repeat'),
//                   onPressed: _repeatInstruction,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade700,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   icon: Icon(Icons.stop, size: 20),
//                   label: Text('Stop'),
//                   onPressed: () {
//                     _isNavigating = false;
//                     _tts.stop();
//                     Navigator.pop(context);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red.shade700,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
//                   ),
//                 ),
//               ],
//             ),
//           ),
          
//           // Progress Bar
//           Positioned(
//             bottom: 100,
//             left: 20,
//             right: 20,
//             child: Container(
//               height: 8,
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: FractionallySizedBox(
//                 alignment: Alignment.centerLeft,
//                 widthFactor: (_currentStep + 1) / _navigationSteps.length,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.blue, Colors.green],
//                     ),
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
  
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _tts.stop();
//     if (_isCameraInitialized) {
//       _cameraController.dispose();
//     }
//     super.dispose();
//   }
// }


import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ARNavigationSimple extends StatefulWidget {
  final String destination;
  final String startLocation;
  
  const ARNavigationSimple({
    Key? key,
    required this.destination,
    required this.startLocation,
  }) : super(key: key);
  
  @override
  _ARNavigationSimpleState createState() => _ARNavigationSimpleState();
}

class _ARNavigationSimpleState extends State<ARNavigationSimple> with SingleTickerProviderStateMixin {
  late CameraController _cameraController;
  late FlutterTts _tts;
  bool _isCameraInitialized = false;
  bool _isNavigating = true;
  int _currentStep = 0;
  
  final List<Map<String, dynamic>> _navigationSteps = [
    {
      'instruction': 'Start walking straight ahead',
      'icon': Icons.arrow_upward,
      'distance': '15 meters',
      'duration': 5,
      'voice': 'Start walking straight ahead for 15 meters'
    },
    {
      'instruction': 'Turn right at the corridor',
      'icon': Icons.turn_right,
      'distance': 'Right turn',
      'duration': 3,
      'voice': 'Turn right at the corridor'
    },
    {
      'instruction': 'Continue straight to destination',
      'icon': Icons.arrow_upward,
      'distance': '10 meters',
      'duration': 4,
      'voice': 'Continue straight for 10 meters'
    },
    {
      'instruction': 'You have arrived!',
      'icon': Icons.flag,
      'distance': 'Destination reached',
      'duration': 2,
      'voice': 'You have arrived at your destination'
    }
  ];
  
  late AnimationController _animationController;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _initializeTTS();
    _initializeAnimations();
  }
  
  void _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      
      _cameraController = CameraController(
        firstCamera,
        ResolutionPreset.medium,
      );
      
      await _cameraController.initialize();
      
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
      
      // Start navigation after camera is ready
      _startNavigation();
      
    } catch (e) {
      print('Camera initialization error: $e');
      // If camera fails, still start navigation with fallback UI
      _startNavigation();
    }
  }
  
  void _initializeTTS() async {
    _tts = FlutterTts();
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.85);
    await _tts.setVolume(1.0);
  }
  
  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }
  
  void _startNavigation() async {
    await Future.delayed(Duration(seconds: 2));
    
    for (int i = 0; i < _navigationSteps.length; i++) {
      if (!_isNavigating) break;
      
      setState(() {
        _currentStep = i;
      });
      
      // Speak instruction
      await _tts.speak(_navigationSteps[i]['voice'] as String);
      
      // Wait for step duration
      if (i < _navigationSteps.length - 1) {
        await Future.delayed(Duration(seconds: _navigationSteps[i]['duration'] as int));
      } else {
        // Final step - arrival
        await Future.delayed(Duration(seconds: 2));
        _showArrivalDialog();
      }
    }
  }
  
  void _showArrivalDialog() {
    _isNavigating = false;
    _animationController.stop();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.green),
            SizedBox(width: 10),
            Text('Destination Reached!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 20),
            Text(
              widget.destination,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              'Navigation completed successfully',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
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
            child: Text('Finish Navigation'),
          ),
        ],
      ),
    );
  }
  
  void _repeatInstruction() {
    if (_currentStep < _navigationSteps.length) {
      _tts.speak(_navigationSteps[_currentStep]['voice'] as String);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final currentStep = _navigationSteps[_currentStep];
    
    return Scaffold(
      appBar: AppBar(
        title: Text('AR Navigation'),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            _isNavigating = false;
            _tts.stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Background (or fallback)
          if (_isCameraInitialized)
            CameraPreview(_cameraController)
          else
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue.shade900,
                    Colors.black,
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt, size: 80, color: Colors.white54),
                    SizedBox(height: 20),
                    Text(
                      'Live Camera View\n(AR Mode)',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          
          // AR Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),
          
          // Direction Indicator
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _animation.value),
                  child: Column(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.green, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          currentStep['icon'] as IconData,
                          size: 60,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(height: 15),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue),
                        ),
                        child: Text(
                          currentStep['distance'] as String,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          // Navigation Info Panel
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue.shade400),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AR Navigation Active',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Step ${_currentStep + 1}/${_navigationSteps.length}',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.green, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'To: ${widget.destination}',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Instruction Panel
          Positioned(
            bottom: 150,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.volume_up, color: Colors.blue.shade300),
                      SizedBox(width: 8),
                      Text(
                        'VOICE GUIDANCE',
                        style: TextStyle(
                          color: Colors.blue.shade300,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    currentStep['instruction'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Controls
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  icon: Icon(Icons.replay, size: 20),
                  label: Text('Repeat'),
                  onPressed: _repeatInstruction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  ),
                ),
                ElevatedButton.icon(
                  icon: Icon(Icons.stop, size: 20),
                  label: Text('Stop'),
                  onPressed: () {
                    _isNavigating = false;
                    _tts.stop();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),
              ],
            ),
          ),
          
          // Progress Bar
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (_currentStep + 1) / _navigationSteps.length,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue, Colors.green],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _tts.stop();
    if (_isCameraInitialized) {
      _cameraController.dispose();
    }
    super.dispose();
  }
}