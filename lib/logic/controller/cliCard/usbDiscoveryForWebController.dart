import 'dart:async';
import 'dart:typed_data';
import 'package:ap_dongle_comm/utils/commController.dart';
import 'package:ap_dongle_comm/utils/dongleComm.dart';
import 'package:flutter/material.dart';
import 'package:terminal/routes/routes_string.dart';
import 'package:terminal/services/usb_socket_service_web.dart';
import 'package:get/get.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'package:terminal/logic/controller/cliCard/terminalController.dart';
import 'package:ap_dongle_comm/utils/enums/connectivity.dart';

class UsbController extends GetxController {
  UsbSerialService? _service;
  var availablePorts = <String>[].obs;
  var isLoading = false.obs;
  var isConnected = false.obs;
  var selectedAddress = "".obs;
  late DongleComm dongleComm;
  @override
  void onInit() {
    super.onInit();
    refreshPorts();
  }

  // void refreshPorts() {
  //   availablePorts.value = SerialPort.availablePorts;
  // }

  // Future<bool> connectViaRP1210Handshake(DongleComm? dongleComm) async {
  //   print("🛠️ [RP1210-USB] Starting RP1210 Protocol Sequence...");

  //   if (dongleComm == null) return false;

  //   try {
  //     return true;
  //   } catch (e) {
  //     print("💥 [RP1210-USB] Handshake Exception: $e");
  //     return false;
  //   }
  // }

  void refreshPorts() {
    isLoading.value = true;

    final ports = SerialPort.availablePorts;
    List<String> detectedPorts = [];

    for (final address in ports) {
      try {
        final port = SerialPort(address);

        final vid = port.vendorId ?? 0;
        final pid = port.productId ?? 0;
        final name = port.productName ?? "Unknown";

        print("🔍 Checking Port: $address → $name | VID: $vid | PID: $pid");

        // CP210x (Silicon Labs)
        bool isCp210x = vid == 4292;

        // CH340
        bool isCh340 = vid == 6790;

        if (isCp210x || isCh340) {
          print("✅ VCI Detected on $address");
          detectedPorts.add(address);
        }

        port.dispose(); // VERY IMPORTANT
      } catch (e) {
        print("❌ Error reading port $address: $e");
      }
    }

    availablePorts.value = detectedPorts;
    isLoading.value = false;

    print("🎯 Final Detected VCI Ports: $detectedPorts");
  }

  Future<bool> openPhysicalUsbPort(String address, int baud, vciType) async {
    final CommController comm = Get.find<CommController>();
    print("🔌 [USB-HW] Attempting to open $address at $baud baud...");

    int attempt = 0;
    while (attempt < 3) {
      attempt++;
      try {
        await comm.connectDesktopUsb(address, baud,vciType);
        print("✅ [USB-HW] Port opened successfully on attempt $attempt.");
        return true;
      } catch (e) {
        print(
            "⚠️ [USB-HW] Attempt $attempt failed: Port busy. Retrying in 1s...");
        await Future.delayed(const Duration(seconds: 1));
      }
    }
    return false;
  }

  // Future<void> connectToUsb(String address, {bool isRP1210 = false}) async {
  //   print("--------------------------------------------------");
  //   print(
  //       "🚀 [START] Desktop USB Connect | Mode: ${isRP1210 ? 'RP1210' : 'Standard'}");
  //   isLoading.value = true;
  //   final CommController comm = Get.find<CommController>();

  //   try {
  //     if (comm.isConnected.value) {
  //       print("🧹 [USB] Closing existing connection...");
  //       await comm.disconnect();
  //       await Future.delayed(const Duration(milliseconds: 500));
  //     }
  //     int targetBaud = 115200;
  //     final tempPort = SerialPort(address);
  //     if (tempPort.vendorId == 4292) targetBaud = 460800;
  //     tempPort.dispose();
  //     bool portOpened = await openPhysicalUsbPort(address, targetBaud);
  //     if (!portOpened)
  //       throw Exception("Failed to open USB port after retries.");
  //     final dongleComm = DongleComm(comm: comm, isChannel: true);
  //     comm.connectivity.value =
  //         isRP1210 ? Connectivity.rp1210Usb : Connectivity.usb;

  //     print("⌛ [USB] Stabilization delay...");
  //     await Future.delayed(const Duration(milliseconds: 500));
  //     comm.clearBuffer();

