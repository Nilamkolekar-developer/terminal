import 'package:terminal/logic/controller/cliCard/drawerViewController.dart';
import 'package:terminal/routes/routes_string.dart';
import 'package:terminal/services/hotspot_service.dart';
import 'package:terminal/themes/app_colors.dart';
import 'package:terminal/utils/app_assets.dart';
import 'package:terminal/utils/extension/extension/text_extension.dart';
import 'package:terminal/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeviceList extends StatelessWidget {
  DeviceList({Key? key}) : super(key: key);
  final controller = Get.put(DrawerViewController());
  @override
  Widget build(BuildContext context) {
    bool isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: isMobile ? 60 : 80,
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
        title: ("Devices").toInter(
          fontWeight: FontWeight.w700,
          fontSize: isMobile ? 20 : 28,
          color: AppColors.white,
        ),
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {
              controller.refreshDiscovery();
            },
            icon: Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          // While searching for devices
          return Center(
            child: SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                backgroundColor: AppColors.primaryColor.withValues(alpha: 0.3),
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryColor,
                ),
              ),
            ),
          );
        } else if (controller.discoveredServices.isEmpty) {
          // No devices found
          return Center(
            child: "No devices found".toInter(
              fontSize: 16,
              color: AppColors.pinkishGrey,
              fontWeight: FontWeight.w500,
            ),
          );
        } else {
          // List of found devices
          return ListView.builder(
            itemCount: controller.discoveredServices.length,
            itemBuilder: (context, index) {
              return Obx(() {
                DiscoveredService service =
                    controller.discoveredServices[index];
                bool isSelected = service == controller.selectedDevice.value;

                return Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 134,
                    vertical: isMobile ? 10 : 15,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xffF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        offset: Offset(0, 4),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            service.name.toInter(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                            SizedBox(height: 15),
                            service.ip.toInter(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                      ),
//                       GestureDetector(
//                         onTap: () => isSelected
// ? null
//  : controller.connectToDevice(service, index),

// // Get.offAllNamed(Routes.terminalScreen);
//  child: Image.asset(
//  AppAssets.linkImage,
//  height: 40,
//  width: 40,
//  color: !isSelected
//  ? AppColors.primaryColor
//  : Colors.green,
//  ),
//    ),
                      GestureDetector(
                        onTap: () async {
                          if (!isSelected) {
                            // Show a loading snackbar or indicator if you want
                            Get.rawSnackbar(
                                message: "Connecting to ${service.name}...");

                            // Use the port from the service!
                            // await controller.connectToDevice(service, index);
                            // This forces the RP1210 logic path
                            await controller.connectToDevice(service, index,
                             );

                            // Check if the controller now says we are connected
                            // if (controller.isSocketConnected.value) {
                            Get.toNamed(Routes.terminalScreen);
                            // } else {
                            //   Get.snackbar("Error", "Failed to connect to device");
                            // }
                          }
                        },
                        child: Image.asset(
                          AppAssets.linkImage,
                          height: 40,
                          width: 40,
                          color: !isSelected
                              ? AppColors.primaryColor
                              : Colors.green,
                        ),
                      ),
                    ],
                  ),
                );
                /*   return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryColor,
                    radius: 16,
                    child: Image.asset(AppAssets.wifiImage),
                  ),
                  title: service.name.toInter(
                    color: AppColors.primaryTextColor.withValues(alpha: 0.8),
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  subtitle: "${service.ip}:${service.port}".toInter(
                    color: AppColors.secondaryTextColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  trailing: GestureDetector(
                    onTap: () =>
                        isSelected ? null : controller.connectToDevice(service),
                    child: (isSelected ? "Connected" : "Connect").toInter(
                      color: isSelected
                          ? AppColors.primaryColor
                          : AppColors.primaryTextColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );*/
              });
            },
          );
        }
      }),
    );
  }
}
