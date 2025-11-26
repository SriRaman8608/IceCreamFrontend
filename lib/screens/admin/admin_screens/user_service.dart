import 'package:hive_flutter/hive_flutter.dart';

class UserService {
  static final Box _userBox = Hive.box('users');

  // Return a deep-copied list of user maps
  static Future<List<Map<String, dynamic>>> getUsers() async {
    return _userBox.values
        .map((u) => Map<String, dynamic>.from(u))
        .toList();
  }

  // Add user - expects joiningDate & createdAt as DateTime and stores as ISO strings
  static Future<void> addUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    required double salary,
    required String location,
    required DateTime joiningDate,
    required String photoPath,
    required String aadharPath,
    required DateTime createdAt,
  }) async {
    await _userBox.add({
      "name": name,
      "email": email,
      "phone": phone,
      "password": password,
      "role": role,
      "salary": salary,
      "location": location,
      "joiningDate": joiningDate.toIso8601String(),
      "photoPath": photoPath,
      "aadharPath": aadharPath,
      "createdAt": createdAt.toIso8601String(),
      // Salary tracking
      "lastSalaryPaidDate": null, // ISO string or null
      "pendingSalaryAmount": 0.0,
    });
  }

  // Update user at index - expects joiningDate as DateTime
  static Future<void> updateUser(
    int index, {
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    required double salary,
    required String location,
    required DateTime joiningDate,
    required String photoPath,
    required String aadharPath,
  }) async {
    final existing = Map<String, dynamic>.from(_userBox.getAt(index));
    final updated = {
      ...existing,
      "name": name,
      "email": email,
      "phone": phone,
      "password": password,
      "role": role,
      "salary": salary,
      "location": location,
      "joiningDate": joiningDate.toIso8601String(),
      "photoPath": photoPath,
      "aadharPath": aadharPath,
    };
    await _userBox.putAt(index, updated);
  }

  static Future<void> deleteUser(int index) async {
    await _userBox.deleteAt(index);
  }

  // ---------------------------
  // Helper: parse ISO string or return null
  // ---------------------------
  static DateTime? _parseIso(String? iso) {
    if (iso == null) return null;
    try {
      return DateTime.parse(iso);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------
  // Add months helper (returns first day of computed month)
  // ---------------------------
  static DateTime _addMonths(DateTime from, int monthsToAdd) {
    final int totalMonths = (from.year * 12 + from.month - 1) + monthsToAdd;
    final int newYear = totalMonths ~/ 12;
    final int newMonth = totalMonths % 12 + 1;
    return DateTime(newYear, newMonth, 1);
  }

  // ---------------------------
  // Calculate pending months between lastPaid (ISO string or null) and now
  // If lastPaid is null, pendingMonths = 1 (i.e. first month due) OR
  // you may prefer monthly salary due for current month — here we'll compute months difference
  // Example: lastPaid = 2025-08-01, now = 2025-11 => months = 3 (Sep, Oct, Nov)
  // ---------------------------
  static int pendingMonthsFrom(String? lastPaidIso) {
    final now = DateTime.now();
    final lastPaid = _parseIso(lastPaidIso);

    if (lastPaid == null) {
      // If never paid, consider pending from joining month? Simpler: 1 month pending
      // But we'll compute months since joining could be better — keep it simple: 1
      return 1;
    }

    final int months =
        (now.year - lastPaid.year) * 12 + (now.month - lastPaid.month);
    return months > 0 ? months : 0;
  }

  // ---------------------------
  // Compute pending amount given salary and lastPaidIso
  // ---------------------------
  static double computePendingAmount(double salary, String? lastPaidIso) {
    final months = pendingMonthsFrom(lastPaidIso);
    return months * salary;
  }

  // ---------------------------
  // Count unpaid employees (pending amount > 0)
  // ---------------------------
  static Future<int> getUnpaidEmployeesCount() async {
    final users = await getUsers();
    int count = 0;
    for (var u in users) {
      final salary = (u['salary'] ?? 0).toDouble();
      final lastPaidIso = u['lastSalaryPaidDate'] as String?;
      final pending = computePendingAmount(salary, lastPaidIso);
      if (pending > 0) count++;
    }
    return count;
  }

  // ---------------------------
  // Mark salary as paid for N months for the user at index
  // This advances lastSalaryPaidDate forward by `monthsToPay` months.
  // If lastSalaryPaidDate == null, we consider base = first day of current month.
  // After update, pendingSalaryAmount is recalculated.
  // ---------------------------
  static Future<void> markSalaryPaid(int index, int monthsToPay) async {
    final now = DateTime.now();
    final user = Map<String, dynamic>.from(_userBox.getAt(index));
    final lastPaidIso = user['lastSalaryPaidDate'] as String?;
    DateTime base;

    if (lastPaidIso != null) {
      final parsed = _parseIso(lastPaidIso);
      base = parsed != null ? DateTime(parsed.year, parsed.month, 1) : DateTime(now.year, now.month, 1);
    } else {
      base = DateTime(now.year, now.month, 1);
    }

    // compute new last paid month: add monthsToPay - 1 because paying 1 month should mark current month
    final DateTime newLastPaid = _addMonths(base, monthsToPay - 1);
    user['lastSalaryPaidDate'] = DateTime(newLastPaid.year, newLastPaid.month, 1).toIso8601String();

    // Recompute pending and store (for convenience)
    final salary = (user['salary'] ?? 0).toDouble();
    final pending = computePendingAmount(salary, user['lastSalaryPaidDate'] as String?);
    user['pendingSalaryAmount'] = pending;

    await _userBox.putAt(index, user);
  }

  // ---------------------------
  // Utility to compute pending amount for a user map (safe)
  // ---------------------------
  static double pendingForUserMap(Map<String, dynamic> user) {
    final salary = (user['salary'] ?? 0).toDouble();
    final lastPaidIso = user['lastSalaryPaidDate'] as String?;
    return computePendingAmount(salary, lastPaidIso);
  }
}