  //     bool success = true;
  //     if (isRP1210) {
  //       success = await connectViaRP1210Handshake(dongleComm);
  //     }

  //     if (success) {
  //       print("🎯 [FINAL] Initializing Terminal UI...");
  //       TerminalController terminal;

  //       if (Get.isRegistered<TerminalController>()) {
  //         terminal = Get.find<TerminalController>();
  //       } else {
  //         terminal = Get.put(TerminalController());
  //       }
  //       print("🟢 Setting mode on controller hash: ${terminal.hashCode}");
  //       terminal.dongleComm = dongleComm;
  //       terminal.isRp1210.value = isRP1210;
  //       terminal.clearLogs();
  //       Get.toNamed(Routes.terminalScreen);
  //     } else {
  //       throw Exception("Protocol initialization failed.");
  //     }
  //   } catch (e) {
  //     print("🛑 [FINAL] USB Connection Error: $e");
  //     Get.snackbar("Connection Failed", e.toString());
  //     await comm.disconnect();
  //   } finally {
  //     isLoading.value = false;
  //     print("--------------------------------------------------");
  //   }
  // }

  Future<void> connectToUsb(String address, {bool isRP1210 = false, required vciType}) async {
    print("--------------------------------------------------");
    print(
        "🚀 [START] Desktop USB Connect | Mode: ${isRP1210 ? 'RP1210' : 'Standard'}");

    isLoading.value = true;
    final CommController comm = Get.find<CommController>();

    try {
      // 1️⃣ Close existing connection
      if (comm.isConnected.value) {
        print("🧹 Closing existing connection...");
        await comm.disconnect();
        await Future.delayed(const Duration(milliseconds: 400));
      }

      // 2️⃣ Detect hardware & decide baud
      final tempPort = SerialPort(address);
      final vid = tempPort.vendorId ?? 0;
      final pid = tempPort.productId ?? 0;
      final name = tempPort.productName ?? "Unknown";

      print("🔍 Device Info → Name: $name | VID: $vid | PID: $pid");

      int targetBaud = 115200;

      // Silicon Labs CP210x
      if (vid == 4292) {
        targetBaud = 460800;
        print("✅ CP210x detected → Using 460800 baud");
      }

      // CH340
      else if (vid == 6790) {
        targetBaud = 115200;
        print("✅ CH340 detected → Using 115200 baud");
      }

      tempPort.dispose();

      // 3️⃣ Open physical port
      bool opened = await openPhysicalUsbPort(address, targetBaud,vciType);
      if (!opened) {
        throw Exception("Port busy or unavailable.");
      }

      // 4️⃣ Initialize DongleComm
      final dongleComm = DongleComm(comm: comm, isChannel: true);

      comm.connectivity.value =
          isRP1210 ? Connectivity.rp1210Usb : Connectivity.usb;

      await Future.delayed(const Duration(milliseconds: 500));
      comm.clearBuffer();

      // 5️⃣ RP1210 Handshake (if required)
      bool success = true;

      if (isRP1210) {
        print("🤝 Performing RP1210 Handshake...");
        // success = await connectViaRP1210Handshake(dongleComm);
      }

      // ignore: dead_code
      if (!success) {
        throw Exception("RP1210 Handshake Failed.");
      }

      // 6️⃣ Update Connection State (IMPORTANT 🔥)
      isConnected.value = true;
      selectedAddress.value = address;
      comm.isConnected.value = true;

      print("🟢 USB Connection Successful");

      // 7️⃣ Setup Terminal Controller
      final terminal = Get.isRegistered<TerminalController>()
          ? Get.find<TerminalController>()
          : Get.put(TerminalController());

      terminal.dongleComm = dongleComm;
      terminal.isRp1210.value = isRP1210;
      terminal.clearLogs();

      // 8️⃣ Navigate
      Get.toNamed(Routes.terminalScreen);
    } catch (e) {
      print("🛑 USB Connection Error: $e");

      isConnected.value = false;
      selectedAddress.value = "";
      comm.isConnected.value = false;

      await comm.disconnect();

      Get.snackbar(
        "Connection Failed",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      print("--------------------------------------------------");
    }
  }

  Uint8List hexToBytes(String hex) {
    if (hex.length % 2 != 0) hex = '0' + hex;
    final result = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < result.length; i++) {
      result[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return result;
  }

  String bytesToHex(Uint8List bytes) {
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');
  }

  @override
  void onClose() {
    _service?.dispose();
    super.onClose();
  }
}
