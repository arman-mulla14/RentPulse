import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import '../models/hosteller.dart';
import '../models/rent_record.dart';
import '../providers/rent_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import '../widgets/profile_avatar.dart';

class HostellerDetailScreen extends StatelessWidget {
  final Hosteller hosteller;

  const HostellerDetailScreen({Key? key, required this.hosteller}) : super(key: key);

  void _openWhatsApp(String number, [bool isParent = false]) async {
    String message = "";
    final formattedDate = DateFormat('MMMM dd, yyyy').format(hosteller.nextDueDate);
    if (isParent) {
      message = "Hello, this is a gentle reminder that the rent of ₹${hosteller.monthlyRent} for ${hosteller.name} (Room ${hosteller.roomNumber}) is due on $formattedDate.";
    } else {
      message = "Hello ${hosteller.name}, this is a gentle reminder that your rent of ₹${hosteller.monthlyRent} for room ${hosteller.roomNumber} is due on $formattedDate.";
    }
    
    final cleanNumber = number.replaceAll('+', '');
    final url = "whatsapp://send?phone=$cleanNumber&text=${Uri.encodeComponent(message)}";
    final uri = Uri.parse(url);
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      final webUrl = "https://wa.me/$cleanNumber?text=${Uri.encodeComponent(message)}";
      await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
    }
  }

  void _pickDocument(BuildContext context, RentProvider provider) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final updatedHosteller = hosteller.copyWith(aadhaarCardPath: image.path);
      provider.updateHosteller(updatedHosteller);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document updated successfully!')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentProvider>(context);
    final currencyFormatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    // Get history records for this hosteller
    final history = provider.records.where((r) => r.hostellerId == hosteller.id).toList();
    history.sort((a, b) => b.recordDate.compareTo(a.recordDate));
    
    final monthsStayed = history.length + 1; // +1 for current month
    final totalRentPaid = history.where((r) => r.status == PaymentStatus.paid).fold(0.0, (sum, r) => sum + r.amount) 
                        + (hosteller.status == PaymentStatus.paid ? hosteller.monthlyRent : 0.0);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hosteller Details', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.file_upload_outlined, color: AppColors.primary),
            tooltip: "Update Document",
            onPressed: () => _pickDocument(context, provider),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Center(
              child: Column(
                children: [
                  ProfileAvatar(
                    imageUrl: hosteller.profileImageUrl,
                    name: hosteller.name,
                    radius: 50,
                  ),
                  SizedBox(height: 16),
                  Text(hosteller.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('Room ${hosteller.roomNumber}', style: TextStyle(fontSize: 16, color: AppColors.primary, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Text('📞 ${hosteller.phoneNumber}', style: TextStyle(color: AppColors.textSecondary)),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (hosteller.whatsappNumber.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: () => _openWhatsApp(hosteller.whatsappNumber, false),
                          icon: Icon(Icons.chat, size: 18),
                          label: Text('Hosteller'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      if (hosteller.parentNumber.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: () => _openWhatsApp(hosteller.parentNumber, true),
                          icon: Icon(Icons.warning_amber_rounded, size: 18),
                          label: Text('Remind Parent'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 8),
                  if (hosteller.parentNumber.isNotEmpty)
                    Text('📞 ${hosteller.parentNumber} (Parent)', style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
            SizedBox(height: 24),
            
            // Advance Deposit Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5)),
                ],
              ),
              child: Column(
                children: [
                  Text('Advance Deposit', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  SizedBox(height: 8),
                  Text(currencyFormatter.format(hosteller.advanceDeposit), style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Refundable upon leaving', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            SizedBox(height: 24),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Uploaded Document', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    if (hosteller.aadhaarCardPath == null || hosteller.aadhaarCardPath!.isEmpty)
                      TextButton.icon(
                        onPressed: () => _pickDocument(context, provider),
                        icon: Icon(Icons.add_a_photo, size: 16),
                        label: Text('Upload Now'),
                      )
                  ],
                ),
                SizedBox(height: 16),
                CustomCard(
                  padding: EdgeInsets.all(16),
                  child: hosteller.aadhaarCardPath != null && hosteller.aadhaarCardPath!.isNotEmpty
                    ? Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              // View full screen
                              showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                  backgroundColor: Colors.transparent,
                                  child: InteractiveViewer(
                                    child: kIsWeb 
                                      ? Image.network(hosteller.aadhaarCardPath!)
                                      : Image.file(File(hosteller.aadhaarCardPath!)),
                                  ),
                                ),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: kIsWeb 
                                  ? Image.network(hosteller.aadhaarCardPath!, height: 200, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,e,s) => Icon(Icons.broken_image, size: 50, color: AppColors.textSecondary))
                                  : Image.file(File(hosteller.aadhaarCardPath!), height: 200, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,e,s) => Icon(Icons.broken_image, size: 50, color: AppColors.textSecondary)),
                            ),
                          ),
                          SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                if (!kIsWeb) {
                                  final file = File(hosteller.aadhaarCardPath!);
                                  if (await file.exists()) {
                                    await Share.shareXFiles([XFile(hosteller.aadhaarCardPath!)], text: 'Document for ${hosteller.name}');
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File not found! Please re-upload the document.')));
                                  }
                                } else {
                                  launchUrl(Uri.parse(hosteller.aadhaarCardPath!));
                                }
                              },
                              icon: Icon(Icons.download, color: Colors.white),
                              label: Text('Download / Share Document', style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Column(
                            children: [
                              Icon(Icons.description_outlined, size: 48, color: AppColors.textSecondary.withOpacity(0.5)),
                              SizedBox(height: 16),
                              Text('No document uploaded yet', style: TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                ),
                SizedBox(height: 24),
              ],
            ),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: CustomCard(
                    child: Column(
                      children: [
                        Text('Months Stayed', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        SizedBox(height: 4),
                        Text('$monthsStayed', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: CustomCard(
                    child: Column(
                      children: [
                        Text('Total Rent Paid', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        SizedBox(height: 4),
                        Text(currencyFormatter.format(totalRentPaid), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.statusPaid)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),

            // History Section
            Text('Payment History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            if (history.isEmpty)
              Center(child: Text('No historical records found.', style: TextStyle(color: AppColors.textSecondary))),
            ...history.map((record) {
              return Padding(
                padding: EdgeInsets.only(bottom: 12.0),
                child: CustomCard(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record.monthYear, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 4),
                          Text('Recorded: ${DateFormat('MMM dd, yyyy').format(record.recordDate)}', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(currencyFormatter.format(record.amount), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(
                            record.status.name.toUpperCase(),
                            style: TextStyle(
                              color: record.status == PaymentStatus.paid ? AppColors.statusPaid : (record.status == PaymentStatus.due ? AppColors.statusDue : AppColors.statusPending),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
