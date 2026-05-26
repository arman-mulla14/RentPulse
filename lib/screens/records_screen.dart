import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rent_provider.dart';
import '../models/hosteller.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import 'month_records_detail_screen.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentProvider>(context);

    final Set<String> monthsSet = {};
    for (var r in provider.records) {
      monthsSet.add(r.monthYear);
    }
    final List<String> availableMonths = monthsSet.toList();
    // Sort descending by trying to parse if possible, or just reverse order
    availableMonths.sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text('Monthly Archives', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: availableMonths.isEmpty
          ? Center(child: Text('No historical records found.', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: EdgeInsets.all(16.0),
              itemCount: availableMonths.length,
              itemBuilder: (context, index) {
                final month = availableMonths[index];
                final monthRecords = provider.records.where((r) => r.monthYear == month).toList();
                
                double collected = 0;
                for (var r in monthRecords) {
                  if (r.status == PaymentStatus.paid) collected += r.amount;
                }

                return Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: CustomCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MonthRecordsDetailScreen(monthYear: month),
                        ),
                      );
                    },
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.folder_open, color: AppColors.primary),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(month, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              SizedBox(height: 4),
                              Text('${monthRecords.length} Records', style: TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

