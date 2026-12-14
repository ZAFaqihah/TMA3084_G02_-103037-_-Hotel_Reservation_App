import 'package:flutter/material.dart';

import 'ai_page.dart';
import 'ai_service.dart';
import 'auth_service.dart';
import 'botanical_theme.dart';
import 'hotel.dart';
import 'hotel_repository.dart';
import 'hotels_page.dart';
import 'location_service.dart';
import 'map_page.dart';
import 'room_detail_page.dart';

class HomeRoomsPage extends StatefulWidget {
  const HomeRoomsPage({
    super.key,
    required this.hotelRepository,
    required this.reservations,
    required this.ai,
    required this.auth,
  });

  final HotelRepository hotelRepository;
  final ReservationRepository reservations;
  final AiService ai;
  final AuthService auth;

  @override
  State<HomeRoomsPage> createState() => _HomeRoomsPageState();
}

class _HomeRoomsPageState extends State<HomeRoomsPage> {
  final _searchController = TextEditingController();
  DateTime _checkIn = DateTime.now().add(const Duration(days: 1));
  DateTime _checkOut = DateTime.now().add(const Duration(days: 3));
  int _guests = 2;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greetingName() {
    final email = widget.auth.currentEmail;
    if (email == null || !email.contains('@')) return 'Guest';
    final raw = email.split('@').first;
    if (raw.isEmpty) return 'Guest';
    return raw[0].toUpperCase() + raw.substring(1);
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _checkIn, end: _checkOut),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: BotanicalColors.dustyOrchid,
              secondary: BotanicalColors.sorbetStem,
            ),
          ),
          child: child!,
        );
      },
    );
    if (!mounted || range == null) return;
    setState(() {
      _checkIn = range.start;
      _checkOut = range.end.isAfter(range.start)
          ? range.end
          : range.start.add(const Duration(days: 1));
    });
  }

  void _openRoomDetail(Hotel hotel, int index) {
    final visual = RoomVisualInfo.forHotel(hotel, index);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomDetailPage(
          hotel: hotel,
          visual: visual,
          checkIn: _checkIn,
          checkOut: _checkOut,
          guests: _guests,
          hotelRepository: widget.hotelRepository,
          reservations: widget.reservations,
          ai: widget.ai,
          auth: widget.auth,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final dateLabel =
        '${loc.formatShortDate(_checkIn)} - ${loc.formatShortDate(_checkOut)}';

    return Scaffold(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      body: SafeArea(
        child: StreamBuilder<List<Hotel>>(
          stream: widget.hotelRepository.watchHotels(),
          builder: (context, snapshot) {
            final allHotels = snapshot.data ?? const <Hotel>[];
            final filtered = allHotels.where((h) {
              if (_query.isEmpty) return true;
              final q = _query.toLowerCase();
              return h.name.toLowerCase().contains(q) ||
                  h.description.toLowerCase().contains(q);
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                // Top Greeting Header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: BotanicalColors.sorbetStem,
                      child: Text(
                        _greetingName()[0],
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: BotanicalColors.inkDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome back',
                            style: TextStyle(
                              fontSize: 12,
                              color: BotanicalColors.inkMuted,
                            ),
                          ),
                          Text(
                            'Good Evening, ${_greetingName()}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: BotanicalColors.inkDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Manage hotels',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              HotelsPage(repository: widget.hotelRepository),
                        ),
                      ),
                      icon: const Icon(
                        Icons.add_business_outlined,
                        color: BotanicalColors.dustyOrchid,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sign out',
                      onPressed: () => widget.auth.signOut(),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: BotanicalColors.inkDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search & Stay Filter Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: BotanicalColors.petalGlaze.withValues(alpha: 0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: BotanicalColors.dustyOrchid.withValues(
                          alpha: 0.08,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v.trim()),
                        decoration: InputDecoration(
                          hintText: 'Location or room name...',
                          hintStyle: const TextStyle(
                            color: BotanicalColors.inkMuted,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: BotanicalColors.dustyOrchid,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : const Icon(
                                  Icons.tune_rounded,
                                  color: BotanicalColors.inkMuted,
                                ),
                          filled: true,
                          fillColor: BotanicalColors.powderedLilacGrey
                              .withValues(alpha: 0.65),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _pickDateRange,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: BotanicalColors.powderedLilacGrey.withValues(
                              alpha: 0.65,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_rounded,
                                color: BotanicalColors.dustyOrchid,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  dateLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: BotanicalColors.inkDark,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: BotanicalColors.inkMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: BotanicalColors.powderedLilacGrey.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.people_alt_outlined,
                              color: BotanicalColors.dustyOrchid,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '$_guests ${_guests == 1 ? 'Person' : 'Persons'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: BotanicalColors.inkDark,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _guests < 6
                                  ? () => setState(() => _guests++)
                                  : null,
                              child: const CircleAvatar(
                                radius: 14,
                                backgroundColor: BotanicalColors.sorbetStem,
                                child: Icon(
                                  Icons.add,
                                  size: 16,
                                  color: BotanicalColors.inkDark,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                '$_guests',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: BotanicalColors.inkDark,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _guests > 1
                                  ? () => setState(() => _guests--)
                                  : null,
                              child: const CircleAvatar(
                                radius: 14,
                                backgroundColor: BotanicalColors.petalGlaze,
                                child: Icon(
                                  Icons.remove,
                                  size: 16,
                                  color: BotanicalColors.inkDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: BotanicalColors.dustyOrchid,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => setState(
                            () => _query = _searchController.text.trim(),
                          ),
                          child: const Text('Search Available Rooms'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                if (snapshot.connectionState == ConnectionState.waiting &&
                    allHotels.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'No rooms found matching your search.',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: BotanicalColors.inkDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => HotelsPage(
                                repository: widget.hotelRepository,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Hotel Room'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  const Text(
                    'Featured Rooms',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BotanicalColors.inkDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 228,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final hotel = filtered[index];
                        final visual = RoomVisualInfo.forHotel(hotel, index);
                        return GestureDetector(
                          onTap: () => _openRoomDetail(hotel, index),
                          child: Container(
                            width: 178,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: BotanicalColors.petalGlaze.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                      child: Image.asset(
                                        visual.heroAsset,
                                        height: 138,
                                        width: 178,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: BotanicalColors.sorbetStem,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 14,
                                              color: BotanicalColors.inkDark,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              visual.rating,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: BotanicalColors.inkDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 8,
                                      left: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: BotanicalColors.petalGlaze,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          visual.tag,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: BotanicalColors.inkDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hotel.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                          color: BotanicalColors.inkDark,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_rounded,
                                            size: 14,
                                            color: BotanicalColors.dustyOrchid,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              hotel.description.isEmpty
                                                  ? 'RM ${visual.nightlyPrice}/night'
                                                  : hotel.description,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: BotanicalColors.inkMuted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Available Rooms',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BotanicalColors.inkDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < filtered.length; i++)
                    _AvailableRoomTile(
                      hotel: filtered[i],
                      visual: RoomVisualInfo.forHotel(filtered[i], i),
                      onTap: () => _openRoomDetail(filtered[i], i),
                    ),
                ],
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            color: BotanicalColors.dustyOrchid,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: BotanicalColors.dustyOrchid.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: BotanicalColors.sorbetStem,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.home_rounded,
                      color: BotanicalColors.inkDark,
                      size: 20,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Rooms',
                      style: TextStyle(
                        color: BotanicalColors.inkDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Manage hotels',
                icon: const Icon(Icons.hotel_rounded, color: Colors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        HotelsPage(repository: widget.hotelRepository),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hotel map',
                icon: const Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                ),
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
              IconButton(
                tooltip: 'Ask AI',
                icon: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => AiPage(service: widget.ai),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvailableRoomTile extends StatelessWidget {
  const _AvailableRoomTile({
    required this.hotel,
    required this.visual,
    required this.onTap,
  });

  final Hotel hotel;
  final RoomVisualInfo visual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: BotanicalColors.petalGlaze.withValues(alpha: 0.45),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  visual.heroAsset,
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hotel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: BotanicalColors.inkDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hotel.description.isEmpty
                          ? 'Scenic botanical stay with modern amenities'
                          : hotel.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: BotanicalColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: BotanicalColors.sorbetStem.withValues(
                              alpha: 0.7,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'RM ${visual.nightlyPrice}/night',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: BotanicalColors.inkDark,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Book →',
                          style: TextStyle(
                            color: BotanicalColors.dustyOrchid,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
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
