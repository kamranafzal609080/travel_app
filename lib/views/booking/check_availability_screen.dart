import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/availability_model.dart';
import 'package:travel_app/services/travel_service.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'confirmation_screen.dart';

class CheckAvailabilityScreen extends StatefulWidget {
  final PackageModel? package;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final int initialGuests;

  const CheckAvailabilityScreen({
    super.key,
    this.package,
    this.initialStartDate,
    this.initialEndDate,
    this.initialGuests = 1,
  });

  @override
  State<CheckAvailabilityScreen> createState() => _CheckAvailabilityScreenState();
}

class _CheckAvailabilityScreenState extends State<CheckAvailabilityScreen> {
  final TravelService _travelService = TravelService();
  bool _isLoading = false;
  List<AvailabilityModel> _availabilityData = [];
  
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _startDate;
  DateTime? _endDate;
  late int _guests;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
    _guests = widget.initialGuests;
    if (_startDate != null) {
      _currentMonth = DateTime(_startDate!.year, _startDate!.month);
    }
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    if (widget.package == null) return;
    
    setState(() => _isLoading = true);
    try {
      final data = await _travelService.getPackageAvailability(widget.package!.id);
      if (mounted) {
        setState(() {
          _availabilityData = data;
          _isLoading = false;
          // Set initial month to first available date if exists and in future
          if (_availabilityData.isNotEmpty) {
             final firstAvailable = _availabilityData.firstWhere((a) => a.isAvailable, orElse: () => _availabilityData.first);
             if (firstAvailable.date.isAfter(DateTime.now()) || DateUtils.isSameDay(firstAvailable.date, DateTime.now())) {
               _currentMonth = DateTime(firstAvailable.date.year, firstAvailable.date.month);
             }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onDateTap(DateTime date) {
    // Basic availability check: if we have availability data, check it.
    // If we DON'T have availability data (no docs), we assume available for now 
    // OR we can choose to treat "no data" as "nothing available".
    // The requirements say: "Only dates that are actually available in Firestore should be selectable."
    // So if _availabilityData is empty, nothing is selectable.
    if (_availabilityData.isEmpty) return;

    final avail = _availabilityData.firstWhere(
      (a) => DateUtils.isSameDay(a.date, date),
      orElse: () => AvailabilityModel(id: '', date: date, isAvailable: false),
    );

    if (!avail.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This date is not available.'), duration: Duration(seconds: 1)),
      );
      return;
    }

    setState(() {
      if (_startDate == null || (_startDate != null && _endDate != null)) {
        _startDate = date;
        _endDate = null;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Date available. Select end date.'), duration: Duration(seconds: 1)),
        );
      } else if (date.isBefore(_startDate!)) {
        _startDate = date;
        _endDate = null;
      } else if (DateUtils.isSameDay(date, _startDate!)) {
        _startDate = null;
      } else {
        // Check if all dates between _startDate and date are available
        bool allAvailable = true;
        DateTime temp = _startDate!.add(const Duration(days: 1));
        while (temp.isBefore(date)) {
          final tempAvail = _availabilityData.firstWhere(
            (a) => DateUtils.isSameDay(a.date, temp),
            orElse: () => AvailabilityModel(id: '', date: temp, isAvailable: false),
          );
          if (!tempAvail.isAvailable) {
            allAvailable = false;
            break;
          }
          temp = temp.add(const Duration(days: 1));
        }

        if (allAvailable) {
          _endDate = date;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Range available.'), duration: Duration(seconds: 1)),
          );
        } else {
          _startDate = date;
          _endDate = null;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Some dates in this range are not available. Selecting new start date.'), duration: Duration(seconds: 2)),
          );
        }
      }
    });
  }

  void _onNext() async {
    if (widget.package == null) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid date range.')),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmationScreen(
          package: widget.package,
          startDate: _startDate,
          endDate: _endDate,
          initialPersons: _guests,
        ),
      ),
    );

    if (result != null && result is int) {
      setState(() {
        _guests = result;
      });
    }
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final String selectionLabel = _startDate != null && _endDate != null
        ? '${DateFormat('MMMM yyyy').format(_startDate!)} : ${(_endDate!.difference(_startDate!).inDays + 1)} Days'
        : 'Select Dates';

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark 
          ? const Color(0xFF121212) : const Color(0xFFF2F4F5),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            // Top Image Header
            Stack(
              children: [
                _buildHeaderImage(),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.1),
                    ),
                  ),
                ),
              ],
            ),

            // Bottom White Card
            Transform.translate(
              offset: const Offset(0, -50),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // Header with Close and Title
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Theme.of(context).dividerColor),
                            ),
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Check Availability',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 36),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Calendar Container
                    if (_availabilityData.isEmpty)
                      _buildNoAvailability()
                    else
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Theme.of(context).dividerColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Calendar Header
                            Row(
                              children: [
                                Text(
                                  DateFormat('MMMM yyyy').format(_currentMonth),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.keyboard_arrow_right, size: 20, color: Theme.of(context).colorScheme.onSurface),
                                const Spacer(),
                                GestureDetector(
                                  onTap: _prevMonth,
                                  child: Icon(Icons.keyboard_arrow_left, size: 24, color: Theme.of(context).colorScheme.onSurface),
                                ),
                                const SizedBox(width: 20),
                                GestureDetector(
                                  onTap: _nextMonth,
                                  child: Icon(Icons.keyboard_arrow_right, size: 24, color: Theme.of(context).colorScheme.onSurface),
                                ),
                              ],
                            ),
                            const SizedBox(height: 25),
                            
                            // Weekdays
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT']
                                  .map((day) => Expanded(
                                        child: Center(
                                          child: Text(
                                            day,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFFB0B0B0),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 15),

                            // Days Grid
                            _buildCalendarDays(),
                          ],
                        ),
                      ),

                    const SizedBox(height: 40),

                    // Selection Summary
                    Row(
                      children: [
                        Text(
                          selectionLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _startDate = null;
                              _endDate = null;
                            });
                          },
                          child: const Text(
                            'Clear Date',
                            style: TextStyle(
                              color: Color(0xFFFF5E5E),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: Color(0xFFFF5E5E),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Guest Counter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Guests :',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${_guests.toString().padLeft(2, '0')} Persons',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? const Color(0xFF2C2C2C) : const Color(0xFFF8F9FB),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              _counterIconButton(Icons.remove, () {
                                if (_guests > 1) setState(() => _guests--);
                              }),
                              Text(
                                _guests.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              _counterIconButton(Icons.add, () {
                                setState(() => _guests++);
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    PrimaryButton(
                      text: 'Next',
                      onPressed: _onNext,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterIconButton(IconData icon, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      constraints: const BoxConstraints(),
    );
  }

  Widget _buildHeaderImage() {
    if (widget.package?.image.startsWith('assets/') == false) {
      return Image.network(
        widget.package!.image,
        width: double.infinity,
        height: 250,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallbackHeaderImage(),
      );
    }
    return Image.asset(
      widget.package?.image ?? 'assets/images/popular_package.jpeg',
      width: double.infinity,
      height: 250,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _fallbackHeaderImage(),
    );
  }

  Widget _fallbackHeaderImage() {
    return Container(
      width: double.infinity,
      height: 250,
      color: Colors.grey[300],
      child: const Icon(Icons.image, size: 50, color: Colors.grey),
    );
  }

  Widget _buildNoAvailability() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          const Icon(Icons.event_busy, size: 48, color: AppColors.secondaryGrey),
          const SizedBox(height: 16),
          Text(
            'No Availability Found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'There are no available dates for this package at the moment.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.secondaryGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarDays() {
    final int year = _currentMonth.year;
    final int month = _currentMonth.month;
    final int daysInMonth = DateUtils.getDaysInMonth(year, month);
    final int firstWeekday = DateTime(year, month, 1).weekday % 7; // 0 for Sunday

    final int totalCells = daysInMonth + firstWeekday;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 0,
          ),
          itemCount: totalCells,
          itemBuilder: (context, index) {
            if (index < firstWeekday) return const SizedBox();
            int dayNum = index - firstWeekday + 1;
            DateTime date = DateTime(year, month, dayNum);
            
            bool isSelectedStart = _startDate != null && DateUtils.isSameDay(_startDate!, date);
            bool isSelectedEnd = _endDate != null && DateUtils.isSameDay(_endDate!, date);
            bool isInRange = _startDate != null && _endDate != null && date.isAfter(_startDate!) && date.isBefore(_endDate!);
            
            // Check availability
            final avail = _availabilityData.firstWhere(
              (a) => DateUtils.isSameDay(a.date, date),
              orElse: () => AvailabilityModel(id: '', date: date, isAvailable: false),
            );
            bool isAvailable = avail.isAvailable;
            
            return GestureDetector(
              onTap: () => _onDateTap(date),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (isInRange)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      ),
                    ),
                  if (isSelectedStart && _endDate != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        width: 25,
                        height: 32,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                  if (isSelectedEnd)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 25,
                        height: 32,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: (isSelectedStart || isSelectedEnd)
                          ? AppColors.primaryBlue
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        dayNum.toString(),
                        style: TextStyle(
                          fontSize: 13,
                          color: (isSelectedStart || isSelectedEnd)
                              ? Colors.white
                              : (isAvailable ? const Color(0xFF6B7280) : const Color(0xFFD1D5DB)),
                          fontWeight: (isSelectedStart || isSelectedEnd)
                              ? FontWeight.w700
                              : FontWeight.w500,
                          decoration: !isAvailable ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        // Tooltip "Not Available On This Days"
        if (_startDate != null && _endDate != null && _availabilityData.any((a) => !a.isAvailable && a.date.isAfter(_startDate!.subtract(const Duration(seconds: 1))) && a.date.isBefore(_endDate!.add(const Duration(seconds: 1)))))
        Positioned(
          top: 155,
          left: 40,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFECEC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.error, color: Color(0xFFFF5E5E), size: 12),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Not Available On This Days',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFFF5E5E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
