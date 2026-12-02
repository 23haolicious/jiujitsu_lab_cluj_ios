import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/data_utils.dart';

class Store {
  SupabaseClient get db => Supabase.instance.client;
  Future<dynamic> call(String fn, [RowData p = const {}]) async =>
      db.rpc(fn, params: p);
}

final store = Store();
