import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:workmanager/workmanager.dart';

import '../../../data/local/shared_prefs/storage.dart';
import '../../locators/di/getit_utils.dart';
import '../../locators/locator.dart';

class TicketWatch {
  static const _name = 'ticket-watch';

  static bool get supported => defaultTargetPlatform == TargetPlatform.android;

  static Future<void> setup() async {
    if (!supported) return;
    await Workmanager().initialize(_run);
    await resume();
  }

  static Future<void> resume() async {
    if (supported && ticketRepository.isWatching) await start();
  }

  static Future<void> start() => Workmanager().registerPeriodicTask(
    _name,
    _name,
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );

  static Future<void> check() async {
    for (final ticket in await ticketRepository.newlyRepaired()) {
      await notificationService.showRepaired(ticket);
    }
    if (!ticketRepository.isWatching) {
      await Workmanager().cancelByUniqueName(_name);
    }
  }
}

@pragma('vm:entry-point')
void _run() {
  Workmanager().executeTask((_, _) async {
    await dotenv.load(fileName: '.env');
    await Storage.setup();
    await GetItUtils.setup();
    await TicketWatch.check();
    return true;
  });
}
