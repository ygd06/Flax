import 'package:flax/core/data/user_provider.dart';
import 'package:flax/features/auth/provider/login_provider.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final seller = userProvider.seller;

    if (seller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            padding: const EdgeInsets.all(16),
            icon: const Icon(FontAwesomeIcons.penToSquare,size: 24, color: primaryDarkColor),
            onPressed: () {
              Navigator.pushNamed(context, RoutePath.editProfileScreen,arguments: {"seller":seller});
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => userProvider.refreshUser(),
        color: primaryColor,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(seller,context),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildSectionTitle("My Information"),
                    _buildMenuCard(
                      icon: FontAwesomeIcons.briefcase,
                      color: Colors.purple,
                      title: "Store Details",
                      subtitle: "Role, Permissions, Business ID",
                      onTap: () => _showWorkDetailsSheet(context, seller),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      icon: FontAwesomeIcons.userCheck,
                      color: Colors.blue,
                      title: "Account Details",
                      subtitle: "Status, Verification, Timestamps",
                      onTap: () => _showAccountDetailsSheet(context, seller),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      icon: FontAwesomeIcons.mobileScreenButton,
                      color: Colors.redAccent,
                      title: "Security",
                      subtitle: "${seller.loggedInDevices.length} Active Sessions",
                      onTap: () => _showDevicesSheet(context, seller),
                    ),
                    const SizedBox(height: 140),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Seller user,context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: primaryColor,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primaryColor,
            primaryColor.withOpacity(0.001),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [

            Container(
              height: 90,
              width: 90,
              decoration: const BoxDecoration(
                color: primaryBrightLight,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Center(
                child: user.profilePicUrl.isNotEmpty
                    ? Image.network(user.profilePicUrl, fit: BoxFit.cover)
                    : const Icon(FontAwesomeIcons.user, color: primaryColor, size: 50),
              ),
            ),

            const SizedBox(height: 14),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              user.role,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
              ),
            ),

            if(user.businessId.isEmpty)...[
            const SizedBox(height: 18),
            Pressable(
              onTap: () {
                Navigator.pushNamed(context, RoutePath.storeSetup);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    vertical: 10, horizontal: 20),
                decoration: BoxDecoration(
                  color:  Colors.white,

                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Set Up Store",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color:  secondaryColor

                      ),
                    ),
                    SizedBox(width: 8),
                    Icon( FontAwesomeIcons.store,

                        size: 18,
                        color:secondaryColor

                    )
                  ],
                ),
              ),
            ),
            ],
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _buildQuickInfo(
                    FontAwesomeIcons.envelope,
                    (user.email.contains("flax.com"))
                        ? "Email not added yet"
                        : user.email,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Divider(
                      color: Colors.white.withOpacity(0.3),
                      height: 1,
                    ),
                  ),
                  _buildQuickInfo(
                    FontAwesomeIcons.phone,
                    user.phone,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.grey[600], size: 16),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:  TextStyle(color: Colors.grey[700], fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      child: Pressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Icon(FontAwesomeIcons.chevronRight, size: 16, color: Colors.grey[300]),
            ],
          ),
        ),
      ),
    );
  }

  void _showWorkDetailsSheet(BuildContext context, Seller user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.6,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(child: Column(
            children: [
              _buildSheetHeader(context, "Store Details"),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    _buildSheetSectionTitle("General"),
                    _buildDetailRow("Business ID", user.businessId.isEmpty ? "Not Assigned" : user.businessId),
                    _buildDetailRow("Role", user.role),
                    const Divider(height: 30),
                    _buildSheetSectionTitle("Permissions"),
                    user.permissions.isEmpty
                        ? const Text("No specific permissions assigned.")
                        : Column(
                      children: user.permissions.map((p) => _buildDetailRow(p, "Allowed")).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ))
        ),
      ),
    );
  }

  void _showAccountDetailsSheet(BuildContext context, Seller user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.6,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(child: Column(
            children: [
              _buildSheetHeader(context, "Account Details"),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    _buildSheetSectionTitle("Status"),
                    _buildDetailRow("Account Status", user.status),
                    _buildDetailRow("Verification", user.verification),
                    const Divider(height: 30),
                    _buildSheetSectionTitle("Timeline"),
                    _buildDetailRow("Created On", DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(user.createdOn))),
                    _buildDetailRow("Last Login", DateFormat.yMMMd().add_jm().format(DateTime.fromMillisecondsSinceEpoch(user.lastLogin))),
                  ],
                ),
              ),
            ],
          ))
        ),
      ),
    );
  }

  void _showDevicesSheet(BuildContext context, Seller user) {
    final authProvider = Provider.of<LoginProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(child: Column(
            children: [
              _buildSheetHeader(context, "Active Sessions"),
              Expanded(
                child: user.loggedInDevices.isEmpty
                    ? const Center(child: Text("No active sessions found."))
                    : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: user.loggedInDevices.length,
                  separatorBuilder: (context, index) =>
                  const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final device = user.loggedInDevices[index];
                    return Container(
                      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                            primaryColor.withOpacity(0.1),
                            child: Icon(
                              device.deviceType
                                  .toLowerCase()
                                  .contains('android')
                                  ? FontAwesomeIcons.android
                                  : FontAwesomeIcons.apple,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  device.deviceName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "IP: ${device.ipAddress}",
                                  style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 11),
                                ),
                                Text(
                                  DateFormat('dd MMM').format(
                                      DateTime.fromMillisecondsSinceEpoch(
                                          device.lastLogin)),
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              confirmationPopUp(
                                context,
                                title: 'Remove Device?',
                                body:
                                'Are you sure you want to log out ${device.deviceName}?',
                                proceed: () async {
                                  await userProvider.removeDeviceSession(
                                      device.deviceId
                                  );
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                              );
                            },
                            icon: const Icon(
                              FontAwesomeIcons.trashCan,
                              color: Colors.redAccent,
                              size: 18,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    );
                  },
                ),
              ),
              _buildSecurityActions(context, authProvider),
            ],
          )),
        ),
      ),
    );
  }

  Widget _buildSecurityActions(BuildContext context, LoginProvider authProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: Column(
        children: [
          Pressable(
            onTap: () {
              confirmationPopUp(
                context,
                title: 'Please Confirm',
                body: 'This will log you out from all other active sessions.',
                proceed: () {
                  authProvider.logoutFromOtherDevices(context);
                },
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: secondaryColor.withOpacity(0.2)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FontAwesomeIcons.mobileScreen, color: secondaryColor, size: 20),
                  SizedBox(width: 12),
                  Text(
                    "Logout From Other Devices",
                    style: TextStyle(
                      color: secondaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Pressable(
            onTap: () {
              confirmationPopUp(
                context,
                title: 'Confirm Logout',
                body: 'Are you sure you want to log out?',
                proceed: () async {
                  await authProvider.logoutUser(context);
                },
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FontAwesomeIcons.rightFromBracket, color: Colors.redAccent, size: 20),
                  SizedBox(width: 12),
                  Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheetHeader(BuildContext context, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
              child: const Icon(FontAwesomeIcons.xmark, size: 20),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSheetSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          color: primaryColor.withOpacity(0.8),
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "N/A" : value,
              textAlign: TextAlign.end,
              style: const TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}