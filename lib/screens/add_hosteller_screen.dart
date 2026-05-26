import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/hosteller.dart';
import '../providers/rent_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/profile_avatar.dart';

class AddHostellerScreen extends StatefulWidget {
  final Hosteller? hosteller;
  
  const AddHostellerScreen({Key? key, this.hosteller}) : super(key: key);

  @override
  State<AddHostellerScreen> createState() => _AddHostellerScreenState();
}

class _AddHostellerScreenState extends State<AddHostellerScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _room = '';
  String _phone = '';
  String _whatsapp = '';
  String _parentPhone = '';
  double _rent = 0;
  double _advanceDeposit = 0;
  String _aadhaarPath = '';
  String _profileImagePath = '';
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.hosteller != null) {
      _name = widget.hosteller!.name;
      _room = widget.hosteller!.roomNumber;
      _phone = widget.hosteller!.phoneNumber;
      _whatsapp = widget.hosteller!.whatsappNumber;
      _parentPhone = widget.hosteller!.parentNumber;
      _rent = widget.hosteller!.monthlyRent;
      _advanceDeposit = widget.hosteller!.advanceDeposit;
      _aadhaarPath = widget.hosteller!.aadhaarCardPath ?? '';
      _profileImagePath = widget.hosteller!.profileImageUrl ?? '';
    }
  }

  Future<void> _pickProfileImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _profileImagePath = image.path;
      });
    }
  }

  Future<void> _pickAadhaarImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _aadhaarPath = image.name; // Keep name for display
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hosteller == null ? 'Add Hosteller' : 'Edit Hosteller', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickProfileImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    ProfileAvatar(
                      imageUrl: _profileImagePath,
                      name: _name,
                      radius: 50,
                    ),
                    Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    )
                  ],
                ),
              ),
              SizedBox(height: 8),
              Text('Add Profile Photo', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              SizedBox(height: 24),
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Enter name' : null,
                onSaved: (val) => _name = val!,
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _room,
                      decoration: const InputDecoration(labelText: 'Room Number', border: OutlineInputBorder()),
                      validator: (val) => val!.isEmpty ? 'Enter room' : null,
                      onSaved: (val) => _room = val!,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: _rent == 0 ? '' : _rent.toString(),
                      decoration: const InputDecoration(labelText: 'Monthly Rent (₹)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (val) => val!.isEmpty ? 'Enter rent' : null,
                      onSaved: (val) => _rent = double.tryParse(val!) ?? 0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              TextFormField(
                initialValue: _advanceDeposit == 0 ? '' : _advanceDeposit.toString(),
                decoration: const InputDecoration(labelText: 'Advance Deposit (₹)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (val) => val!.isEmpty ? 'Enter advance deposit' : null,
                onSaved: (val) => _advanceDeposit = double.tryParse(val!) ?? 0,
              ),
              SizedBox(height: 16),
              TextFormField(
                initialValue: _phone,
                decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                validator: (val) => val!.isEmpty ? 'Enter phone' : null,
                onSaved: (val) => _phone = val!,
              ),
              SizedBox(height: 16),
              TextFormField(
                initialValue: _whatsapp,
                decoration: const InputDecoration(labelText: 'WhatsApp Number', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                onSaved: (val) => _whatsapp = val ?? _phone,
              ),
              SizedBox(height: 16),
              TextFormField(
                initialValue: _parentPhone,
                decoration: const InputDecoration(labelText: 'Parent Number', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                onSaved: (val) => _parentPhone = val ?? '',
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  children: [
                    Icon(Icons.upload_file, size: 40, color: AppColors.primary),
                    SizedBox(height: 8),
                    Text('Upload Aadhaar Card / Document'),
                    TextButton(
                      onPressed: _pickAadhaarImage,
                      child: Text(_aadhaarPath.isEmpty ? 'Select Document Image' : 'Selected: $_aadhaarPath', textAlign: TextAlign.center),
                    )
                  ],
                ),
              ),
              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      
                      final newHosteller = Hosteller(
                        id: widget.hosteller?.id ?? DateTime.now().toString(),
                        name: _name,
                        roomNumber: _room,
                        phoneNumber: _phone,
                        whatsappNumber: _whatsapp.isEmpty ? _phone : _whatsapp,
                        parentNumber: _parentPhone,
                        monthlyRent: _rent,
                        advanceDeposit: _advanceDeposit,
                        nextDueDate: widget.hosteller?.nextDueDate ?? DateTime.now().add(const Duration(days: 30)),
                        status: widget.hosteller?.status ?? PaymentStatus.pending,
                        aadhaarCardPath: _aadhaarPath.isEmpty ? null : _aadhaarPath,
                        profileImageUrl: _profileImagePath.isEmpty ? null : _profileImagePath,
                      );

                      if (widget.hosteller == null) {
                        Provider.of<RentProvider>(context, listen: false).addHosteller(newHosteller);
                      } else {
                        Provider.of<RentProvider>(context, listen: false).updateHosteller(newHosteller);
                      }
                      
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: Text('Save Hosteller', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
