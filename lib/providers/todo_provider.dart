import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task.dart';
import '../models/category.dart';

class TodoProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<TaskInfo> _tasks = [];
  List<CategoryInfo> _categories = [];
  bool _isLoading = false;
  String? _selectedCategoryId; 
  String _taskStatusFilter = 'all'; 

  List<TaskInfo> get tasks => _tasks;
  List<CategoryInfo> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get selectedCategoryId => _selectedCategoryId;
  String get taskStatusFilter => _taskStatusFilter;

  void selectCategory(String? categoryId) { _selectedCategoryId = categoryId; fetchTasks(); }
  void setTaskStatusFilter(String status) { _taskStatusFilter = status; fetchTasks(); }

  // --- CATEGORY ---
  Future<void> fetchCategories() async {
    final userId = _supabase.auth.currentUser!.id;
    final res = await _supabase.from('categories').select().eq('user_id', userId).order('created_at', ascending: true);
    _categories = (res as List).map((c) => CategoryInfo.fromJson(c)).toList();
    notifyListeners();
  }
  Future<void> addCategory(String name, String color) async {
    await _supabase.from('categories').insert({'name': name, 'color_code': color, 'user_id': _supabase.auth.currentUser!.id});
    await fetchCategories();
  }
  Future<void> updateCategory(String id, String name, String color) async {
    await _supabase.from('categories').update({'name': name, 'color_code': color}).eq('id', id);
    await fetchCategories();
  }
  Future<void> deleteCategory(String id) async {
    await _supabase.from('categories').delete().eq('id', id);
    if (_selectedCategoryId == id) _selectedCategoryId = null; // Reset nếu đang lọc nhóm bị xóa
    await fetchCategories();
    await fetchTasks();
  }

  // --- TASKS ---
  Future<void> fetchTasks() async {
    _isLoading = true; notifyListeners();
    var query = _supabase.from('tasks').select().eq('user_id', _supabase.auth.currentUser!.id);
    if (_selectedCategoryId != null) query = query.eq('category_id', _selectedCategoryId!);
    if (_taskStatusFilter == 'completed') query = query.eq('is_completed', true);
    else if (_taskStatusFilter == 'pending') query = query.eq('is_completed', false);
    
    final res = await query.order('created_at', ascending: false);
    _tasks = (res as List).map((t) => TaskInfo.fromJson(t)).toList();
    _isLoading = false; notifyListeners();
  }
  Future<void> addTask(String title, String desc, String categoryId) async {
    await _supabase.from('tasks').insert({'title': title, 'description': desc, 'category_id': categoryId, 'user_id': _supabase.auth.currentUser!.id, 'is_completed': false});
    await fetchTasks();
  }
  Future<void> updateTask(String id, String title, String desc, String categoryId) async {
    await _supabase.from('tasks').update({'title': title, 'description': desc, 'category_id': categoryId}).eq('id', id);
    await fetchTasks();
  }
  Future<void> toggleTaskStatus(String id, bool status) async {
    await _supabase.from('tasks').update({'is_completed': !status}).eq('id', id);
    await fetchTasks();
  }
  Future<void> deleteTask(String id) async {
    await _supabase.from('tasks').delete().eq('id', id);
    await fetchTasks();
  }
}