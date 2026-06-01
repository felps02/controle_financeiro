import 'package:flutter/foundation.dart';
import 'package:floor/floor.dart' show sqfliteDatabaseFactory;
import 'package:sqflite/sqflite.dart' show DatabaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Factory que o app_database.g.dart usa para abrir o banco.
///
/// No web, força o uso da implementação sem web worker
/// (`databaseFactoryFfiWebNoWebWorker`) — assim não dependemos dos
/// headers COOP/COEP (Cross-Origin-Opener/Embedder-Policy) necessários
/// para SharedArrayBuffer, que o `flutter run -d chrome` não envia.
///
/// Nas demais plataformas, delega para o `sqfliteDatabaseFactory` do Floor.
final DatabaseFactory appDbFactory = () {
  if (kIsWeb) {
    debugPrint('[appDbFactory] usando databaseFactoryFfiWebNoWebWorker');
    return databaseFactoryFfiWebNoWebWorker;
  }
  debugPrint('[appDbFactory] usando sqfliteDatabaseFactory (Floor)');
  return sqfliteDatabaseFactory;
}();

/// Resolve o caminho do banco a partir do nome.
///
/// No web não há sistema de arquivos no sentido tradicional — o
/// próprio nome é usado como path (o sqflite_common_ffi_web cuida
/// do armazenamento via IndexedDB/OPFS internamente).
Future<String> resolveDbPath(String name) async {
  if (kIsWeb) return name;
  final dir = await appDbFactory.getDatabasesPath();
  return '$dir/$name';
}
