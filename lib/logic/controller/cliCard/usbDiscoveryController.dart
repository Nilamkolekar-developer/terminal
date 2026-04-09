import 'dart:async';
import 'package:ap_dongle_comm/utils/commController.dart';
import 'package:ap_dongle_comm/utils/dongleComm.dart';
import 'package:ap_dongle_comm/utils/enums/connectivity.dart';
import 'package:terminal/logic/controller/cliCard/terminalController.dart';
import 'package:terminal/routes/routes_string.dart';
import 'package:terminal/services/usb_services.dart';
import 'package:terminal/services/usb_socket_services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:usb_serial/usb_serial.dart';

class UsbDiscoveryController extends GetxController {
  final UsbDiscoveryService _discoveryService = UsbDiscoveryService();
  UsbSerialService? usbSerialService;

  var discoveredDevices = <UsbDiscoveredDevice>[].obs;
  var isLoading = false.obs;
  var isConnecting = false.obs;
  var isConnected = false.obs;
  var selectedUsbDevice =
      UsbDiscoveredDevice(name: "", deviceId: 0, vid: 0, pid: 0).obs;
  late DongleComm dongleComm;
  @override
  void onInit() {
    super.onInit();
    _startListening();
    hardRefresh();
  }

  void _startListening() {
    _discoveryService.discoveredDevices.listen((device) {
      if (!discoveredDevices.any((d) => d.deviceId == device.deviceId)) {
        discoveredDevices.add(device);
      }
    });

    _discoveryService.deviceOffline.listen((device) {
      discoveredDevices.removeWhere((d) => d.deviceId == device.deviceId);
      if (selectedUsbDevice.value.deviceId == device.deviceId) {
        isConnected.value = false;
        usbSerialService?.disconnect();
      }
    });
  }

  Future<void> hardRefresh() async {
    isLoading.value = true;
    discoveredDevices.clear();
    await _discoveryService.startDiscovery();
    await Future.delayed(const Duration(seconds: 1));
    isLoading.value = false;
  }

  Future<bool> connectViaRP1210Usb(UsbPort port) async {
    print("🛠️ [RP1210-USB] Starting RP1210 handshake...");

    // ignore: unnecessary_null_comparison
    if (dongleComm == null) return false;

    try {
      return true;
    } catch (e) {
      print("💥 [RP1210-USB] Fatal Exception: $e");
      return false;
    }
  }

  Future<UsbPort?> connectViaStandardUsb(UsbDiscoveredDevice discovered) async {
    print("🔌 [USB] Opening Physical Port: VID ${discovered.vid}");

    try {
      int targetBaud = (discovered.vid == 4292) ? 460800 : 115200;
      UsbPort? port = await discovered.device!.create();

      bool openResult = await port!.open();
      if (!openResult) {
        print("❌ [USB] Failed to open port.");
        return null;
      }

      await port.setPortParameters(targetBaud, UsbPort.DATABITS_8,
          UsbPort.STOPBITS_1, UsbPort.PARITY_NONE);

      print("✅ [USB] Port parameters set to $targetBaud baud.");
      return port;
    } catch (e) {
      print("💥 [USB] Port Connection Error: $e");
      return null;
    }
  }

  Future<void> connectToDevice(
    UsbDiscoveredDevice discovered, {
    bool isRP1210 = false,
    required vciType,
  }) async {
    print("--------------------------------------------------");
    print("🚀 [START] USB Connect | Mode: ${isRP1210 ? 'RP1210' : 'Standard'}");

    Fluttertoast.showToast(msg: "Step 1: Checking device...");

    if (discovered.device == null) {
      print("❌ [USB] No device found.");
      Fluttertoast.showToast(msg: "❌ No USB device found");
      return;
    }

    try {
      isConnecting.value = true;
      selectedUsbDevice.value = discovered;

      // =========================
      // STEP 1: Physical USB Init
      // =========================
      Fluttertoast.showToast(msg: "Step 2: Opening USB port...");

      UsbPort? port = await connectViaStandardUsb(discovered);

      if (port == null) {
        Fluttertoast.showToast(msg: "❌ Port initialization failed");
        throw Exception("Could not initialize USB port");
      }

      Fluttertoast.showToast(msg: "✅ USB Port Opened");

      // =========================
      // STEP 2: Attach to Comm
      // =========================
      Fluttertoast.showToast(msg: "Step 3: Attaching to CommController...");

      final CommController comm = Get.find<CommController>();
      int targetBaud = (discovered.vid == 4292) ? 460800 : 115200;
      await comm.connectUsb(port, targetBaud, vciType);

      Fluttertoast.showToast(msg: "✅ CommController Connected");

      // =========================
      // STEP 3: Stabilization
      // =========================
      print("⌛ [USB] Waiting for VCI stabilization (4s)...");
      Fluttertoast.showToast(msg: "Initializing VCI... Please wait");

      await Future.delayed(const Duration(seconds: 4));

      comm.clearBuffer();
      Fluttertoast.showToast(msg: "✅ Buffer Cleared");

      // =========================
// STEP 4: Create DongleComm
// =========================
      dongleComm = DongleComm(
        comm: comm,
        isChannel: true,
      );

      if (isRP1210) {
        comm.connectivity.value = Connectivity.rp1210Usb;
        Fluttertoast.showToast(
            msg: "✅ RP1210 USB Mode Activated (Handshake later)");
      } else {
        comm.connectivity.value = Connectivity.usb;
        Fluttertoast.showToast(msg: "✅ Standard USB Mode Activated");
      }

      // =========================
      // STEP 5: Terminal Init
      // =========================
      Fluttertoast.showToast(msg: "Step 5: Initializing Terminal...");

      TerminalController terminal;

      if (Get.isRegistered<TerminalController>()) {
        terminal = Get.find<TerminalController>();
      } else {
        terminal = Get.put(TerminalController());
      }
      print("🟢 Setting mode on controller hash: ${terminal.hashCode}");
      terminal.dongleComm = dongleComm;
      terminal.isRp1210.value = isRP1210;
      terminal.clearLogs();

      Fluttertoast.showToast(msg: "✅ Terminal Ready");

      // =========================
      // STEP 6: Navigation
      // =========================
      Fluttertoast.showToast(msg: "Opening Terminal Screen...");

      Get.toNamed(Routes.terminalScreen);

      print("🎯 [FINAL] USB Connection Ready.");
      Fluttertoast.showToast(msg: "🎯 USB Connected Successfully");
    } catch (e) {
      print("🛑 [FINAL] USB Error: $e");
      Fluttertoast.showToast(msg: "USB Error: $e");
      Get.find<CommController>().disconnect();
    } finally {
      isConnecting.value = false;
      print("--------------------------------------------------");
    }
  }

  Future<void> disconnectDevice() async {
    if (usbSerialService != null) {
      await usbSerialService!.disconnect();
      usbSerialService = null;
    }
    isConnected.value = false;
    Fluttertoast.showToast(msg: "USB Disconnected");
  }

  @override
  void onClose() {
    _discoveryService.dispose();
    super.onClose();
  }
}
