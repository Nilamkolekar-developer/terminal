
// import 'package:terminal/logic/controller/cliCard/drawerViewController.dart';
// import 'package:terminal/routes/routes_string.dart';
// import 'package:terminal/services/hotspot_service.dart';
// import 'package:terminal/themes/app_colors.dart';
// import 'package:terminal/utils/app_assets.dart';
// import 'package:terminal/utils/extension/extension/text_extension.dart';
// import 'package:terminal/utils/responsive_helper.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class DeviceList extends StatelessWidget {
//   DeviceList({Key? key}) : super(key: key);
//   final controller = Get.put(DrawerViewController());

//   @override
//   Widget build(BuildContext context) {
//     bool isMobile = ResponsiveHelper.isMobile(context);

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         toolbarHeight: isMobile ? 60 : 80,
//         centerTitle: true,
//         backgroundColor: AppColors.primaryColor,
//         title: ("Devices").toInter(
//           fontWeight: FontWeight.w700,
//           fontSize: isMobile ? 20 : 28,
//           color: AppColors.white,
//         ),
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: const Icon(Icons.arrow_back_ios, color: Colors.white),
//         ),
//         actions: [
//           IconButton(
//             onPressed: () => controller.refreshDiscovery(),
//             icon: const Icon(Icons.refresh, color: Colors.white),
//           ),
//         ],
//       ),
//       // Use Stack to layer the loading overlay on top of the list
//       body: Obx(() {
//         return Stack(
//           children: [
//             _buildDeviceContent(isMobile),
//             if (controller.isLoading.value) _buildLoadingOverlay(),
//           ],
//         );
//       }),
//     );
//   }

//   // Separated the Device List building logic
//   Widget _buildDeviceContent(bool isMobile) {
//     if (controller.discoveredServices.isEmpty && !controller.isLoading.value) {
//       return Center(
//         child: "No devices found".toInter(
//           fontSize: 16,
//           color: AppColors.pinkishGrey,
//           fontWeight: FontWeight.w500,
//         ),
//       );
//     }

//     return ListView.builder(
//       itemCount: controller.discoveredServices.length,
//       itemBuilder: (context, index) {
//         DiscoveredService service = controller.discoveredServices[index];
//         bool isSelected = service == controller.selectedDevice.value;

//         return Container(
//           margin: EdgeInsets.symmetric(
//             horizontal: isMobile ? 20 : 134,
//             vertical: isMobile ? 10 : 15,
//           ),
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
//           decoration: BoxDecoration(
//             color: const Color(0xffF5F5F5),
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.25),
//                 offset: const Offset(0, 4),
//                 blurRadius: 4,
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     service.name.toInter(
//                       color: Colors.black,
//                       fontSize: 15,
//                       fontWeight: FontWeight.w400,
//                     ),
//                     const SizedBox(height: 15),
//                     service.ip.toInter(
//                       color: Colors.black,
//                       fontSize: 15,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ],
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () async {
//                   if (!isSelected && !controller.isLoading.value) {
//                     // Logic for the long connection process
//                     await controller.connectToDevice(service, index);
//                     // Navigation only happens if connection is successful
//                     Get.toNamed(Routes.terminalScreen);
//                   }
//                 },
//                 child: Image.asset(
//                   AppAssets.linkImage,
//                   height: 40,
//                   width: 40,
//                   color: !isSelected ? AppColors.primaryColor : Colors.green,
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // The Full Screen Loader that blocks UI interaction
//   Widget _buildLoadingOverlay() {
//     return Container(
//       color: Colors.black.withOpacity(0.4), // Dims the background
//       child: Center(
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
//               ),
//               const SizedBox(height: 20),
//               "Establishing Connection...".toInter(
//                 color: Colors.black,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//               ),
//               const SizedBox(height: 8),
//               "This may take a few seconds".toInter(
//                 color: Colors.grey,
//                 fontSize: 12,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:terminal/logic/controller/cliCard/drawerViewController.dart';
import 'package:terminal/routes/routes_string.dart';
import 'package:terminal/themes/app_colors.dart';
import 'package:terminal/utils/app_assets.dart';
import 'package:terminal/utils/extension/extension/text_extension.dart';
import 'package:terminal/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeviceList extends StatelessWidget {
  DeviceList({Key? key}) : super(key: key);
  
  // Use Get.find if the controller was already put in CliCard, 
  // otherwise keep Get.put.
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
            onPressed: () => controller.refreshDiscovery(),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Obx(() {
        return Stack(
          children: [
            // Main list of found devices
            _buildDeviceContent(isMobile),
            
            // This loader will stay visible until the controller sets isLoading to false
            if (controller.isLoading.value) _buildLoadingOverlay(),
          ],
        );
      }),
    );
  }

  Widget _buildDeviceContent(bool isMobile) {
    // Show empty state only if not currently loading/searching
    if (controller.discoveredServices.isEmpty && !controller.isLoading.value) {
      return Center(
        child: "No devices found".toInter(
          fontSize: 16,
          color: AppColors.pinkishGrey,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return ListView.builder(
      itemCount: controller.discoveredServices.length,
      itemBuilder: (context, index) {
        final service = controller.discoveredServices[index];
        
        return Obx(() {
          // Check if this specific device is the currently active one
          bool isSelected = service.ip == controller.selectedDevice.value.ip && 
                           controller.comm.isConnected.value;

          return Container(
            margin: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 134,
              vertical: isMobile ? 10 : 15,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xffF5F5F5),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  offset: const Offset(0, 4),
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
                        fontWeight: FontWeight.w600,
                      ),
                      const SizedBox(height: 5),
                      service.ip.toInter(
                        color: Colors.grey,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    // Prevent double-tapping while connection is in progress
                    if (!controller.isLoading.value) {
                      // connectToDevice handles the navigation internally only on success
                      await controller.connectToDevice(service, index);
                    }
                  },
                  child: Image.asset(
                    AppAssets.linkImage,
                    height: 40,
                    width: 40,
                    // Green if connected, Primary if available
                    color: isSelected ? Colors.green : AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.5), // Dim background to focus on loader
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              ),
              const SizedBox(height: 20),
              "Connecting...".toInter(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 8),
              "Establishing secure link with VCI".toInter(
                color: Colors.grey,
                fontSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}