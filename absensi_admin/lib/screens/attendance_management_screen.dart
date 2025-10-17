import 'package:absensi_admin/services/attendance_service.dart';
import 'package:absensi_admin/services/rooms_service.dart';
import 'package:absensi_admin/services/users_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AttendanceManagementScreen extends StatefulWidget {
  const AttendanceManagementScreen({super.key});

  @override
  State<AttendanceManagementScreen> createState() => _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState extends State<AttendanceManagementScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  final UsersService _usersService = UsersService();
  final RoomsService _roomsService = RoomsService();

  late Future<List<Map<String, dynamic>>> _attendanceFuture;
  late Future<List<Map<String, dynamic>>> _usersFuture;
  late Future<List<Map<String, dynamic>>> _roomsFuture;

  String? _selectedUserId;
  int? _selectedRoomId;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    _usersFuture = _usersService.getUsers();
    _roomsFuture = _roomsService.getRooms();
    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      _attendanceFuture = _attendanceService.getAttendanceRecords(
        userId: _selectedUserId,
        roomId: _selectedRoomId,
        date: _selectedDate,
      );
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedUserId = null;
      _selectedRoomId = null;
      _selectedDate = null;
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildAttendanceList()),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildUserFilter()),
              const SizedBox(width: 8),
              Expanded(child: _buildRoomFilter()),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildDateFilter()),
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clearFilters,
                tooltip: 'Clear Filters',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserFilter() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final users = snapshot.data!;
        return DropdownButtonFormField<String>(
          value: _selectedUserId,
          decoration: const InputDecoration(labelText: 'Teacher'),
          items: users.map((user) {
            return DropdownMenuItem<String>(
              value: user['id'],
              child: Text(user['name']),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedUserId = value;
              _applyFilters();
            });
          },
        );
      },
    );
  }

  Widget _buildRoomFilter() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _roomsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final rooms = snapshot.data!;
        return DropdownButtonFormField<int>(
          value: _selectedRoomId,
          decoration: const InputDecoration(labelText: 'Room'),
          items: rooms.map((room) {
            return DropdownMenuItem<int>(
              value: room['id'],
              child: Text(room['name']),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedRoomId = value;
              _applyFilters();
            });
          },
        );
      },
    );
  }

  Widget _buildDateFilter() {
    return TextFormField(
      readOnly: true,
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (date != null) {
          setState(() {
            _selectedDate = date;
            _applyFilters();
          });
        }
      },
      decoration: InputDecoration(
        labelText: 'Date',
        hintText: _selectedDate == null ? 'Select a date' : DateFormat.yMMMd().format(_selectedDate!),
      ),
    );
  }

  Widget _buildAttendanceList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _attendanceFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No attendance records found.'));
        }

        final records = snapshot.data!;
        return ListView.builder(
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return _buildAttendanceCard(record);
          },
        );
      },
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    final userName = record['users']?['name'] ?? 'N/A';
    final roomName = record['rooms']?['name'] ?? 'N/A';
    final timestamp = DateTime.parse(record['timestamp']);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        title: Text('$userName at $roomName'),
        subtitle: Text(DateFormat.yMMMd().add_jm().format(timestamp)),
        trailing: Text(
          record['status'],
          style: TextStyle(color: record['status'] == 'present' ? Colors.green : Colors.orange),
        ),
        onTap: () => _showAttendanceDetails(record),
      ),
    );
  }

  void _showAttendanceDetails(Map<String, dynamic> record) {
    String currentStatus = record['status'];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Attendance Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(
                  record['photo_url'],
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : const Center(child: CircularProgressIndicator()),
                  errorBuilder: (context, error, stack) => const Icon(Icons.error),
                ),
                const SizedBox(height: 16),
                Text('Teacher: ${record['users']?['name'] ?? 'N/A'}'),
                Text('Room: ${record['rooms']?['name'] ?? 'N/A'}'),
                Text('Time: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(record['timestamp']))}'),
                Text('Coordinates: ${record['latitude']}, ${record['longitude']}'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: currentStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['present', 'late', 'absent']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        currentStatus = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _attendanceService.updateAttendanceStatus(record['id'], currentStatus);
                  _applyFilters();
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update status: $e')),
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