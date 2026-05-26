import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rent_provider.dart';
import '../models/hosteller.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import '../widgets/profile_avatar.dart';
import 'hosteller_detail_screen.dart';

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentProvider>(context);
    final hostellers = provider.hostellers;

    // Group by room
    final Map<String, List<Hosteller>> rooms = {};
    for (var h in hostellers) {
      if (!rooms.containsKey(h.roomNumber)) {
        rooms[h.roomNumber] = [];
      }
      rooms[h.roomNumber]!.add(h);
    }

    final sortedRooms = rooms.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text('Rooms', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: sortedRooms.isEmpty 
          ? Center(child: Text('No rooms found.', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: sortedRooms.length,
              itemBuilder: (context, index) {
                final room = sortedRooms[index];
                final occupants = rooms[room]!;
                
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: CustomCard(
                    padding: EdgeInsets.zero,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Icon(Icons.meeting_room, color: AppColors.primary),
                        ),
                        title: Text('Room $room', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        subtitle: Text('${occupants.length} Occupant(s)', style: TextStyle(color: AppColors.textSecondary)),
                        children: occupants.map((h) {
                          return ListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            leading: ProfileAvatar(imageUrl: h.profileImageUrl, name: h.name, radius: 20),
                            title: Text(h.name, style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              h.status == PaymentStatus.paid ? 'Paid' : (h.status == PaymentStatus.due ? 'Due' : 'Pending'),
                              style: TextStyle(
                                color: h.status == PaymentStatus.paid ? AppColors.statusPaid : (h.status == PaymentStatus.due ? AppColors.statusDue : AppColors.statusPending),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: Icon(Icons.chevron_right, color: AppColors.textSecondary),
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => HostellerDetailScreen(hosteller: h)));
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
