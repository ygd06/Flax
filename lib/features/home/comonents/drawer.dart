import 'package:flax/widgets/pop_ups.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // final dataProvider = Provider.of<DataProvider>(context);
    // final user = dataProvider.currentUser;

    return Drawer(
      backgroundColor: Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topRight: Radius.circular(0),
            bottomRight: Radius.circular(0)
        ), // Standard Drawer shape
      ),
      child: SafeArea(
        child: Column(
          children: [
            // if (user != null)
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          // openWebPage(companyWebsiteLink);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                "assets/images/app_logo.png",
                                width: 24,
                                height: 24,
                                fit: BoxFit.cover,
                                errorBuilder: (c, o, s) => const Icon(Icons.code, size: 24, color: Colors.grey),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Powered By",
                                    style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 8,
                                        letterSpacing: 1.2,
                                        fontWeight: FontWeight.w500
                                    ),
                                  ),
                                  const Text(
                                    "Off-Look Innovations",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                        color: Colors.black87
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      _buildDrawerItem(
                        icon: Icons.logout_rounded,
                        title: "Log Out",
                        textColor: Colors.red.shade700,
                        iconColor: Colors.red.shade700,
                        bgColor: Colors.red.shade50,
                        onTap: () {
                          confirmationPopUp(context, proceed: (){
                            // dataProvider.logoutUser(context);
                          }, title: "Log Out", body: "Are you sure you want to log out of InLook?");
                        },
                      ),
                    ],
                  ),
                ),
              ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),
                physics: BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildDrawerItem(
                      icon: Icons.security_outlined,
                      title: "Security",
                      onTap: () {
                        // Navigator.pushNamed(context, RoutePath.securityScreen);
                      },
                    ),
                    // _buildDrawerItem(
                    //   icon: Icons.contacts,
                    //   title: "Contacts",
                    //   onTap: () {
                    //     Navigator.pushNamed(context, RoutePath.contactsScreen);
                    //   },
                    // ),

                  ],
                ),
              ),
            ),


          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
    Color? bgColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: bgColor == null ? Border.all(color: Colors.grey.shade200) : null,
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: iconColor ?? Colors.black87, size: 22),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: iconColor?.withOpacity(0.5) ?? Colors.grey.shade300),
      ),
    );
  }

}