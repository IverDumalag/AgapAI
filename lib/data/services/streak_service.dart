import 'package:supabase_flutter/supabase_flutter.dart';

final _sb = Supabase.instance.client;

class StreakStatus {
  final int current;
  final int highest;
  final bool todayActive;
  final DateTime? lastActivity;
  final DateTime tzToday;
  final Duration timeToReset;

  StreakStatus({
    required this.current,
    required this.highest,
    required this.todayActive,
    required this.lastActivity,
    required this.tzToday,
    required this.timeToReset,
  });

  factory StreakStatus.fromRpc(Map<String, dynamic> j) {
    final secs = (j['seconds_to_reset'] as num?)?.toInt() ?? 0;
    return StreakStatus(
      current: (j['current_streak'] as num?)?.toInt() ?? 0,
      highest: (j['highest_streak'] as num?)?.toInt() ?? 0,
      todayActive: (j['today_active'] as bool?) ?? false,
      lastActivity: j['last_activity_date'] != null
          ? DateTime.parse(j['last_activity_date'] as String)
          : null,
      tzToday: DateTime.parse(j['tz_today'] as String),
      timeToReset: Duration(seconds: secs),
    );
  }
}

class StreakService {
  Future<StreakStatus> fetch({String tz = 'Asia/Manila'}) async {
    final res = await _sb.rpc('streak_status', params: {'p_tz': tz});
    final row = (res is List && res.isNotEmpty) ? res.first as Map<String, dynamic>
             : (res as Map<String, dynamic>);
    return StreakStatus.fromRpc(row);
  }

  Future<void> dailyCheckin() async {
    await _sb.rpc('perform_daily_checkin');
  }

  Future<void> recalcForMe({String tz = 'Asia/Manila'}) async {
    final uid = _sb.auth.currentUser!.id;
    await _sb.rpc('recalc_streak_for_user', params: {'p_user': uid, 'p_tz': tz});
  }
}