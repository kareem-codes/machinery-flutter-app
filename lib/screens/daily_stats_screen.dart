import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/daily_stats_provider.dart';
import '../providers/machines_provider.dart';
import '../models/daily_stat.dart';
import 'daily_stat_form_screen.dart';
import 'daily_stat_detail_screen.dart';
import '../config/app_theme.dart';

class DailyStatsScreen extends StatefulWidget {
  @override
  State<DailyStatsScreen> createState() => _DailyStatsScreenState();
}

class _DailyStatsScreenState extends State<DailyStatsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyStatsProvider>().loadDailyStats();
      context.read<MachinesProvider>().loadMachines();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          // Modern Search Bar with Filter
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      border: Border.all(
                        color: AppTheme.dividerColor,
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'البحث في الإحصائيات...',
                        hintStyle: TextStyle(color: AppTheme.textTertiary),
                        prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, color: AppTheme.textSecondary),
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<DailyStatsProvider>().setSearchQuery('');
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        context.read<DailyStatsProvider>().setSearchQuery(value);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(

                  decoration: BoxDecoration(
                    color: _showFilters
                        ? AppTheme.primaryColor
                        : AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(
                      color: _showFilters
                          ? AppTheme.primaryColor
                          : AppTheme.dividerColor,
                      width: 1,
                      
                    ),
                  ),
                  child: IconButton(
                    icon: Icon(
                      _showFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
                      color: _showFilters ? Colors.white : AppTheme.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _showFilters = !_showFilters;
                      });
                    },
                  ),
                  
                ),
              ],
            ),
          ),

          // Filters
          if (_showFilters) _buildFilters(),

          // Stats List
          Expanded(
            child: Consumer<DailyStatsProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                if (provider.dailyStats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.bar_chart_outlined,
                            size: 80,
                            color: AppTheme.secondaryColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'لا توجد إحصائيات',
                          style: AppTheme.headlineMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ابدأ بإضافة إحصائية يومية',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  itemCount: provider.dailyStats.length,
                  itemBuilder: (context, index) {
                    final stat = provider.dailyStats[index];
                    return _buildStatCard(context, stat);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DailyStatFormScreen()),
          );
        },
        label: const Icon(Icons.add, size: 24),
        elevation: 100,
        shape: CircleBorder()
      ),
    );
  }

  Widget _buildFilters() {
    return Consumer2<DailyStatsProvider, MachinesProvider>(
      builder: (context, statsProvider, machinesProvider, child) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Machine Filter
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: DropdownButtonFormField<int>(
                  value: statsProvider.filterMachineId,
                  decoration: InputDecoration(
                    labelText: 'تصفية حسب المعدة',
                    labelStyle: AppTheme.labelLarge,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  dropdownColor: Colors.white,
                items: [
                  DropdownMenuItem(value: null, child: Text('الكل')),
                  ...machinesProvider.machines.map((machine) {
                    return DropdownMenuItem(
                      value: machine.id,
                      child: Text(machine.name),
                    );
                  }).toList(),
                ],
                onChanged: (value) {
                  statsProvider.setMachineFilter(value);
                },
              ),
            ),
            const SizedBox(height: 12),

              // Date Filters
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: const Text('تاريخ محدد'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onPressed: () => _selectSpecificDate(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.date_range, size: 18),
                      label: const Text('نطاق تاريخي'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onPressed: () => _selectDateRange(context),
                    ),
                  ),
                ],
              ),
              
              if (statsProvider.filterSpecificDate != null ||
                  statsProvider.filterDateFrom != null)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getFilterText(statsProvider),
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => statsProvider.clearFilters(),
                        child: Text(
                          'مسح',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _getFilterText(DailyStatsProvider provider) {
    if (provider.filterSpecificDate != null) {
      return 'التاريخ: ${DateFormat('yyyy-MM-dd').format(provider.filterSpecificDate!)}';
    } else if (provider.filterDateFrom != null && provider.filterDateTo != null) {
      return 'من: ${DateFormat('yyyy-MM-dd').format(provider.filterDateFrom!)} - إلى: ${DateFormat('yyyy-MM-dd').format(provider.filterDateTo!)}';
    }
    return '';
  }

  Future<void> _selectSpecificDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      context.read<DailyStatsProvider>().setSpecificDateFilter(date);
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (range != null) {
      context.read<DailyStatsProvider>().setDateRangeFilter(range.start, range.end);
    }
  }

  Widget _buildStatCard(BuildContext context, DailyStat stat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(
          color: stat.isOperational
              ? AppTheme.successColor.withOpacity(0.3)
              : AppTheme.errorColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DailyStatDetailScreen(stat: stat),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stat.machineName ?? 'غير معروف'}${stat.machineNumber != null ? ' #${stat.machineNumber}' : ''}',
                          style: AppTheme.titleLarge.copyWith(
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              DateFormat('yyyy-MM-dd').format(stat.date),
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                stat.day,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: stat.isOperational
                          ? AppTheme.successColor.withOpacity(0.1)
                          : AppTheme.errorColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      stat.isOperational ? Icons.check_circle : Icons.cancel,
                      color: stat.isOperational
                          ? AppTheme.successColor
                          : AppTheme.errorColor,
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: stat.isOperational ? AppTheme.successColor : AppTheme.errorColor),
                    const SizedBox(width: 4),
                    Text(
                      '${stat.operatingHours} ساعة',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (stat.location != null) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.location_on, size: 16, color: AppTheme.primaryColor),
                      const SizedBox(width: 3),
                      Flexible(
                        flex: 2,
                        child: Text(
                          stat.location!,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    if (stat.company != null) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.business, size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 3),
                      Flexible(
                        flex: 3,
                        child: Text(
                          stat.company!,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (stat.notes != null && stat.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    border: Border.all(
                      color: AppTheme.accentColor.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.note_outlined,
                        size: 16,
                        color: AppTheme.accentColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          stat.notes!,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
    );
  }
}
