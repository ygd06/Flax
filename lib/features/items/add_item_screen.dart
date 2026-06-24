import 'dart:io';

import 'package:flax/features/items/providers/add_item_provider.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/media_widgets.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class AddItemScreen extends StatelessWidget {
  final String primaryCategoryId;
  final String categoryName;
  final List<String> parentCategoryIds;
  final List<Map<String, String?>> parentBreadcrumbs;

  const AddItemScreen({
    super.key,
    required this.primaryCategoryId,
    required this.categoryName,
    required this.parentCategoryIds,
    required this.parentBreadcrumbs,
  });

  @override
  Widget build(BuildContext context) {

    return ChangeNotifierProvider(
      create: (_) => AddItemProvider()..init(primaryCategoryId, parentCategoryIds),
      child: Consumer<AddItemProvider>(
        builder: (context, provider, child) {
          return Pressable(
            onTap: provider.unfocusAll,
            child: Scaffold(
              backgroundColor: primaryScaffoldColor,
              appBar: AppBar(
                title: const Text(
                  "New Listing",
                  style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [primaryColor.withOpacity(0.5), primaryColor.withOpacity(0.001)],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: _buildCompletionTracker(context, provider),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBreadcrumbs(context, parentBreadcrumbs),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: primaryColor.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(FontAwesomeIcons.folderOpen, color: primaryColor, size: 18),
                          const SizedBox(width: 8),
                          Flexible(child: Text("Category: $categoryName", style: const TextStyle(fontWeight: FontWeight.w600, color: primaryDarkColor, fontSize: 13))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionHeader("Product Media", context, "Upload up to 5 images and 2 videos of your product. The first image you upload will be used as the main thumbnail for your product listing. We recommend using high-quality images with a 4:5 aspect ratio for the best appearance."),
                    const SizedBox(height: 12),
                    _buildMediaList(context, provider),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Core Details", context, "Provide the essential details about your product. The Product Name is crucial for searches. Brand and Origin help customers make informed decisions. The Description should be a concise summary (up to 200 characters). You can add more detailed information in the 'Information' sections below."),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.nameController,
                      focusNode: provider.nameFocus,
                      fieldError: provider.nameError,
                      onChanged: (_) => provider.clearError('name'),
                      title: "Product Name *",
                      hintText: "e.g., Slim Fit Oxford Shirt",
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFieldForm(
                            controller: provider.brandController,
                            focusNode: provider.brandFocus,
                            fieldError: provider.brandError,
                            onChanged: (_) => provider.clearError('brand'),
                            title: "Brand",
                            hintText: "e.g. Zara",
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFieldForm(
                            controller: provider.originController,
                            focusNode: provider.originFocus,
                            fieldError: provider.originError,
                            onChanged: (_) => provider.clearError('origin'),
                            title: "Origin",
                            hintText: "e.g. India",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.descController,
                      focusNode: provider.descFocus,
                      fieldError: provider.descError,
                      onChanged: (_) => provider.clearError('desc'),
                      title: "Description",
                      hintText: "Keep it concise (max 100 chars). You can add multiple information blocks below for detailed specs.",
                      maxLines: 4,
                      maxLength: 200,
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Pricing & Inventory", context, "Define your pricing strategy here. 'Base Price' is the standard price per unit. 'Sale Price' is an optional, lower price for promotions. 'Total Stock' will be automatically calculated if you add product variants (like different colors and sizes). You can also set a 'Minimum Order Quantity' (MOQ) and an estimated 'Dispatch Time'."),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.basePriceController,
                      focusNode: provider.basePriceFocus,
                      fieldError: provider.basePriceError,
                      onChanged: (_) => provider.clearError('price'),
                      title: "Base Price *",
                      hintText: "0.00",
                      onlyNum: true,
                      prefixIcon: const Icon(FontAwesomeIcons.rupeeSign, size: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.discountPriceController,
                      focusNode: provider.discountPriceFocus,
                      fieldError: provider.discountPriceError,
                      title: "Sale Price",
                      hintText: "Sale Price Per Piece (Optional)",
                      prefixIcon: Icon(FontAwesomeIcons.tag, size: 16, color: Colors.grey),
                      onlyNum: true,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.stockController,
                      focusNode: provider.stockFocus,
                      fieldError: provider.stockError,
                      onChanged: (_) => provider.clearError('stock'),
                      title: "Total Stock *",
                      hintText: "Auto-sum for variants",
                      onlyNum: true,
                      isEditable: provider.savedVariantGroups.isEmpty,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.skuController,
                      focusNode: provider.skuFocus,
                      fieldError: provider.skuError,
                      title: "SKU",
                      hintText: "Auto-generated",
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.moqController,
                      focusNode: provider.moqFocus,
                      fieldError: provider.moqError,
                      title: "Minimum Order Quantity",
                      hintText: "10",
                      onlyNum: true,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.leadTimeController,
                      focusNode: provider.leadTimeFocus,
                      fieldError: provider.leadTimeError,
                      title: "Dispatch Time",
                      hintText: "2 Days",
                      onlyNum: true,
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Wholesale Tiers", context, "Encourage larger orders by offering wholesale pricing. You can set multiple tiers, for example: buy 10 or more for ₹400 each, buy 50 or more for ₹380 each. This is a great way to attract bulk buyers."),
                    const SizedBox(height: 4),
                    const Text("Discounts for bulk orders.", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: primaryBorderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFieldForm(
                                  controller: provider.tierQtyController,
                                  focusNode: provider.tierQtyFocus,
                                  fieldError: provider.tierQtyError,
                                  title: "Min Qty",
                                  hintText: "e.g. 10",
                                  onlyNum: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFieldForm(
                                  controller: provider.tierPriceController,
                                  focusNode: provider.tierPriceFocus,
                                  fieldError: provider.tierPriceError,
                                  title: "Unit Price",
                                  hintText: "e.g. 450",
                                  onlyNum: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          FlaxButton(
                            size: ButtonSize.small,
                            variant: ButtonVariant.success,
                            onPressed: () => provider.addTempTier(context),
                            child: const Text("Add Tier"),
                          ),
                        ],
                      ),
                    ),
                    if (provider.savedTiers.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: provider.savedTiers.asMap().entries.map((entry) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  Icon(FontAwesomeIcons.layerGroup, size: 16, color: Colors.blue.shade700),
                                  const SizedBox(width: 12),
                                  Text("Buy ${entry.value.minQuantity}+", style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  Text("₹${entry.value.pricePerUnit}", style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 12),
                                  Pressable(
                                    onTap: () => provider.removeTier(entry.key),
                                    child: const Icon(FontAwesomeIcons.xmark, size: 18, color: Colors.red),
                                  )
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Product Variants *", context, "Create different versions of your product. For apparel, this is typically used for colors and sizes. For each color, you can add multiple sizes and specify the stock available for each specific size. The total stock will be calculated automatically based on your variant inventory."),
                    const SizedBox(height: 4),
                    const Text("Add colors and their available sizes.", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: primaryBorderColor),
                        borderRadius: BorderRadius.circular(12),
                        color: primaryColor.withOpacity(0.04),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFieldForm(
                            controller: provider.variantColorController,
                            focusNode: provider.variantColorFocus,
                            fieldError: provider.variantColorError,
                            onChanged: (_) => provider.clearError('variantColor'),
                            title: "Color Name",
                            hintText: "e.g., Navy Blue",
                          ),
                          const SizedBox(height: 12,),
                          TextFieldForm(
                            controller: provider.variantHexController,
                            focusNode: provider.variantHexFocus,
                            title: "Hex (Optional)",
                            hintText: "#FFFFFF",
                            fieldError: provider.variantHexError,
                          ),
                          const SizedBox(height: 16),
                          const Text("Available Sizes:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(0),
                            itemCount: provider.tempSizeRows.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (ctx, index) {
                              final isLastRow = index == provider.tempSizeRows.length - 1;

                              return Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFieldForm(
                                      controller: provider.tempSizeRows[index].size,
                                      focusNode: provider.tempSizeRows[index].sizeFocus,
                                      fieldError: provider.tempSizeRows[index].sizeError,
                                      hintText: "Size",
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 2,
                                    child: TextFieldForm(
                                      controller: provider.tempSizeRows[index].qty,
                                      focusNode: provider.tempSizeRows[index].qtyFocus,
                                      fieldError: provider.tempSizeRows[index].qtyError,
                                      hintText: "Qty",
                                      onlyNum: true,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 3,
                                    child: TextFieldForm(
                                      controller: provider.tempSizeRows[index].sku,
                                      focusNode: provider.tempSizeRows[index].skuFocus,
                                      hintText: "SKU (Opt)",
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      isLastRow ? FontAwesomeIcons.circlePlus : FontAwesomeIcons.circleMinus,
                                      color: isLastRow ? Colors.blue : Colors.red,
                                    ),
                                    onPressed: () {
                                      if (isLastRow) {
                                        provider.addSizeRow();
                                      } else {
                                        provider.removeSizeRow(index);
                                      }
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FlaxButton(
                              size: ButtonSize.small,
                              variant: ButtonVariant.success,
                              onPressed: () => provider.addVariantGroup(context),
                              child: const Text("Save Color Group"),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (provider.savedVariantGroups.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text("Edit Inventory", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.savedVariantGroups.length,
                        itemBuilder: (context, index) {
                          final group = provider.savedVariantGroups[index];
                          final sortedSizes = List<Map<String, dynamic>>.from(group.sizes)..sort((a, b) => sortSizes(a['size'], b['size']));

                          Color displayColor;
                          if (group.colorHex != null && group.colorHex!.isNotEmpty) {
                            try {
                              String hex = group.colorHex!.replaceAll('#', '');
                              if (hex.length == 6) hex = 'FF$hex';
                              displayColor = Color(int.parse(hex, radix: 16));
                            } catch (e) {
                              displayColor = Colors.grey.shade300;
                            }
                          } else {
                            displayColor = getColorFromName(group.colorName).color;
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: primaryScaffoldColor,
                                        shape: BoxShape.rectangle,
                                        borderRadius: const BorderRadius.all(Radius.circular(100)),
                                        border: Border.all(color: Colors.grey.shade400, width: 0.75),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircleAvatar(backgroundColor: displayColor, radius: 12,),
                                          const SizedBox(width: 6),
                                          Text(group.colorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          if (group.colorHex != null && group.colorHex!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(left: 4.0),
                                              child: Text(group.colorHex!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                            ),
                                          const SizedBox(width: 8),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Pressable(
                                        onTap: ()=>provider.removeVariantGroup(index),
                                        child: const Icon(FontAwesomeIcons.trash, color: Colors.red, size: 16)
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: sortedSizes.map((s) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: primaryColor.withOpacity(0.2))
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("${s['size']} (${s['qty']})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        const SizedBox(width: 8),
                                        Pressable(
                                            onTap: () => provider.removeSpecificVariant(group.colorName, s['size']),
                                            child: const Icon(FontAwesomeIcons.xmark, size: 12, color: Colors.red)
                                        )
                                      ],
                                    ),
                                  )).toList(),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 24),

                    _buildSectionHeader("Specifications *", context, "Provide technical or specific details about your product. Use key-value pairs to list specifications like 'Material: Cotton', 'Fit: Slim Fit', or 'Weight: 250g'. This information helps customers understand your product better and reduces returns."),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: primaryBorderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFieldForm(
                                  controller: provider.specKeyController,
                                  focusNode: provider.specKeyFocus,
                                  fieldError: provider.specKeyError,
                                  title: "Key",
                                  hintText: "e.g. Material",
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFieldForm(
                                  controller: provider.specValueController,
                                  focusNode: provider.specValueFocus,
                                  fieldError: provider.specValueError,
                                  title: "Value",
                                  hintText: "e.g. Cotton",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          FlaxButton(
                            size: ButtonSize.small,
                            variant: ButtonVariant.success,
                            onPressed: provider.addTempSpec,
                            child: const Text("Add Spec"),
                          ),
                        ],
                      ),
                    ),
                    if (provider.savedSpecs.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: provider.savedSpecs.asMap().entries.map((entry) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  Text(entry.value.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Text(" : "),
                                  Text(entry.value.value),
                                  const Spacer(),
                                  InkWell(
                                    onTap: () => provider.removeSpec(entry.key),
                                    child: const Icon(FontAwesomeIcons.xmark, size: 18, color: Colors.red),
                                  )
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Information *", context, "Add rich content sections to your product page. You can create blocks of information with a title, a detailed description, and an optional image. This is perfect for sections like 'About the Brand', 'Care Instructions', 'Features', or a 'Size Guide'."),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: primaryBorderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextFieldForm(
                                  controller: provider.infoTitleController,
                                  focusNode: provider.infoTitleFocus,
                                  fieldError: provider.infoTitleError,
                                  title: "Title",
                                  hintText: "e.g. About the Brand",
                                ),
                              ),
                              const SizedBox(width: 12),
                              Pressable(
                                onTap: provider.pickInfoImage,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          border: Border.all(color: Colors.grey.shade300),
                                          borderRadius: BorderRadius.circular(8),
                                          image: provider.tempInfoImage != null
                                              ? DecorationImage(image: FileImage(provider.tempInfoImage!), fit: BoxFit.cover)
                                              : null
                                      ),
                                      child: provider.tempInfoImage == null
                                          ? const Icon(FontAwesomeIcons.image, size: 20, color: Colors.grey)
                                          : null,
                                    ),
                                    if(provider.tempInfoImage != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: InkWell(
                                          onTap: provider.clearInfoImage,
                                          child: const Text("Clear", style: TextStyle(fontSize: 10, color: Colors.red)),
                                        ),
                                      )
                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFieldForm(
                            controller: provider.infoDescController,
                            focusNode: provider.infoDescFocus,
                            fieldError: provider.infoDescError,
                            title: "Description",
                            hintText: "e.g. Zara is a Spanish apparel retailer...",
                            maxLines: 4,
                          ),
                          const SizedBox(height: 12),
                          FlaxButton(
                            size: ButtonSize.small,
                            variant: ButtonVariant.success,
                            onPressed: provider.addTempInfo,
                            child: const Text("Add Information"),
                          ),
                        ],
                      ),
                    ),
                    if (provider.savedInfos.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: provider.savedInfos.asMap().entries.map((entry) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if(entry.value.imageFile != null)
                                    Container(
                                      width: 40, height: 40,
                                      margin: const EdgeInsets.only(right: 12),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          image: DecorationImage(image: FileImage(entry.value.imageFile!), fit: BoxFit.cover)
                                      ),
                                    ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(entry.value.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text(entry.value.content),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () => provider.removeInfo(entry.key),
                                    child: const Icon(FontAwesomeIcons.xmark, size: 18, color: Colors.red),
                                  )
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 40),

                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddImagesDialog(BuildContext context, AddItemProvider provider) {
    guidancePopUp(
      context,
      title: "Add Product Photos",
      body: "Please select portrait 4:5 (vertical) images for the best look on your product page.",
      onProceed: () => provider.pickImages(context),
      proceedText: "Continue",
    );
  }

  void _showAddVideoDialog(BuildContext context, AddItemProvider provider) {
    guidancePopUp(
      context,
      title: "Add Product Video",
      body: "Please select a portrait (vertical) video for the best look on your product page.",
      onProceed: () => provider.pickVideo(context),
      proceedText: "Continue",
    );
  }

  Widget _buildCompletionTracker(BuildContext context, AddItemProvider provider) {
    final percentage = (provider.completionPercentage * 100).toInt();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
          border: Border(top: BorderSide(color: Colors.grey.shade200))),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  "Progress",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryDarkColor.withOpacity(0.8)),
                ),
                const Spacer(),
                Text(
                  "$percentage%",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: (percentage == 100 )?
                  primarySuccessColor : primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: provider.completionPercentage,
              backgroundColor: Colors.grey.shade200,
              valueColor:  AlwaysStoppedAnimation<Color>(
                  (percentage  == 100 )?
                  primarySuccessColor : primaryColor),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            if(percentage == 100)...[
              const SizedBox(height: 16,),
              SizedBox(
                width: double.infinity,
                child: FlaxButton(
                  isLoading: provider.isLoading,
                  variant: ButtonVariant.success,
                  onPressed: () async {
                    bool success = await provider.submitItem(context);
                    if (success && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Publish Item", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumbs(BuildContext context, List<Map<String, String?>> breadcrumbs) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: breadcrumbs.map((breadcrumb) {
          final isLast = breadcrumb == breadcrumbs.last;
          final name = (breadcrumb['name'] == 'Root' || breadcrumb['name'] == null)
              ? 'All'
              : breadcrumb['name'];

          return Row(
            children: [
              Text(
                name!,
                style: TextStyle(
                  color: isLast ? primaryDarkColor : Colors.grey.shade400,
                  fontWeight: isLast ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(FontAwesomeIcons.chevronRight, size: 14, color: Colors.grey.shade400),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMediaList(BuildContext context, AddItemProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              clipBehavior: Clip.antiAlias,
              width: 160,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300,),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Pressable(

                onTap: () => _showAddImagesDialog(context, provider),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FontAwesomeIcons.image, color: primaryColor.withOpacity(0.7)),
                    const SizedBox(height: 4),
                    Text("Photos *\n(${provider.selectedImages.length}/5)", textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                  ],
                ),)
          ),
          const SizedBox(width: 12),
          if(provider.selectedVideos.length < 2) ...[
            Container(
                width: 160,
                height: 200,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300, ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Pressable(
                  onTap: () => _showAddVideoDialog(context, provider),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(FontAwesomeIcons.video, color: Colors.deepPurple.withOpacity(0.7)),
                      const SizedBox(height: 4),
                      Text("Video\n(${provider.selectedVideos.length}/2)", textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                    ],
                  ),)
            ),
            const SizedBox(width: 12),
          ],
          ...provider.selectedImages.asMap().entries.map((entry) {
            return Stack(
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 160,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(image: FileImage(entry.value), fit: BoxFit.cover),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                ),
                Positioned(
                  right: 16, top: 4,
                  child: Pressable(
                    onTap: () => provider.removeImage(entry.key),
                    child: Container(
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                      padding: const EdgeInsets.all(4),
                      child: const Icon(FontAwesomeIcons.xmark, color: Colors.red, size: 14),
                    ),
                  ),
                ),
                if (entry.key == 0)
                  Positioned(
                    bottom: 0, left: 0, right: 12,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12))
                      ),
                      alignment: Alignment.center,
                      child: const Text("MAIN", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ),
                  )
              ],
            );
          }),
          ...provider.selectedVideos.asMap().entries.map((entry) {
            final index = entry.key;
            final videoSource = entry.value;

            final String key = videoSource.path;

            return Stack(
              key: ValueKey(key),
              alignment: Alignment.center,
              children: [
                Container(
                  width: 160,
                  height: 200,
                  margin: const EdgeInsets.only(right: 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12)
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoThumbnail(
                          source: videoSource,
                          fit: BoxFit.cover
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(FontAwesomeIcons.play,
                            color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 16 + 4,
                  top: 4,
                  child: Pressable(
                    onTap: () => provider.removeVideo(index),
                    child: Container(
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white
                      ),
                      padding: const EdgeInsets.all(4),
                      child: const Icon(FontAwesomeIcons.xmark,
                          color: Colors.red, size: 14),
                    ),
                  ),
                ),
              ],
            );
          })
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context, String infoBody) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: primaryDarkColor.withOpacity(0.7),
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => infoPopUp(context, title, infoBody),
              child: Icon(FontAwesomeIcons.circleInfo, size: 16, color: Colors.grey.shade400),
            )
          ],
        ),
        const SizedBox(height: 4),
        Container(width: 40, height: 2, color: secondaryColor.withOpacity(0.5)),
      ],
    );
  }
}