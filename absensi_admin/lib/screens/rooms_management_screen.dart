import 'package:absensi_admin/services/rooms_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart';

class RoomsManagementScreen extends StatefulWidget {
  const RoomsManagementScreen({super.key});

  @override
  State<RoomsManagementScreen> createState() => _RoomsManagementScreenState();
}

class _RoomsManagementScreenState extends State<RoomsManagementScreen> {
  final RoomsService _roomsService = RoomsService();
  final fm.MapController _mapController = fm.MapController();
  late Future<List<Map<String, dynamic>>> _roomsFuture;
  List<Map<String, dynamic>> _rooms = [];
  Map<String, dynamic>? _selectedRoom;

  @override
  void initState() {
    super.initState();
    _roomsFuture = _loadRooms();
  }

  Future<List<Map<String, dynamic>>> _loadRooms() async {
    final rooms = await _roomsService.getRooms();
    setState(() {
      _rooms = rooms;
      if (_rooms.isNotEmpty && _selectedRoom == null) {
        _selectedRoom = _rooms.first;
      }
    });
    return rooms;
  }

  void _refreshRooms() {
    setState(() {
      _roomsFuture = _loadRooms();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _roomsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No rooms found.'));
          }
          return _buildRoomsLayout();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRoomDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRoomsLayout() {
    return Column(
      children: [
        _buildMapView(),
        Expanded(child: _buildRoomsList()),
      ],
    );
  }

  Widget _buildMapView() {
    return SizedBox(
      height: 250,
      child: fm.FlutterMap(
        mapController: _mapController,
        options: fm.MapOptions(
          initialCenter: _selectedRoom != null
              ? LatLng(_selectedRoom!['latitude'], _selectedRoom!['longitude'])
              : LatLng(-6.175392, 106.827153), // Default to Monas
          initialZoom: 16.0,
        ),
        children: [
          fm.TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: const ['a', 'b', 'c'],
          ),
          fm.MarkerLayer(
            markers: _rooms.map((room) {
              final isSelected = _selectedRoom != null && _selectedRoom!['id'] == room['id'];
              return fm.Marker(
                width: isSelected ? 80.0 : 40.0,
                height: isSelected ? 80.0 : 40.0,
                point: LatLng(room['latitude'], room['longitude']),
                child: Icon(
                  Icons.location_pin,
                  color: isSelected ? Colors.blue : Colors.red,
                  size: isSelected ? 40.0 : 30.0,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomsList() {
    return ListView.builder(
      itemCount: _rooms.length,
      itemBuilder: (context, index) {
        final room = _rooms[index];
        final isSelected = _selectedRoom != null && _selectedRoom!['id'] == room['id'];
        return Card(
          color: isSelected ? Colors.blue.withOpacity(0.1) : null,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            title: Text(room['name']),
            subtitle: Text(room['description'] ?? 'No description'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showRoomDialog(room: room),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _confirmDeleteRoom(room['id']),
                ),
              ],
            ),
            onTap: () {
              setState(() {
                _selectedRoom = room;
                _mapController.move(
                  LatLng(room['latitude'], room['longitude']),
                  17.0,
                );
              });
            },
          ),
        );
      },
    );
  }

  void _confirmDeleteRoom(int roomId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this room?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                await _roomsService.deleteRoom(roomId);
                _refreshRooms();
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to delete room: $e')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showRoomDialog({Map<String, dynamic>? room}) {
    final isEditing = room != null;
    final nameController = TextEditingController(text: isEditing ? room['name'] : '');
    final descController = TextEditingController(text: isEditing ? room['description'] : '');
    final latController = TextEditingController(text: isEditing ? room['latitude'].toString() : '');
    final lonController = TextEditingController(text: isEditing ? room['longitude'].toString() : '');
    final radiusController = TextEditingController(text: isEditing ? room['radius_meters'].toString() : '10');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Room' : 'Add Room'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
                TextField(controller: latController, decoration: const InputDecoration(labelText: 'Latitude'), keyboardType: TextInputType.number),
                TextField(controller: lonController, decoration: const InputDecoration(labelText: 'Longitude'), keyboardType: TextInputType.number),
                TextField(controller: radiusController, decoration: const InputDecoration(labelText: 'Radius (meters)'), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  if (isEditing) {
                    await _roomsService.updateRoom(
                      room['id'],
                      nameController.text,
                      descController.text,
                      double.parse(latController.text),
                      double.parse(lonController.text),
                      int.parse(radiusController.text),
                    );
                  } else {
                    await _roomsService.createRoom(
                      nameController.text,
                      descController.text,
                      double.parse(latController.text),
                      double.parse(lonController.text),
                      int.parse(radiusController.text),
                    );
                  }
                  _refreshRooms();
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to save room: $e')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}