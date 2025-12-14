import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/daily_stat.dart';
import '../providers/daily_stats_provider.dart';
import 'daily_stat_form_screen.dart';
import '../config/app_theme.dart';

class DailyStatDetailScreen extends StatefulWidget {
  final DailyStat stat;

  DailyStatDetailScreen({required this.stat});

  @override
  State<DailyStatDetailScreen> createState() => _DailyStatDetailScreenState();
}

class _DailyStatDetailScreenState extends State<DailyStatDetailScreen> {
  late DailyStat _stat;

  @override
  void initState() {
    super.initState();
    _stat = widget.stat;
  }

  Future<void> _refreshStat() async {
    if (_stat.id != null) {
      final updatedStat = await context.read<DailyStatsProvider>().getDailyStat(_stat.id!);
      if (updatedStat != null) {
        setState(() {
          _stat = updatedStat;
        });
      }
    }
  }

  Future<void> _shareToWhatsApp() async {
    try {
      final List<XFile> files = [];
      
      for (var imagePath in _stat.images) {
        if (File(imagePath).existsSync()) {
          files.add(XFile(imagePath));
        }
      }

      final message = _stat.message ?? '';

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

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف هذه اليومية؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<DailyStatsProvider>().deleteDailyStat(_stat.id!);
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تم حذف اليومية بنجاح')),
              );
            },
            child: Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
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
            title: const Text(
              'تفاصيل اليومية',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.share, size: 24),
                onPressed: _shareToWhatsApp,
                tooltip: 'مشاركة عبر واتساب',
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 24),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DailyStatFormScreen(stat: _stat),
                    ),
                  );
                  if (result == true) {
                    await _refreshStat();
                  }
                },
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red[300], size: 24),
                onPressed: _showDeleteDialog,
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Images Gallery
          if (_stat.images.isNotEmpty)
            Container(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _stat.images.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(left: 16),
                    width: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                      boxShadow: AppTheme.elevatedShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                      child: File(_stat.images[index]).existsSync()
                          ? Image.file(
                              File(_stat.images[index]),
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppTheme.backgroundColor,
                              child: Icon(
                                Icons.image_not_supported,
                                size: 60,
                                color: AppTheme.textTertiary,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          if (_stat.images.isNotEmpty) const SizedBox(height: 24),

          // Machine Name & Status Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: _stat.isOperational
                  ? AppTheme.successGradient
                  : LinearGradient(
                      colors: [AppTheme.errorColor, AppTheme.errorColor.withOpacity(0.8)],
                    ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.forklift,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _stat.machineName ?? 'غير معروف',
                        style: AppTheme.headlineMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _stat.isOperational ? Icons.check_circle : Icons.cancel,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _stat.isOperational ? 'تعمل' : 'لا تعمل',
                              style: AppTheme.bodyMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Date and Time Info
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
                Text(
                  'التاريخ والتوقيت',
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  Icons.calendar_today,
                  'التاريخ',
                  DateFormat('yyyy-MM-dd').format(_stat.date),
                  AppTheme.primaryColor,
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  Icons.today,
                  'اليوم',
                  _stat.day,
                  AppTheme.secondaryColor,
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  Icons.access_time,
                  'ساعات التشغيل',
                  '${_stat.operatingHours} ساعة',
                  _stat.isOperational ? AppTheme.successColor : AppTheme.errorColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Additional Info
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
                Text(
                  'معلومات إضافية',
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                if (_stat.company != null) ...[
                  _buildDetailRow(
                    Icons.business,
                    'الشركة',
                    _stat.company!,
                    AppTheme.accentColor,
                  ),
                  const SizedBox(height: 12),
                ],
                if (_stat.location != null)
                  _buildDetailRow(
                    Icons.location_on,
                    'الموقع',
                    _stat.location!,
                    AppTheme.errorColor,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Notes Card
          if (_stat.notes != null && _stat.notes!.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                boxShadow: AppTheme.cardShadow,
                border: Border.all(
                  color: AppTheme.accentColor.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.note_outlined,
                          color: AppTheme.accentColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'ملاحظات',
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _stat.notes!,
                    style: AppTheme.bodyLarge.copyWith(
                      color: AppTheme.textPrimary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          if (_stat.notes != null && _stat.notes!.isNotEmpty) const SizedBox(height: 20),

          // Message Card (for WhatsApp)
          if (_stat.message != null && _stat.message!.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.successColor.withOpacity(0.1),
                    AppTheme.secondaryLight.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: AppTheme.successColor.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.message,
                          color: AppTheme.successColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'رسالة واتساب',
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.successColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _stat.message!,
                    style: AppTheme.bodyLarge.copyWith(
                      color: AppTheme.textPrimary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(
          color: iconColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
