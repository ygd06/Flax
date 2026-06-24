import 'package:flax/features/store/provider/store_setup_provider.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class StoreSetupScreen extends StatelessWidget {
  const StoreSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoreSetupProvider()..init(context),
      child: Scaffold(
        backgroundColor: primaryScaffoldColor,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [primaryColor.withOpacity(0.5), primaryColor.withOpacity(0.001)],
              ),
            ),
          ),
          title: const Text("Set Up Your Store", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
          leading: IconButton(
            icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Consumer<StoreSetupProvider>(
          builder: (context, provider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("Store Identity"),
                  const SizedBox(height: 10),
                  _buildTextField(provider, 'storeName', "Store Name *"),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'legalName', "Legal Business Name *"),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'description', "Store Description *", maxLines: 3),
                  const SizedBox(height: 24),
                  _buildSectionHeader("Contact Information"),
                  const SizedBox(height: 10),
                  _buildTextField(provider, 'primaryEmail', "Support Email *"),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'primaryPhone', "Support Phone *", onlyNum: true),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'website', "Website (Optional)"),
                  const SizedBox(height: 24),
                  _buildSectionHeader("Store Address"),
                  const SizedBox(height: 10),
                  _buildTextField(provider, 'street', "Street Address *"),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'city', "City *"),
                  const SizedBox(height: 12),
                  DropDownTextField(
                      controller: provider.getController("state"),
                      focusNode: provider.getFocusNode("state"),
                      title: "State *",
                      fieldError: provider.getError("state"),
                      onChanged: (_) => provider.onInputChanged("state"),
                      options: states
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'zipCode', "ZIP / Postal Code *"),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'country', "Country *"),
                  const SizedBox(height: 24),
                  _buildSectionHeader("Business Details"),
                  const SizedBox(height: 10),
                  _buildBusinessTypeSelector(provider),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'yearEstablished', "Year Established (e.g., 2024)", onlyNum: true),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'gstNumber', "GST Number (Optional)"),
                  const SizedBox(height: 12),
                  _buildTextField(provider, 'panNumber', "PAN Number (Optional)"),
                  const SizedBox(height: 40),
                  _buildSubmitButton(context, provider),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField(StoreSetupProvider provider, String name, String title, {int maxLines = 1, bool onlyNum = false}) {
    return TextFieldForm(
      controller: provider.getController(name),
      focusNode: provider.getFocusNode(name),
      title: title,
      fieldError: provider.getError(name),
      onChanged: (_) => provider.onInputChanged(name),
      isEditable: !provider.isLoading,
      maxLines: maxLines,
      onlyNum: onlyNum,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primaryDarkColor.withOpacity(0.7), letterSpacing: 1.1)),
        const SizedBox(height: 4),
        Container(width: 40, height: 2, color: secondaryColor.withOpacity(0.5)),
      ],
    );
  }

  Widget _buildBusinessTypeSelector(StoreSetupProvider provider) {
    final types = ['Wholesaler', 'Manufacturer', 'Retailer'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Business Type *", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black54)),
        const SizedBox(height: 8),
        Container(
          height: 50,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
          child: Row(
            children: types.map((type) {
              bool isSelected = provider.businessType == type;
              return Expanded(
                child: GestureDetector(
                  onTap: () => provider.setBusinessType(type),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isSelected ? primaryColor.withOpacity(0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected ? Border.all(color: primaryColor.withOpacity(0.5)) : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(type, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? primaryDarkColor : Colors.grey.shade600)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, StoreSetupProvider provider) {
    return Row(
      children: [
        Expanded(
          child: FlaxButton(
            isLoading: provider.isLoading,
            onPressed: () => provider.createStore(context),
            child: const Text("Create Store", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }
}
