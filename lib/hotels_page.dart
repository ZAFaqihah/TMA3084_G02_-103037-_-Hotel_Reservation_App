import 'package:flutter/material.dart';

import 'botanical_theme.dart';
import 'hotel.dart';
import 'hotel_repository.dart';

const hotelIcons = <String, IconData>{
  'hotel': Icons.hotel,
  'beach': Icons.beach_access,
  'pool': Icons.pool,
  'restaurant': Icons.restaurant,
  'spa': Icons.spa,
};

class HotelsPage extends StatelessWidget {
  const HotelsPage({super.key, required this.repository});

  final HotelRepository repository;

  Future<void> _edit(BuildContext context, [Hotel? hotel]) async {
    final result = await showDialog<Hotel>(
      context: context,
      builder: (_) => _HotelDialog(hotel: hotel),
    );
    if (result != null) await repository.save(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      appBar: AppBar(title: const Text('Hotels')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: BotanicalColors.sorbetStem,
        foregroundColor: BotanicalColors.inkDark,
        tooltip: 'Add hotel',
        onPressed: () => _edit(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Hotel>>(
        stream: repository.watchHotels(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load hotels.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final hotels = snapshot.data!;
          if (hotels.isEmpty) {
            return const Center(
              child: Text('No hotels yet. Tap + to add one.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: hotels.length,
            itemBuilder: (context, i) {
              final h = hotels[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: BotanicalColors.petalGlaze.withValues(
                      alpha: 0.45,
                    ),
                    child: Icon(
                      hotelIcons[h.iconKey] ?? Icons.hotel,
                      color: BotanicalColors.dustyOrchid,
                    ),
                  ),
                  title: Text(
                    h.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    h.description.isEmpty
                        ? '${h.latitude}, ${h.longitude}'
                        : h.description,
                  ),
                  onTap: () => _edit(context, h),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: BotanicalColors.dustyOrchid,
                    ),
                    tooltip: 'Delete ${h.name}',
                    onPressed: () => repository.delete(h.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _HotelDialog extends StatefulWidget {
  const _HotelDialog({this.hotel});

  final Hotel? hotel;

  @override
  State<_HotelDialog> createState() => _HotelDialogState();
}

class _HotelDialogState extends State<_HotelDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.hotel?.name);
  late final _description = TextEditingController(
    text: widget.hotel?.description,
  );
  late final _lat = TextEditingController(
    text: widget.hotel?.latitude.toString(),
  );
  late final _lng = TextEditingController(
    text: widget.hotel?.longitude.toString(),
  );
  late String _icon = widget.hotel?.iconKey ?? 'hotel';

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  String? _number(String? v, double min, double max) {
    final n = double.tryParse(v?.trim() ?? '');
    if (n == null) return 'Enter a number';
    if (n < min || n > max) return 'Between $min and $max';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Hotel(
        id: widget.hotel?.id ?? '',
        name: _name.text.trim(),
        description: _description.text.trim(),
        iconKey: _icon,
        latitude: double.parse(_lat.text.trim()),
        longitude: double.parse(_lng.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: BotanicalColors.powderedLilacGrey,
      title: Text(widget.hotel == null ? 'Add hotel' : 'Edit hotel'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lat,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Latitude'),
                validator: (v) => _number(v, -90, 90),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lng,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Longitude'),
                validator: (v) => _number(v, -180, 180),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in hotelIcons.entries)
                    ChoiceChip(
                      selectedColor: BotanicalColors.sorbetStem,
                      label: Icon(e.value),
                      tooltip: e.key,
                      selected: _icon == e.key,
                      onSelected: (_) => setState(() => _icon = e.key),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
