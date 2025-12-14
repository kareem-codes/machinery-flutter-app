import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

enum CameraMode {
  photo,
  video,
  portrait,
  night,
  panorama,
  pro,
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  FlashMode _flashMode = FlashMode.off;
  int _selectedCameraIndex = 0;
  double _currentZoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  ResolutionPreset _resolutionPreset = ResolutionPreset.high;
  FocusMode _focusMode = FocusMode.auto;
  CameraMode _currentMode = CameraMode.photo;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No cameras available')),
          );
        }
        return;
      }

      await _setupCamera(_selectedCameraIndex);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing camera: $e')),
        );
      }
    }
  }

  Future<void> _setupCamera(int cameraIndex) async {
    if (_controller != null) {
      await _controller!.dispose();
    }

    final camera = _cameras[cameraIndex];
    _controller = CameraController(
      camera,
      _resolutionPreset,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _controller!.initialize();
      await _controller!.setFlashMode(_flashMode);
      await _controller!.setFocusMode(_focusMode);
      
      _minZoom = await _controller!.getMinZoomLevel();
      _maxZoom = await _controller!.getMaxZoomLevel();
      _currentZoom = _minZoom;

      // Apply current mode settings
      _applyModeSettings(_currentMode);

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error setting up camera: $e')),
        );
      }
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }

    try {
      final XFile picture = await _controller!.takePicture();
      if (mounted) {
        Navigator.pop(context, picture.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error taking picture: $e')),
        );
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;

    FlashMode newMode;
    switch (_flashMode) {
      case FlashMode.off:
        newMode = FlashMode.auto;
        break;
      case FlashMode.auto:
        newMode = FlashMode.always;
        break;
      case FlashMode.always:
        newMode = FlashMode.torch;
        break;
      case FlashMode.torch:
        newMode = FlashMode.off;
        break;
    }

    await _controller!.setFlashMode(newMode);
    setState(() {
      _flashMode = newMode;
    });
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    setState(() {
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
      _isInitialized = false;
    });

    await _setupCamera(_selectedCameraIndex);
  }

  Future<void> _changeResolution(ResolutionPreset preset) async {
    setState(() {
      _resolutionPreset = preset;
      _isInitialized = false;
    });
    await _setupCamera(_selectedCameraIndex);
  }

  Future<void> _changeFocusMode(FocusMode mode) async {
    if (_controller == null) return;
    
    await _controller!.setFocusMode(mode);
    setState(() {
      _focusMode = mode;
    });
  }

  IconData _getFlashIcon() {
    switch (_flashMode) {
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.torch:
        return Icons.flashlight_on;
    }
  }

  String _getFlashLabel() {
    switch (_flashMode) {
      case FlashMode.off:
        return 'Off';
      case FlashMode.auto:
        return 'Auto';
      case FlashMode.always:
        return 'On';
      case FlashMode.torch:
        return 'Torch';
    }
  }

  void _showSettingsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Camera Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Resolution', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _buildResolutionChip('Low', ResolutionPreset.low),
                _buildResolutionChip('Medium', ResolutionPreset.medium),
                _buildResolutionChip('High', ResolutionPreset.high),
                _buildResolutionChip('Very High', ResolutionPreset.veryHigh),
                _buildResolutionChip('Ultra High', ResolutionPreset.ultraHigh),
                _buildResolutionChip('Max', ResolutionPreset.max),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Focus Mode', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _buildFocusChip('Auto', FocusMode.auto),
                _buildFocusChip('Locked', FocusMode.locked),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildResolutionChip(String label, ResolutionPreset preset) {
    final isSelected = _resolutionPreset == preset;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        Navigator.pop(context);
        _changeResolution(preset);
      },
    );
  }

  Widget _buildFocusChip(String label, FocusMode mode) {
    final isSelected = _focusMode == mode;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        Navigator.pop(context);
        _changeFocusMode(mode);
      },
    );
  }

  Widget _buildModeButton(String label, CameraMode mode, IconData icon) {
    final isSelected = _currentMode == mode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentMode = mode;
          // Apply mode-specific settings
          _applyModeSettings(mode);
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.yellow : Colors.white70,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.yellow : Colors.white70,
                fontSize: isSelected ? 14 : 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _applyModeSettings(CameraMode mode) async {
    if (_controller == null) return;

    try {
      switch (mode) {
        case CameraMode.photo:
          // Standard photo mode
          await _controller!.setFlashMode(_flashMode);
          await _controller!.setFocusMode(FocusMode.auto);
          break;
        case CameraMode.video:
          // Video mode - turn off flash, use continuous focus
          await _controller!.setFlashMode(FlashMode.off);
          await _controller!.setFocusMode(FocusMode.auto);
          break;
        case CameraMode.portrait:
          // Portrait mode - optimize for close-up
          await _controller!.setFlashMode(FlashMode.auto);
          await _controller!.setFocusMode(FocusMode.auto);
          // Ideally would reduce zoom slightly
          break;
        case CameraMode.night:
          // Night mode - lower ISO simulation
          await _controller!.setFlashMode(FlashMode.off);
          await _controller!.setFocusMode(FocusMode.locked);
          // Would adjust exposure in a real implementation
          break;
        case CameraMode.panorama:
          // Panorama mode
          await _controller!.setFlashMode(FlashMode.off);
          await _controller!.setFocusMode(FocusMode.locked);
          break;
        case CameraMode.pro:
          // Pro mode - manual controls
          await _controller!.setFocusMode(_focusMode);
          break;
      }
    } catch (e) {
      // Settings not supported, continue
    }
  }

  String _getModeDescription() {
    switch (_currentMode) {
      case CameraMode.photo:
        return 'Standard photo mode';
      case CameraMode.video:
        return 'Tap to start/stop recording';
      case CameraMode.portrait:
        return 'Optimized for people and close-ups';
      case CameraMode.night:
        return 'Enhanced low-light capture';
      case CameraMode.panorama:
        return 'Capture wide-angle scenes';
      case CameraMode.pro:
        return 'Manual controls for advanced users';
    }
  }

  String _getModeName() {
    switch (_currentMode) {
      case CameraMode.photo:
        return 'PHOTO';
      case CameraMode.video:
        return 'VIDEO';
      case CameraMode.portrait:
        return 'PORTRAIT';
      case CameraMode.night:
        return 'NIGHT';
      case CameraMode.panorama:
        return 'PANORAMA';
      case CameraMode.pro:
        return 'PRO';
    }
  }

  IconData _getModeIcon() {
    switch (_currentMode) {
      case CameraMode.photo:
        return Icons.camera_alt;
      case CameraMode.video:
        return Icons.videocam;
      case CameraMode.portrait:
        return Icons.person;
      case CameraMode.night:
        return Icons.nightlight;
      case CameraMode.panorama:
        return Icons.panorama;
      case CameraMode.pro:
        return Icons.settings_suggest;
    }
  }

  Future<void> _toggleVideoRecording() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }

    try {
      if (_isRecording) {
        // Stop recording
        await _controller!.stopVideoRecording();
        setState(() {
          _isRecording = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Video recording is not fully supported yet. Only photos can be saved.')),
          );
        }
      } else {
        // Start recording
        await _controller!.startVideoRecording();
        setState(() {
          _isRecording = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error recording video: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_isInitialized
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Stack(
              children: [
                // Camera Preview
                Positioned.fill(
                  child: GestureDetector(
                    onScaleUpdate: (details) async {
                      if (_controller == null) return;
                      
                      double zoom = (_currentZoom * details.scale)
                          .clamp(_minZoom, _maxZoom);
                      
                      await _controller!.setZoomLevel(zoom);
                      setState(() {
                        _currentZoom = zoom;
                      });
                    },
                    onTapUp: (details) async {
                      if (_controller == null) return;

                      final RenderBox renderBox = context.findRenderObject() as RenderBox;
                      final Offset localPosition = renderBox.globalToLocal(details.globalPosition);
                      final double x = localPosition.dx / renderBox.size.width;
                      final double y = localPosition.dy / renderBox.size.height;

                      await _controller!.setFocusPoint(Offset(x, y));
                      await _controller!.setExposurePoint(Offset(x, y));
                    },
                    child: CameraPreview(_controller!),
                  ),
                ),

                // Top Controls
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                              // Mode Badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.yellow.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _getModeIcon(),
                                      size: 16,
                                      color: Colors.black,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _getModeName(),
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.settings, color: Colors.white),
                                onPressed: _showSettingsMenu,
                              ),
                            ],
                          ),
                          // Flash control below
                          Column(
                            children: [
                              IconButton(
                                icon: Icon(_getFlashIcon(), color: Colors.white),
                                onPressed: _toggleFlash,
                              ),
                              Text(
                                _getFlashLabel(),
                                style: const TextStyle(color: Colors.white, fontSize: 10),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Zoom Indicator
                if (_currentZoom > _minZoom)
                  Positioned(
                    top: 120,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_currentZoom.toStringAsFixed(1)}x',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                  ),

                // Bottom Controls with Mode Selector
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Camera Mode Selector at top
                          SizedBox(
                            height: 70,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              children: [
                                _buildModeButton('PHOTO', CameraMode.photo, Icons.camera_alt),
                                _buildModeButton('VIDEO', CameraMode.video, Icons.videocam),
                                _buildModeButton('PORTRAIT', CameraMode.portrait, Icons.person),
                                _buildModeButton('NIGHT', CameraMode.night, Icons.nightlight),
                                _buildModeButton('PANORAMA', CameraMode.panorama, Icons.panorama),
                                _buildModeButton('PRO', CameraMode.pro, Icons.settings_suggest),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Mode description
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _getModeDescription(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Gallery Button (placeholder)
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.white, width: 2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.photo_library, color: Colors.white),
                              ),

                              // Capture Button
                              GestureDetector(
                                onTap: _currentMode == CameraMode.video
                                    ? _toggleVideoRecording
                                    : _takePicture,
                                child: Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _isRecording ? Colors.red : Colors.white,
                                      width: 4,
                                    ),
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: _currentMode == CameraMode.video && _isRecording
                                          ? BoxShape.rectangle
                                          : BoxShape.circle,
                                      color: _isRecording ? Colors.red : Colors.white,
                                      borderRadius: _currentMode == CameraMode.video && _isRecording
                                          ? BorderRadius.circular(4)
                                          : null,
                                    ),
                                  ),
                                ),
                              ),

                              // Switch Camera Button
                              if (_cameras.length > 1)
                                IconButton(
                                  icon: const Icon(
                                    Icons.flip_camera_android,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                  onPressed: _switchCamera,
                                )
                              else
                                const SizedBox(width: 50),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
