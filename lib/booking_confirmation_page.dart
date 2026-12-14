import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'botanical_theme.dart';

class BookingConfirmationPage extends StatelessWidget {
  final String guestName;
  final String phoneNumber;
  final String bookingDate;
  final int guestCount;
  final String roomType; // 'Single', 'Double', or 'Family'
  final bool includeBreakfast;
  final String? bookingReference;

  const BookingConfirmationPage({
    super.key,
    required this.guestName,
    required this.phoneNumber,
    required this.bookingDate,
    required this.guestCount,
    required this.roomType,
    required this.includeBreakfast,
    this.bookingReference,
  });

  String get _resolvedBookingReference {
    final customRef = bookingReference?.trim();
    if (customRef != null && customRef.isNotEmpty) {
      return customRef;
    }
    final cleanDate = bookingDate.replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
    final digitsOnly = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final suffix = digitsOnly.length >= 4
        ? digitsOnly.substring(digitsOnly.length - 4)
        : (digitsOnly.isNotEmpty ? digitsOnly : '0000');
    final datePart = cleanDate.isNotEmpty ? cleanDate : 'RES';
    return 'BK-$datePart-$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final referenceCode = _resolvedBookingReference;

    return Scaffold(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Reservation Receipt'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              // Botanical Checkmark Badge
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: BotanicalColors.sorbetStem,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: BotanicalColors.petalGlaze.withValues(alpha: 0.6),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: BotanicalColors.inkDark,
                  size: 48,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Booking Completed!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: BotanicalColors.inkDark,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your room has been reserved. Here is a summary of your booking receipt.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: BotanicalColors.inkMuted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

              // Rounded Receipt Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: BotanicalColors.petalGlaze.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: BotanicalColors.inkDark.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'BOOKING RECEIPT',
                          style: TextStyle(
                            color: BotanicalColors.dustyOrchid,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: BotanicalColors.sorbetStem,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Confirmed',
                            style: TextStyle(
                              color: BotanicalColors.inkDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Divider(
                        color: BotanicalColors.petalGlaze.withValues(
                          alpha: 0.45,
                        ),
                        thickness: 1,
                      ),
                    ),
                    _buildReceiptRow(
                      icon: Icons.confirmation_number_outlined,
                      label: 'Booking Reference',
                      value: referenceCode,
                      trailing: Builder(
                        builder: (buttonContext) => IconButton(
                          tooltip: 'Copy booking reference',
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: BotanicalColors.dustyOrchid,
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: referenceCode),
                            );
                            ScaffoldMessenger.of(buttonContext)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Booking reference copied!',
                                  ),
                                  backgroundColor: BotanicalColors.inkDark,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                          },
                        ),
                      ),
                    ),
                    _buildReceiptRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Name Booked',
                      value: guestName,
                    ),
                    _buildReceiptRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      value: phoneNumber,
                    ),
                    _buildReceiptRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Date',
                      value: bookingDate,
                    ),
                    _buildReceiptRow(
                      icon: Icons.people_outline_rounded,
                      label: 'Guest Number',
                      value:
                          '$guestCount ${guestCount == 1 ? 'Guest' : 'Guests'}',
                    ),
                    _buildReceiptRow(
                      icon: Icons.bed_outlined,
                      label: 'Room Type',
                      value: roomType,
                    ),
                    _buildReceiptRow(
                      icon: Icons.free_breakfast_outlined,
                      label: 'Breakfast',
                      value: includeBreakfast ? 'Included' : 'No Breakfast',
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Return Home Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: BotanicalColors.dustyOrchid,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BotanicalColors.petalGlaze.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: BotanicalColors.dustyOrchid),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: BotanicalColors.inkMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: BotanicalColors.inkDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
