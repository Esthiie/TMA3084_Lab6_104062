import 'package:material_ui/material_ui.dart';

import 'room_model.dart';

class RoomListPage extends StatefulWidget {
  final DateTime checkInDate;
  final DateTime checkOutDate;

  const RoomListPage({
    super.key,
    required this.checkInDate,
    required this.checkOutDate,
  });

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  // 1. Slider state: Maximum room price preference
  double _maxRoomPrice = 350.0;

  // 2. Radio Button state: Room type filter
  String _selectedRoomType = 'All';
  final List<String> _roomTypes = ['All', 'Standard', 'Deluxe', 'Suite'];

  // 3. Checkbox state: Additional facilities selection
  final Map<String, bool> _selectedFacilities = {
    'Wi-Fi': false,
    'Breakfast': false,
    'Parking': false,
    'Swimming Pool': false,
  };

  final Map<String, double> _facilityPrices = {
    'Wi-Fi': 0.0,
    'Breakfast': 20.0,
    'Parking': 15.0,
    'Swimming Pool': 25.0,
  };

  // Room catalog for QTHotel with Expansion Panel details
  final List<HotelRoom> _rooms = [
    HotelRoom(
      name: 'QTHotel Standard Queen',
      type: 'Standard',
      shortDescription: 'Comfortable room with queen bed and workspace.',
      detailedDescription: '28 sqm • 1 Queen Bed • Smart 43" TV • Rainfall Shower • Blackout Curtains • Complimentary Tea & Coffee.',
      pricePerNight: 120.0,
      imageUrl: '',
      includedFacilities: ['Wi-Fi'],
    ),
    HotelRoom(
      name: 'QTHotel Deluxe King',
      type: 'Deluxe',
      shortDescription: 'Spacious king room with private balcony view.',
      detailedDescription: '40 sqm • 1 King Bed • Private Furnished Balcony • Espresso Machine • Mini Bar • Soaking Tub & Walk-in Shower.',
      pricePerNight: 210.0,
      imageUrl: '',
      includedFacilities: ['Wi-Fi', 'Breakfast', 'Swimming Pool'],
    ),
    HotelRoom(
      name: 'QTHotel Executive Suite',
      type: 'Suite',
      shortDescription: 'Luxury suite with living room and panoramic views.',
      detailedDescription: '68 sqm • Master King Bedroom + Separate Lounge • Dining Area • Jacuzzi Tub • Butler Service • Executive Lounge Access.',
      pricePerNight: 340.0,
      imageUrl: '',
      includedFacilities: ['Wi-Fi', 'Breakfast', 'Parking', 'Swimming Pool'],
    ),
  ];

  int get _nights => widget.checkOutDate.difference(widget.checkInDate).inDays;

  double get _selectedAddOnPerNight {
    double addOn = 0.0;
    _selectedFacilities.forEach((facility, isSelected) {
      if (isSelected) {
        addOn += _facilityPrices[facility] ?? 0.0;
      }
    });
    return addOn;
  }

  void _bookRoom(HotelRoom room) {
    final totalCost = (room.pricePerNight + _selectedAddOnPerNight) * _nights;
    final chosenExtras = _selectedFacilities.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('QTHotel Booking Confirmed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Room: ${room.name} (${room.type})'),
            Text('Stay: $_nights night(s)'),
            Text(
              'Selected Facilities: ${chosenExtras.isEmpty ? "None" : chosenExtras.join(", ")}',
            ),
            const Divider(),
            Text(
              'Total Price: \$${totalCost.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredRooms = _rooms.where((room) {
      final matchesPrice = room.pricePerNight <= _maxRoomPrice;
      final matchesType =
          _selectedRoomType == 'All' || room.type == _selectedRoomType;
      return matchesPrice && matchesType;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('QTHotel Rooms'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // FILTER & PREFERENCES CARD
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SLIDER: Price Preference
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Max Price / Night',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${_maxRoomPrice.round()}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00695C),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _maxRoomPrice,
                    min: 100,
                    max: 400,
                    divisions: 6,
                    label: '\$${_maxRoomPrice.round()}',
                    onChanged: (value) {
                      setState(() => _maxRoomPrice = value);
                    },
                  ),
                  const Divider(),

                  // RADIO BUTTONS: Room Type Selection
                  const Text(
                    'Room Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Wrap(
                    spacing: 4,
                    children: _roomTypes.map((type) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(
                            value: type,
                            groupValue: _selectedRoomType,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedRoomType = val);
                              }
                            },
                          ),
                          Text(type),
                        ],
                      );
                    }).toList(),
                  ),
                  const Divider(),

                  // CHECKBOXES: Additional Facilities
                  const Text(
                    'Additional Facilities',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 3.4,
                    children: _selectedFacilities.keys.map((facility) {
                      final extraCost = _facilityPrices[facility]!;
                      final label = extraCost == 0
                          ? '$facility (Free)'
                          : '$facility (+\$${extraCost.toInt()})';
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          label,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: _selectedFacilities[facility],
                        onChanged: (val) {
                          setState(() {
                            _selectedFacilities[facility] = val ?? false;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ROOM CARDS LIST
          Text(
            'Showing ${filteredRooms.length} Room(s) for $_nights Night(s)',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          if (filteredRooms.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  'No QTHotel rooms match your price slider or room type filter.',
                ),
              ),
            )
          else
            ...filteredRooms.map((room) => _buildRoomCard(room)),
        ],
      ),
    );
  }

  Widget _buildRoomCard(HotelRoom room) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            room.imageUrl,
            height: 170,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 170,
              color: Colors.grey.shade300,
              child: const Center(child: Icon(Icons.bed, size: 50)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        room.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(room.type),
                      backgroundColor: Colors.teal.shade50,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  room.shortDescription,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${room.pricePerNight.toInt()} / night',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00695C),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _bookRoom(room),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Select Room'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // EXPANSION PANEL: Additional Room Information & Facilities
          ExpansionPanelList(
            elevation: 0,
            expansionCallback: (int index, bool isExpanded) {
              setState(() {
                room.isExpanded = isExpanded;
              });
            },
            children: [
              ExpansionPanel(
                canTapOnHeader: true,
                isExpanded: room.isExpanded,
                headerBuilder: (context, isExpanded) {
                  return const ListTile(
                    leading: Icon(Icons.info_outline, color: Color(0xFF00695C)),
                    title: Text(
                      'More Room Details & Included Facilities',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
                body: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(room.detailedDescription),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        children: room.includedFacilities
                            .map(
                              (f) => Chip(
                                avatar: const Icon(Icons.check, size: 16),
                                label: Text(
                                  f,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
