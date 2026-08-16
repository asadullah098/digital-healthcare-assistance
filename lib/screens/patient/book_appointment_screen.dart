import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/hospital_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';

/// Screen for booking an appointment with a doctor at a hospital.
/// Receives hospital and doctor info via route arguments.
class BookAppointmentScreen extends ConsumerStatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  ConsumerState<BookAppointmentScreen> createState() =>
      _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends ConsumerState<BookAppointmentScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedTimeSlot;
  DoctorModel? _selectedDoctor;

  final List<String> _timeSlots = [
    '09:00 AM',
    '09:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '02:00 PM',
    '02:30 PM',
    '03:00 PM',
    '03:30 PM',
    '04:00 PM',
    '04:30 PM',
  ];

  @override
  Widget build(BuildContext context) {
    // Receive hospital info from route arguments.
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final hospitalId = args?['hospitalId'] as String? ?? '';
    final hospitalName = args?['hospitalName'] as String? ?? 'Hospital';
    final doctors = args?['doctors'] as List<DoctorModel>? ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hospital Name Banner ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_hospital,
                      color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Booking at',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          hospitalName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // ── Doctor Selection ──
            if (doctors.isNotEmpty) ...[
              Text('Select Doctor',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTheme.spacingSm),
              ...doctors.map((doctor) {
                final isSelected = _selectedDoctor?.id == doctor.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.primaryColor.withValues(alpha: 0.1),
                      child: Text(
                        doctor.name.isNotEmpty ? doctor.name[0] : 'D',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    title: Text(
                      doctor.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${doctor.specialization} • ${doctor.experienceYears} yrs exp',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle,
                            color: AppTheme.primaryColor)
                        : const Icon(Icons.radio_button_unchecked,
                            color: Colors.grey),
                    onTap: () => setState(() => _selectedDoctor = doctor),
                  ),
                );
              }),
              const SizedBox(height: AppTheme.spacingLg),
            ],

            // ── Date Selection ──
            Text('Select Date',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppTheme.spacingSm),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (date != null) {
                  setState(() => _selectedDate = date);
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: AppTheme.primaryColor),
                    const SizedBox(width: AppTheme.spacingMd),
                    Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // ── Time Slot Selection ──
            Text('Select Time Slot',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: AppTheme.spacingSm,
              runSpacing: AppTheme.spacingSm,
              children: _timeSlots.map((slot) {
                final isSelected = _selectedTimeSlot == slot;
                return ChoiceChip(
                  label: Text(slot),
                  selected: isSelected,
                  onSelected: (_) =>
                      setState(() => _selectedTimeSlot = slot),
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppTheme.spacingXl),

            // ── Confirm Button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle),
                label: const Text('Confirm Appointment'),
                onPressed: (_selectedTimeSlot == null ||
                        (doctors.isNotEmpty && _selectedDoctor == null))
                    ? null
                    : () {
                        final user = ref.read(authProvider).user;
                        final doctor = _selectedDoctor ?? doctors.firstOrNull;

                        ref.read(bookingProvider.notifier).bookAppointment(
                              patientId: user?.id ?? 'guest',
                              patientName: user?.name ?? 'Guest Patient',
                              hospitalId: hospitalId,
                              hospitalName: hospitalName,
                              doctorId: doctor?.id ?? 'doc_general',
                              doctorName: doctor?.name ?? 'General Physician',
                              specialization:
                                  doctor?.specialization ?? 'General Medicine',
                              appointmentDate: _selectedDate,
                              timeSlot: _selectedTimeSlot!,
                            );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Appointment booked for ${_selectedDate.day}/'
                              '${_selectedDate.month}/${_selectedDate.year} '
                              'at $_selectedTimeSlot',
                            ),
                            backgroundColor: AppTheme.successColor,
                          ),
                        );
                        Navigator.pop(context);
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
