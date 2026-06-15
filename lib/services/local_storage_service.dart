import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';
import '../models/user_account.dart';

class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _usersKey = 'users';
  static const String _expensesKey = 'expenses';
  static const String _currentUserKey = 'currentUserEmail';

  late SharedPreferences _prefs;
  UserAccount? currentUser;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final email = _prefs.getString(_currentUserKey);
    if (email != null) {
      currentUser = getUserByEmail(email);
    }
  }

  List<UserAccount> getUsers() {
    final savedUsers = _prefs.getStringList(_usersKey) ?? [];
    return savedUsers
        .map((item) => UserAccount.fromJson(jsonDecode(item)))
        .toList();
  }

  UserAccount? getUserByEmail(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    for (final user in getUsers()) {
      if (user.email.toLowerCase() == normalizedEmail) {
        return user;
      }
    }
    return null;
  }

  Future<String?> register(UserAccount account) async {
    if (getUserByEmail(account.email) != null) {
      return 'An account with this email already exists.';
    }

    final users = getUsers()..add(account);
    await _saveUsers(users);
    currentUser = account;
    await _prefs.setString(_currentUserKey, account.email);
    return null;
  }

  Future<String?> login(String email, String password) async {
    final user = getUserByEmail(email);
    if (user == null || user.password != password) {
      return 'Invalid email or password.';
    }

    currentUser = user;
    await _prefs.setString(_currentUserKey, user.email);
    return null;
  }

  Future<void> logout() async {
    currentUser = null;
    await _prefs.remove(_currentUserKey);
  }

  List<Expense> getExpensesForCurrentUser() {
    final user = currentUser;
    if (user == null) return [];

    final savedExpenses = _prefs.getStringList(_expensesKey) ?? [];
    final expenses = savedExpenses
        .map((item) => Expense.fromJson(jsonDecode(item)))
        .where((expense) => expense.userEmail == user.email)
        .toList();

    expenses.sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }

  Future<void> addExpense(Expense expense) async {
    final expenses = _getAllExpenses()..add(expense);
    await _saveExpenses(expenses);
  }

  Future<void> deleteExpense(String id) async {
    final expenses = _getAllExpenses()
        .where((expense) => expense.id != id)
        .toList();
    await _saveExpenses(expenses);
  }

  Future<void> _saveUsers(List<UserAccount> users) async {
    final encodedUsers = users
        .map((user) => jsonEncode(user.toJson()))
        .toList();
    await _prefs.setStringList(_usersKey, encodedUsers);
  }

  List<Expense> _getAllExpenses() {
    final savedExpenses = _prefs.getStringList(_expensesKey) ?? [];
    return savedExpenses
        .map((item) => Expense.fromJson(jsonDecode(item)))
        .toList();
  }

  Future<void> _saveExpenses(List<Expense> expenses) async {
    final encodedExpenses = expenses
        .map((expense) => jsonEncode(expense.toJson()))
        .toList();
    await _prefs.setStringList(_expensesKey, encodedExpenses);
  }
}
