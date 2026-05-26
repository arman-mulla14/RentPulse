import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/rent_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import '../models/hosteller.dart';
import '../widgets/profile_avatar.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentProvider>(context);
    final currencyFormatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text('RentPulse', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(provider.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: AppColors.primary),
            tooltip: "Toggle Theme",
            onPressed: () {
              provider.toggleTheme();
            },
          ),
          IconButton(
            icon: Icon(Icons.calendar_month, color: AppColors.primary),
            tooltip: "Generate Next Month",
            onPressed: () {
              // Show confirmation dialog before ending month
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text('Advance to Next Month?'),
                  content: Text('This will save current states to history, reset statuses to Due, and update due dates to the 30th of next month.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                      onPressed: () {
                        provider.generateNewMonth();
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New month cycle generated!')));
                      },
                      child: Text('Confirm'),
                    )
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications_active_outlined, color: AppColors.primary),
            onPressed: () {
              // Global Reminder Logic
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 260,
              child: PageView(
                children: [
                  _buildOverviewCard(
                    context, 
                    "Current Month",
                    provider.totalExpectedRent,
                    provider.totalPeople,
                    provider.totalPaidPeople,
                    provider.totalDuePeople,
                    provider.collectedRent,
                    provider.dueRent,
                    currencyFormatter,
                  ),
                  if (provider.availableMonths.isNotEmpty)
                    ...provider.availableMonths.take(1).map((month) {
                      final stats = provider.getMonthStats(month);
                      return _buildOverviewCard(
                        context,
                        month,
                        stats['totalExpected'],
                        stats['totalCount'],
                        stats['paidCount'],
                        stats['dueCount'],
                        stats['collected'],
                        stats['due'],
                        currencyFormatter,
                      );
                    }).toList(),
                ],
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final dueHostellers = provider.hostellers.where((h) => h.status == PaymentStatus.due).map((h) => h.name).toList();
                  if (dueHostellers.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No one is currently due for rent!')));
                    return;
                  }
                  final names = dueHostellers.join(', ');
                  final message = "Reminder: The rent is due for $names. Please pay as soon as possible.";
                  Share.share(message);
                },
                icon: Icon(Icons.message, color: Colors.white),
                label: Text('Send Reminder to All Due', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.statusDue,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Rent Status',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 24,
              child: provider.totalExpectedRent == 0 
                  ? Center(child: Text("No data yet"))
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: (provider.collectedRent * 100).toInt(),
                            child: Container(color: AppColors.statusPaid),
                          ),
                          Expanded(
                            flex: (provider.dueRent * 100).toInt(),
                            child: Container(color: AppColors.statusDue),
                          ),
                          Expanded(
                            flex: ((provider.totalExpectedRent - provider.collectedRent - provider.dueRent) * 100).toInt(),
                            child: Container(color: AppColors.statusPending),
                          ),
                        ],
                      ),
                    ),
            ),
            SizedBox(height: 24),
            Text(
              'Recent Dues',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            ...provider.hostellers
                .where((h) => h.status == PaymentStatus.due)
                .map((h) => Padding(
                      padding: EdgeInsets.only(bottom: 12.0),
                      child: CustomCard(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ProfileAvatar(
                                  imageUrl: h.profileImageUrl,
                                  name: h.name,
                                  radius: 22,
                                ),
                                SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(h.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Text('Room ${h.roomNumber}', style: TextStyle(color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                            Text(
                              currencyFormatter.format(h.monthlyRent),
                              style: TextStyle(color: AppColors.statusDue, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    BuildContext context, 
    String title, 
    double totalExpected, 
    int totalPeople, 
    int paidPeople, 
    int duePeople, 
    double collected, 
    double due, 
    NumberFormat formatter
  ) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
              if (title != "Current Month")
                Icon(Icons.history, size: 16, color: AppColors.textSecondary),
            ],
          ),
          SizedBox(height: 12),
          Text('Total Expected Rent', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          SizedBox(height: 4),
          Text(
            formatter.format(totalExpected),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCountColumn('Total People', totalPeople.toString(), AppColors.primary),
              _buildCountColumn('Paid', paidPeople.toString(), AppColors.statusPaid),
              _buildCountColumn('Due', duePeople.toString(), AppColors.statusDue),
            ],
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryColumn('Collected', collected, AppColors.statusPaid, formatter),
              _buildSummaryColumn('Due', due, AppColors.statusDue, formatter),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryColumn(String title, double amount, Color color, NumberFormat formatter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            SizedBox(width: 8),
            Text(title, style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
        SizedBox(height: 4),
        Text(
          formatter.format(amount),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildCountColumn(String title, String count, Color color) {
    return Column(
      children: [
        Text(count, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(title, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
