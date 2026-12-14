import 'package:flutter/material.dart';

import 'ai_page.dart';
import 'ai_service.dart';
import 'auth_service.dart';
import 'booking_confirmation_page.dart';
import 'botanical_theme.dart';
import 'hotel.dart';
import 'hotel_repository.dart';
import 'hotels_page.dart';
import 'location_service.dart';
import 'map_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.hotelRepository,
    this.reservations,
    this.ai,
    this.auth,
    this.selectedHotel,
    this.initialCheckIn,
    this.initialGuests,
    this.initialPreference,
  });

  final HotelRepository? hotelRepository;
  final ReservationRepository? reservations;
  final AiService? ai;
  final AuthService? auth;
  final Hotel? selectedHotel;
  final DateTime? initialCheckIn;
  final int? initialGuests;
  final RoomPreference? initialPreference;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void initState() {
    super.initState();
    _checkIn = widget.initialCheckIn;
    if (widget.initialGuests != null) {
      _guests = widget.initialGuests!.clamp(1, 6).toDouble();
    }
    if (widget.initialPreference != null) {
      _room = widget.initialPreference!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Widget _fadeIn(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: child,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final repo = widget.reservations;
    if (repo != null) {
      try {
        await repo.add(
          Reservation(
            guestName: guest,
            phone: _phoneController.text.trim(),
            checkIn: _checkIn!,
            guests: _guests.round(),
            roomType: _room.name,
            breakfast: _breakfast,
            userEmail: widget.auth?.currentEmail,
          ),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the booking. Try again.'),
          ),
        );
        return;
      }
      if (!mounted) return;
    }
    final checkInText = MaterialLocalizations.of(
      context,
    ).formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: BotanicalColors.sorbetStem,
        content: Text(
          'Booking saved for $guest',
          style: const TextStyle(
            color: BotanicalColors.inkDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    final formattedRoomType =
        '${_room.name[0].toUpperCase()}${_room.name.substring(1)}';

    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) =>
            BookingConfirmationPage(
              guestName: guest,
              phoneNumber: _phoneController.text.trim(),
              bookingDate: checkInText,
              guestCount: _guests.round(),
              roomType: formattedRoomType,
              includeBreakfast: _breakfast,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;

    return Scaffold(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
          if (widget.hotelRepository != null)
            IconButton(
              icon: const Icon(Icons.hotel),
              tooltip: 'Manage hotels',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      HotelsPage(repository: widget.hotelRepository!),
                ),
              ),
            ),
          if (widget.ai != null)
            IconButton(
              icon: const Icon(Icons.auto_awesome),
              tooltip: 'Ask AI',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => AiPage(service: widget.ai!),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Hotel map',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => MapPage(
                  repository:
                      widget.hotelRepository ?? InMemoryHotelRepository(),
                  locationService: GeolocatorLocationService(),
                ),
              ),
            ),
          ),
          if (widget.auth != null)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sign out',
              onPressed: () => widget.auth!.signOut(),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.selectedHotel != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: BotanicalColors.sorbetStem,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.spa_rounded,
                        color: BotanicalColors.inkDark,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Reserving: ${widget.selectedHotel!.name}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: BotanicalColors.inkDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                width: double.infinity,
                height: 150,
                margin: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/image/dashboard.jpg',
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Guest name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(
                  Icons.calendar_month,
                  color: BotanicalColors.dustyOrchid,
                ),
                label: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    checkIn == null
                        ? 'Choose check-in date'
                        : MaterialLocalizations.of(
                            context,
                          ).formatShortDate(checkIn),
                    key: ValueKey(checkIn),
                  ),
                ),
              ),
              if (dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: _fadeIn(Text(dateError, style: errorStyle)),
                ),
              const SizedBox(height: 16),
              Text(
                'Guests: ${_guests.round()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: BotanicalColors.inkDark,
                ),
              ),
              Slider(
                value: _guests,
                min: 1,
                max: 6,
                divisions: 5,
                activeColor: BotanicalColors.dustyOrchid,
                inactiveColor: BotanicalColors.petalGlaze,
                label: _guests.round().toString(),
                onChanged: (value) => setState(() => _guests = value),
              ),
              SegmentedButton<RoomPreference>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return BotanicalColors.sorbetStem;
                    }
                    return Colors.white;
                  }),
                ),
                segments: const [
                  ButtonSegment(
                    value: RoomPreference.single,
                    label: Text('Single'),
                  ),
                  ButtonSegment(
                    value: RoomPreference.double,
                    label: Text('Double'),
                  ),
                  ButtonSegment(
                    value: RoomPreference.family,
                    label: Text('Family'),
                  ),
                ],
                selected: {_room},
                onSelectionChanged: (selection) =>
                    setState(() => _room = selection.first),
              ),
              SwitchListTile(
                title: const Text('Include breakfast'),
                activeThumbColor: BotanicalColors.dustyOrchid,
                value: _breakfast,
                onChanged: (value) => setState(() => _breakfast = value),
              ),
              CheckboxListTile(
                title: const Text('I accept the hotel policy'),
                activeColor: BotanicalColors.dustyOrchid,
                value: _accepted,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _accepted = value ?? false;
                    _policyError = null;
                  });
                },
              ),
              if (policyError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _fadeIn(Text(policyError, style: errorStyle)),
                ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: BotanicalColors.dustyOrchid,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _submit,
                child: const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
