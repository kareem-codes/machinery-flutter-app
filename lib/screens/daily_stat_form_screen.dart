import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/daily_stats_provider.dart';
import '../providers/machines_provider.dart';
import '../models/daily_stat.dart';
import '../config/app_theme.dart';

class DailyStatFormScreen extends StatefulWidget {
  final DailyStat? stat;

  DailyStatFormScreen({this.stat});

  @override
  State<DailyStatFormScreen> createState() => _DailyStatFormScreenState();
}

class _DailyStatFormScreenState extends State<DailyStatFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  int? _selectedMachineId;
  DateTime _selectedDate = DateTime.now();
  String _calculatedDay = '';
  int _operatingHours = 8;
  late TextEditingController _companyController;
  late TextEditingController _notesController;
  late TextEditingController _messageController;
  String? _selectedLocation;
  List<String> _imagePaths = [];
  bool _isLoading = false;

  final List<String> _locations = [
    'بيزمنت',
    'ارضي منخفض',
    'ارضي',
    'اول علوي',
    'ثاني علوي',
  ];

  @override
  void initState() {
    super.initState();
    _companyController = TextEditingController(text: widget.stat?.company ?? '');
    _notesController = TextEditingController(text: widget.stat?.notes ?? '');
    _messageController = TextEditingController(text: widget.stat?.message ?? '');
    
    if (widget.stat != null) {
      _selectedMachineId = widget.stat!.machineId;
      _selectedDate = widget.stat!.date;
      _operatingHours = widget.stat!.operatingHours;
      _selectedLocation = widget.stat!.location;
      _imagePaths = List.from(widget.stat!.images);
    }
    
    _updateDay();
  }

  @override
  void dispose() {
    _companyController.dispose();
    _notesController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _updateDay() {
    setState(() {
      _calculatedDay = DateFormat.EEEE('ar').format(_selectedDate);
    });
  }

  Future<void> _pickImages() async {
    final source = await _showImageSourceDialog();
    if (source == null) return;

    final picker = ImagePicker();
    final appDir = await getApplicationDocumentsDirectory();
    final statsDir = Directory('${appDir.path}/daily_stats');
    if (!await statsDir.exists()) {
      await statsDir.create(recursive: true);
    }

    if (source == ImageSource.camera) {
      // Single image from camera
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (pickedFile != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(pickedFile.path)}';
        final savedImage = await File(pickedFile.path).copy('${statsDir.path}/$fileName');
        
        setState(() {
          _imagePaths.add(savedImage.path);
        });
      }
    } else {
      // Multiple images from gallery
      final pickedFiles = await picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFiles.isNotEmpty) {
        for (var pickedFile in pickedFiles) {
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(pickedFile.path)}';
          final savedImage = await File(pickedFile.path).copy('${statsDir.path}/$fileName');
          
          setState(() {
            _imagePaths.add(savedImage.path);
          });
        }
      }
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return showDialog<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                subtitle: const Text('Take a single photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                subtitle: const Text('Select multiple photos'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  void _removeImage(int index) {
    setState(() {
      _imagePaths.removeAt(index);
    });
  }

  Future<void> _shareToWhatsApp(DailyStat stat) async {
    try {
      final List<XFile> files = [];
      
      for (var imagePath in stat.images) {
        if (File(imagePath).existsSync()) {
          files.add(XFile(imagePath));
        }
      }

      final message = stat.message ?? '';

      if (files.isNotEmpty && message.isNotEmpty) {
        await Clipboard.setData(ClipboardData(text: message));
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم نسخ الرسالة - الصق في واتساب بعد اختيار الصور'),
            duration: Duration(seconds: 3),
          ),
        );
        
        await Future.delayed(Duration(milliseconds: 500));
        await Share.shareXFiles(files);
      } else if (files.isNotEmpty) {
        await Share.shareXFiles(files);
      } else if (message.isNotEmpty) {
        await Share.share(message);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل المشاركة: $e')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMachineId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى اختيار المعدة')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final stat = DailyStat(
      id: widget.stat?.id,
      machineId: _selectedMachineId!,
      date: _selectedDate,
      day: _calculatedDay,
      operatingHours: _operatingHours,
      isOperational: _operatingHours > 0,
      company: _companyController.text.isEmpty ? null : _companyController.text,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      message: _messageController.text.isEmpty ? null : _messageController.text,
      images: _imagePaths,
      location: _selectedLocation,
      createdAt: widget.stat?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final bool isNewRecord = widget.stat == null;
      
      if (isNewRecord) {
        await context.read<DailyStatsProvider>().addDailyStat(stat);
      } else {
        await context.read<DailyStatsProvider>().updateDailyStat(stat);
      }

      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isNewRecord
              ? 'تم إضافة اليومية بنجاح'
              : 'تم تحديث اليومية بنجاح'),
        ),
      );
      
      if (isNewRecord) {
        await _shareToWhatsApp(stat);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child:  AppBar(centerTitle: false,
            title: Text(
              widget.stat == null ? 'إضافة إحصائية' : 'تعديل إحصائية',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Main Info Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.info_outline,
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'المعلومات الأساسية',
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Machine Dropdown
                  Consumer<MachinesProvider>(
                    builder: (context, provider, child) {
                      return DropdownButtonFormField<int>(
                        value: _selectedMachineId,
                        decoration: InputDecoration(
                          labelText: 'المعدة *',
                          prefixIcon: Icon(
                            Icons.forklift,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        items: provider.machines.map((machine) {
                          return DropdownMenuItem(
                            value: machine.id,
                            child: Text(machine.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedMachineId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'هذا الحقل مطلوب';
                          }
                          return null;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Date Picker
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setState(() {
                          _selectedDate = date;
                          _updateDay();
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'التاريخ *',
                        prefixIcon: Icon(
                          Icons.calendar_today,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                          Icon(Icons.arrow_drop_down, color: AppTheme.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Day (Read-only)
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'اليوم',
                      prefixIcon: Icon(
                        Icons.today,
                        color: AppTheme.secondaryColor,
                      ),
                      enabled: false,
                    ),
                    child: Text(
                      _calculatedDay,
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Operating Hours
                  DropdownButtonFormField<int>(
                    value: _operatingHours,
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.access_time,
                        color: AppTheme.successColor,
                      ),
                      labelText: 'ساعات التشغيل *',
                    ),
                    items: List.generate(9, (index) => index).map((hour) {
                      return DropdownMenuItem(
                        value: hour,
                        child: Text('$hour ساعة'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _operatingHours = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Company
                  TextFormField(
                    controller: _companyController,
                    decoration: InputDecoration(
                      labelText: 'الشركة',
                      prefixIcon: Icon(Icons.business, color: AppTheme.accentColor),
                      hintText: 'اختياري',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Location
                  DropdownButtonFormField<String>(
                    value: _selectedLocation,
                    decoration: InputDecoration(
                      labelText: 'الموقع *',
                      prefixIcon: Icon(Icons.location_on, color: AppTheme.errorColor),
                    ),
                    items: _locations.map((location) {
                      return DropdownMenuItem(
                        value: location,
                        child: Text(location),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedLocation = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'هذا الحقل مطلوب';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Notes Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.note_outlined, color: AppTheme.accentColor),
                      const SizedBox(width: 12),
                      Text(
                        'ملاحظات ورسائل',
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Notes
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'ملاحظات',
                      prefixIcon: Icon(Icons.notes, color: AppTheme.textSecondary),
                      hintText: 'أضف ملاحظاتك هنا...',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),

                  // Message (for WhatsApp)
                  TextFormField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      labelText: 'رسالة واتساب',
                      prefixIcon: Icon(Icons.message, color: AppTheme.successColor),
                      hintText: 'سيتم مشاركة هذه الرسالة',
                      helperText: 'سيتم مشاركة الرسالة والصور عبر واتساب',
                      helperStyle: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textTertiary,
                      ),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Images Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.photo_library, color: AppTheme.secondaryColor),
                      const SizedBox(width: 12),
                      Text(
                        'الصور',
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_imagePaths.isNotEmpty)
                    Container(
                      height: 130,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imagePaths.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(left: 12),
                            width: 130,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                              boxShadow: AppTheme.cardShadow,
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                                  child: Image.file(
                                    File(_imagePaths[index]),
                                    fit: BoxFit.cover,
                                    width: 130,
                                    height: 130,
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  left: 6,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppTheme.errorColor,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.close, color: Colors.white, size: 18),
                                      padding: const EdgeInsets.all(6),
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _removeImage(index),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  if (_imagePaths.isNotEmpty) const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.add_photo_alternate, size: 20),
                    label: const Text('إضافة صور'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: AppTheme.elevatedShadow,
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            widget.stat == null ? Icons.add : Icons.check,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.stat == null ? 'إضافة اليومية' : 'تحديث اليومية',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
