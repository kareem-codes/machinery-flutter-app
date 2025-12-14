import 'dart:math';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';

class DatabaseSeeder {
  static Future<void> seedDatabase(Database db) async {
    await _seedMachines(db);
    await _seedDailyStats(db);
  }

  static Future<void> _seedMachines(Database db) async {
    final machines = [
      {
        'name': 'حفارة كوماتسو',
        'number': 'EX-001',
        'serial_number': 'KM-2021-001',
        'company': 'شركة المقاولون العرب',
      },
      {
        'name': 'لودر كاتربيلر',
        'number': 'LD-002',
        'serial_number': 'CT-2020-045',
        'company': 'شركة حسن علام',
      },
      {
        'name': 'بلدوزر فولفو',
        'number': 'BZ-003',
        'serial_number': 'VL-2019-088',
        'company': 'شركة أوراسكوم للإنشاء',
      },
      {
        'name': 'رافعة ليبهر',
        'number': 'CR-004',
        'serial_number': 'LH-2022-012',
        'company': 'شركة طلعت مصطفى',
      },
      {
        'name': 'خلاطة خرسانة',
        'number': 'MX-005',
        'serial_number': 'MX-2021-067',
        'company': 'شركة بتروجت',
      },
      {
        'name': 'قلاب مرسيدس',
        'number': 'DT-006',
        'serial_number': 'MB-2020-134',
        'company': 'شركة السويدي للكهرباء',
      },
      {
        'name': 'ضاغط هواء',
        'number': 'AC-007',
        'serial_number': 'AC-2021-089',
        'company': 'شركة المقاولون العرب',
      },
      {
        'name': 'مولد كهرباء',
        'number': 'GN-008',
        'serial_number': 'GN-2022-034',
        'company': 'شركة حسن علام',
      },
    ];

    for (var machine in machines) {
      await db.insert('machines', {
        ...machine,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  }

  static Future<void> _seedDailyStats(Database db) async {
    final random = Random();
    final companies = [
      'شركة المقاولون العرب',
      'شركة حسن علام',
      'شركة أوراسكوم للإنشاء',
      'شركة طلعت مصطفى',
      'شركة بتروجت',
      'شركة السويدي للكهرباء',
    ];

    final locations = [
      'بيزمنت',
      'ارضي منخفض',
      'ارضي',
      'اول علوي',
      'ثاني علوي',
    ];

    final notes = [
      'عمل عادي طوال اليوم',
      'صيانة دورية تمت بنجاح',
      'تم استبدال الزيت والفلاتر',
      'توقف لمدة ساعتين للفحص',
      'عمل في ظروف صعبة',
      'أداء ممتاز طوال اليوم',
      'يحتاج صيانة في الأسبوع القادم',
      'تم تنظيف المعدة بالكامل',
      'عمل في موقعين مختلفين',
      'تدريب عامل جديد على التشغيل',
      'فحص السلامة تم بنجاح',
      'استهلاك وقود طبيعي',
      'لا توجد مشاكل',
      'عمل ليلي إضافي',
      'تم نقل المعدة لموقع جديد',
    ];

    final messages = [
      'تم الانتهاء من العمل بنجاح اليوم',
      'المعدة تعمل بكفاءة عالية',
      'تمت الصيانة الدورية',
      'العمل مستمر حسب الجدول',
      'لا توجد مشاكل تقنية',
      'الأداء ممتاز والعمل منتظم',
      'تم تحقيق الأهداف المطلوبة',
      'المعدة جاهزة للعمل غدا',
    ];

    for (int machineId = 1; machineId <= 8; machineId++) {
      final daysCount = 1; // 15-30 days
      
      for (int i = 0; i < daysCount; i++) {
        final date = DateTime.now().subtract(Duration(days: i));
        final dateStr = DateFormat('yyyy-MM-dd').format(date);
        final day = DateFormat.EEEE('ar').format(date);
        final operatingHours = random.nextInt(9); // 0-8
        
        await db.insert('daily_stats', {
          'machine_id': machineId,
          'date': dateStr,
          'day': day,
          'operating_hours': operatingHours,
          'is_operational': operatingHours > 0 ? 1 : 0,
          'company': companies[random.nextInt(companies.length)],
          'notes': notes[random.nextInt(notes.length)],
          'message': messages[random.nextInt(messages.length)],
          'images_json': '[]',
          'location': locations[random.nextInt(locations.length)],
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    }
  }
}
