import 'dart:io';

import 'package:fibud/models/models.dart';
import 'package:fibud/providers/wallet_provider.dart';
import 'package:hive/hive.dart';

/// Hive sungguhan di folder sementara.
Future<Directory> siapkanHive() async {
  final folder = await Directory.systemTemp.createTemp('fibud_tes');
  Hive.init(folder.path);
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(TransactionItemAdapter());
    Hive.registerAdapter(RecurringFrequencyAdapter());
    Hive.registerAdapter(RecurringTransactionAdapter());
  }
  return folder;
}

Future<void> bereskanHive(Directory folder) async {
  await Hive.close();
  await folder.delete(recursive: true);
}

Future<WalletProvider> buatProvider() async {
  final p = WalletProvider();
  await p.init();
  return p;
}
