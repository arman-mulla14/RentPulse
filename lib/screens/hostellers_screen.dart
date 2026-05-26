import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../providers/rent_provider.dart';
import '../models/hosteller.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import '../widgets/profile_avatar.dart';
import 'add_hosteller_screen.dart';
import 'hosteller_detail_screen.dart';

class HostellersScreen extends StatefulWidget {
  const HostellersScreen({Key? key}) : super(key: key);

  @override
  State<HostellersScreen> createState() => _HostellersScreenState();
}

class _HostellersScreenState extends State<HostellersScreen> {
  String _searchQuery = '';

  void _sendWhatsAppReminder(Hosteller hosteller) async {
    final message = "Hello ${hosteller.name}, this is a gentle reminder that your rent of ₹${hosteller.monthlyRent} for room ${hosteller.roomNumber} is due on ${DateFormat('MMM dd, yyyy').format(hosteller.nextDueDate)}.";
    final number = hosteller.whatsappNumber.isNotEmpty ? hosteller.whatsappNumber : hosteller.phoneNumber;
    final url = "whatsapp://send?phone=${number.replaceAll('+', '')}&text=${Uri.encodeComponent(message)}";
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      final webUrl = "https://wa.me/${number.replaceAll('+', '')}?text=${Uri.encodeComponent(message)}";
      await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentProvider>(context);
    final currencyFormatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    final filteredHostellers = provider.hostellers.where((h) {
      final query = _searchQuery.toLowerCase();
      return h.name.toLowerCase().contains(query) || 
             h.roomNumber.toLowerCase().contains(query) ||
             h.phoneNumber.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hostellers', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, room, or phone...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppColors.surfaceLight,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16.0),
              itemCount: filteredHostellers.length,
              itemBuilder: (context, index) {
                final h = filteredHostellers[index];
          Color statusColor;
          String statusText;
          switch (h.status) {
            case PaymentStatus.paid:
              statusColor = AppColors.statusPaid;
              statusText = 'Paid';
              break;
            case PaymentStatus.due:
              statusColor = AppColors.statusDue;
              statusText = 'Due';
              break;
            case PaymentStatus.pending:
              statusColor = AppColors.statusPending;
              statusText = 'Pending';
              break;
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => HostellerDetailScreen(hosteller: h)));
              },
              child: CustomCard(
                child: Column(
                children: [
                  Row(
                    children: [
                      ProfileAvatar(
                        imageUrl: h.profileImageUrl,
                        name: h.name,
                        radius: 30,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            SizedBox(height: 4),
                            Text('Room ${h.roomNumber} • ${h.phoneNumber}', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: statusColor.withOpacity(0.5)),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  const Divider(color: Colors.white10),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Monthly Rent', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          Text(currencyFormatter.format(h.monthlyRent), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Next Due', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          Text(DateFormat('MMM dd, yyyy').format(h.nextDueDate), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit_outlined, color: AppColors.primary),
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => AddHostellerScreen(hosteller: h)));
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text('Delete Hosteller?'),
                                    content: Text('Are you sure you want to delete this hosteller?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                        onPressed: () {
                                          provider.removeHosteller(h.id);
                                          Navigator.pop(ctx);
                                        },
                                        child: Text('Delete'),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            if (h.status != PaymentStatus.paid) ...[
                              TextButton.icon(
                                onPressed: () => _sendWhatsAppReminder(h),
                                icon: Icon(Icons.message, color: AppColors.primary, size: 18),
                                label: Text('Remind', style: TextStyle(color: AppColors.primary)),
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.primary.withOpacity(0.1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                              SizedBox(width: 8),
                            ],
                            ElevatedButton(
                              onPressed: () {
                                provider.updateHostellerStatus(
                                  h.id, 
                                  h.status == PaymentStatus.paid ? PaymentStatus.pending : PaymentStatus.paid
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: Text(h.status == PaymentStatus.paid ? 'Mark Unpaid' : 'Mark Paid'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  ],
),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddHostellerScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
