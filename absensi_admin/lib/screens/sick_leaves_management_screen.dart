import 'package:absensi_admin/services/sick_leaves_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SickLeavesManagementScreen extends StatefulWidget {
  const SickLeavesManagementScreen({super.key});

  @override
  State<SickLeavesManagementScreen> createState() => _SickLeavesManagementScreenState();
}

class _SickLeavesManagementScreenState extends State<SickLeavesManagementScreen> with SingleTickerProviderStateMixin {
  final SickLeavesService _sickLeavesService = SickLeavesService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
          Tab(text: 'Rejected'),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSickLeaveList('Menunggu'),
          _buildSickLeaveList('Disetujui'),
          _buildSickLeaveList('Ditolak'),
        ],
      ),
    );
  }

  Widget _buildSickLeaveList(String status) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _sickLeavesService.getSickLeaves(status: status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No $status requests found.'));
        }

        final leaves = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView.builder(
            itemCount: leaves.length,
            itemBuilder: (context, index) {
              final leave = leaves[index];
              return _buildSickLeaveCard(leave);
            },
          ),
        );
      },
    );
  }

  Widget _buildSickLeaveCard(Map<String, dynamic> leave) {
    final userName = leave['users']?['name'] ?? 'N/A';
    final startDate = DateFormat.yMMMd().format(DateTime.parse(leave['start_date']));
    final endDate = DateFormat.yMMMd().format(DateTime.parse(leave['end_date']));
    final status = leave['status'];
    final statusColor = status == 'Disetujui'
        ? Colors.green
        : status == 'Ditolak'
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        title: Text(userName),
        subtitle: Text('$startDate - $endDate'),
        trailing: Text(
          status,
          style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
        ),
        onTap: () => _showLeaveDetailsDialog(leave),
      ),
    );
  }

  void _showLeaveDetailsDialog(Map<String, dynamic> leave) {
    final adminNotesController = TextEditingController(text: leave['admin_notes']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Leave Request Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Teacher: ${leave['users']?['name'] ?? 'N/A'}'),
                Text('Dates: ${DateFormat.yMMMd().format(DateTime.parse(leave['start_date']))} to ${DateFormat.yMMMd().format(DateTime.parse(leave['end_date']))}'),
                const SizedBox(height: 8),
                Text('Reason: ${leave['reason']}'),
                const SizedBox(height: 16),
                if (leave['attachment_url'] != null)
                  InkWell(
                    onTap: () { /* Add logic to open URL */ },
                    child: const Text('View Attachment', style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: adminNotesController,
                  decoration: const InputDecoration(labelText: 'Admin Notes'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
            if (leave['status'] == 'Menunggu') ...[
              TextButton(
                onPressed: () => _updateLeaveStatus(leave['id'], 'Ditolak', adminNotesController.text),
                child: const Text('Reject', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () => _updateLeaveStatus(leave['id'], 'Disetujui', adminNotesController.text),
                child: const Text('Approve'),
              ),
            ]
          ],
        );
      },
    );
  }

  Future<void> _updateLeaveStatus(int leaveId, String status, String notes) async {
    try {
      await _sickLeavesService.updateSickLeaveStatus(leaveId, status, notes);
      Navigator.pop(context);
      setState(() {}); // Refresh the lists
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }
}