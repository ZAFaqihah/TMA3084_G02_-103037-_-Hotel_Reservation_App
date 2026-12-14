import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'auth_service.dart';
import 'booking_form_page.dart';
import 'botanical_theme.dart';
import 'hotel.dart';
import 'hotel_repository.dart';
import 'location_service.dart';
import 'map_page.dart';

class RoomDetailPage extends StatefulWidget {
  const RoomDetailPage({
    super.key,
    required this.hotel,
    required this.visual,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.hotelRepository,
    required this.reservations,
    required this.ai,
    required this.auth,
  });

  final Hotel hotel;
  final RoomVisualInfo visual;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final HotelRepository hotelRepository;
  final ReservationRepository reservations;
  final AiService ai;
  final AuthService auth;

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  int _selectedImageIndex = 0;
  bool _favorite = false;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final gallery = widget.visual.galleryAssets;
    final activeAsset = gallery[_selectedImageIndex % gallery.length];
    final fullDescription = widget.hotel.description.isNotEmpty
        ? '${widget.hotel.description} Enjoy serene garden views, plush bedding, complimentary Wi-Fi, and easy access to nearby attractions.'
        : 'Experience a peaceful botanical getaway at ${widget.hotel.name}, complete with sunlit interiors, plush bedding, high-speed Wi-Fi, and attentive hospitality.';

    return Scaffold(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      appBar: AppBar(
        title: Text(widget.hotel.name),
        actions: [
          IconButton(
            tooltip: 'Open map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MapPage(
                  repository: widget.hotelRepository,
                  locationService: GeolocatorLocationService(),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Large Hero Room Photo
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  activeAsset,
                  height: 230,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: IconButton(
                    icon: Icon(
                      _favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: BotanicalColors.dustyOrchid,
                    ),
                    onPressed: () => setState(() => _favorite = !_favorite),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4 Interactive Square Thumbnails
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(gallery.length, (i) {
              final selected = i == _selectedImageIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedImageIndex = i),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? BotanicalColors.dustyOrchid
                          : Colors.transparent,
                      width: 2.2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      gallery[i],
                      width: 68,
                      height: 62,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          // Room Name + Rating Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.hotel.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: BotanicalColors.inkDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: BotanicalColors.sorbetStem,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: BotanicalColors.inkDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.visual.rating} (128)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: BotanicalColors.inkDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 16,
                color: BotanicalColors.dustyOrchid,
              ),
              const SizedBox(width: 4),
              Text(
                'Lat ${widget.hotel.latitude.toStringAsFixed(4)}, Lng ${widget.hotel.longitude.toStringAsFixed(4)}',
                style: const TextStyle(
                  color: BotanicalColors.inkMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Details Chip
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: BotanicalColors.petalGlaze,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Details',
                style: TextStyle(
                  color: BotanicalColors.inkDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            fullDescription,
            maxLines: _expanded ? 10 : 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: BotanicalColors.inkMuted,
              height: 1.45,
              fontSize: 14,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: BotanicalColors.dustyOrchid,
              ),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? 'Show Less' : 'Read More',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Location Preview Card
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MapPage(
                  repository: widget.hotelRepository,
                  locationService: GeolocatorLocationService(),
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BotanicalColors.sorbetStem.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: BotanicalColors.sorbetStem),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: BotanicalColors.dustyOrchid,
                    child: Icon(Icons.map_rounded, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'View Location on Interactive Map',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: BotanicalColors.inkDark,
                          ),
                        ),
                        Text(
                          'Tap to check distance & nearest hotels',
                          style: TextStyle(
                            fontSize: 12,
                            color: BotanicalColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: BotanicalColors.inkDark,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Sticky Bottom Booking Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: const BoxDecoration(
          color: BotanicalColors.dustyOrchid,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'RM ${widget.visual.nightlyPrice}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const TextSpan(
                            text: '/night',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${widget.guests} ${widget.guests == 1 ? 'Guest' : 'Guests'} selected',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: BotanicalColors.sorbetStem,
                  foregroundColor: BotanicalColors.inkDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => BookingFormPage(
                      hotelRepository: widget.hotelRepository,
                      reservations: widget.reservations,
                      ai: widget.ai,
                      auth: widget.auth,
                      selectedHotel: widget.hotel,
                      initialCheckIn: widget.checkIn,
                      initialGuests: widget.guests,
                      initialPreference: widget.visual.recommendedPreference,
                    ),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Book Now',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
