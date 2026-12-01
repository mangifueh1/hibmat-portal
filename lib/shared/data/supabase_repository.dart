import '../../core/config/supabase_config.dart';

class SupabaseRepository {
  SupabaseRepository();

  Future<List<Map<String, dynamic>>> list(
    String table, {
    String select = '*',
  }) async {
    final response = await SupabaseConfig.client
        .from(table)
        .select(select)
        .order('created_at', ascending: false);
    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<void> insert(String table, Map<String, dynamic> values) async {
    await SupabaseConfig.client.from(table).insert(values);
  }

  Future<void> update(
    String table,
    Map<String, dynamic> values,
    String column,
    Object value,
  ) async {
    await SupabaseConfig.client.from(table).update(values).eq(column, value);
  }

  Future<void> delete(String table, String column, Object value) async {
    await SupabaseConfig.client.from(table).delete().eq(column, value);
  }

  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) {
    return SupabaseConfig.client.rpc(function, params: params);
  }
}
