import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/todo_provider.dart';
import '../models/task.dart';
import '../models/category.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _colorOptions = [
    '0xFF6C63FF',
    '0xFFF44336',
    '0xFF4CAF50',
    '0xFFFFC107',
    '0xFFE91E63',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TodoProvider>(context, listen: false).fetchCategories();
      Provider.of<TodoProvider>(context, listen: false).fetchTasks();
    });
  }

  // --- POPUP NHÓM (THÊM / SỬA) ---
  void _showCategoryDialog({CategoryInfo? existingCategory}) {
    final nameCtrl = TextEditingController(text: existingCategory?.name ?? '');
    String selectedColor = existingCategory?.colorCode ?? _colorOptions[0];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existingCategory == null ? 'Tạo Nhóm' : 'Sửa Nhóm'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Tên nhóm'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _colorOptions
                    .map(
                      (c) => GestureDetector(
                        onTap: () => setState(() => selectedColor = c),
                        child: CircleAvatar(
                          backgroundColor: Color(int.parse(c)),
                          radius: 16,
                          child: selectedColor == c
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                )
                              : null,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  final p = Provider.of<TodoProvider>(context, listen: false);
                  if (existingCategory == null)
                    p.addCategory(nameCtrl.text, selectedColor);
                  else
                    p.updateCategory(
                      existingCategory.id,
                      nameCtrl.text,
                      selectedColor,
                    );
                  Navigator.pop(context);
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  // --- MENU KHI CLICK VÀO NHÓM ---
  void _showCategoryMenu(CategoryInfo cat) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.filter_alt, color: Colors.blue),
              title: const Text('Lọc công việc nhóm này'),
              onTap: () {
                Provider.of<TodoProvider>(
                  context,
                  listen: false,
                ).selectCategory(cat.id);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.orange),
              title: const Text('Sửa tên & màu nhóm'),
              onTap: () {
                Navigator.pop(context);
                _showCategoryDialog(existingCategory: cat);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Xóa nhóm (Xóa luôn cả Task)'),
              onTap: () {
                Provider.of<TodoProvider>(
                  context,
                  listen: false,
                ).deleteCategory(cat.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- POPUP TASK (THÊM / SỬA) ---
  void _showTaskDialog({TaskInfo? existingTask}) {
    final p = Provider.of<TodoProvider>(context, listen: false);
    if (p.categories.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng tạo Nhóm trước!')));
      return;
    }
    final titleCtrl = TextEditingController(text: existingTask?.title ?? '');
    final descCtrl = TextEditingController(
      text: existingTask?.description ?? '',
    );
    String selectedCatId = existingTask?.categoryId ?? p.categories.first.id;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            existingTask == null ? 'Thêm công việc' : 'Sửa công việc',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tên công việc (*)',
                ),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả chi tiết'),
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selectedCatId,
                decoration: const InputDecoration(labelText: 'Chọn Nhóm'),
                items: p.categories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedCatId = val!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.isNotEmpty) {
                  if (existingTask == null)
                    p.addTask(titleCtrl.text, descCtrl.text, selectedCatId);
                  else
                    p.updateTask(
                      existingTask.id,
                      titleCtrl.text,
                      descCtrl.text,
                      selectedCatId,
                    );
                  Navigator.pop(context);
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo App', style: TextStyle(color: Colors.white)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onSelected: (val) => provider.setTaskStatusFilter(val),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Tất cả')),
              const PopupMenuItem(value: 'pending', child: Text('Chưa xong')),
              const PopupMenuItem(value: 'completed', child: Text('Đã xong')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // VÙNG CHỨA NHÓM
          Container(
            height: 70,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ActionChip(
                  label: const Text('Tất cả'),
                  backgroundColor: provider.selectedCategoryId == null
                      ? Colors.blue.withOpacity(0.2)
                      : Colors.grey.shade200,
                  onPressed: () => provider.selectCategory(null),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('Thêm Nhóm'),
                  backgroundColor: Colors.white,
                  shape: const StadiumBorder(
                    side: BorderSide(color: Colors.blue),
                  ),
                  onPressed: () => _showCategoryDialog(),
                ),
                const SizedBox(width: 8),
                ...provider.categories.map((cat) {
                  final isSelected = provider.selectedCategoryId == cat.id;
                  final catColor = Color(int.parse(cat.colorCode));
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        cat.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : catColor,
                        ),
                      ),
                      backgroundColor: isSelected
                          ? catColor
                          : catColor.withOpacity(0.1),
                      // Bấm vào nhóm sẽ hiện menu Lọc/Sửa/Xóa
                      onPressed: () => _showCategoryMenu(cat),
                    ),
                  );
                }),
              ],
            ),
          ),
          // VÙNG CHỨA TASK
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.tasks.length,
                    itemBuilder: (context, index) {
                      final task = provider.tasks[index];
                      final cat = provider.categories
                          .where((c) => c.id == task.categoryId)
                          .firstOrNull;
                      final cardColor = cat != null
                          ? Color(int.parse(cat.colorCode))
                          : Colors.blue;

                      return Card(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: cardColor.withOpacity(0.5)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            activeColor: cardColor,
                            onChanged: (v) => provider.toggleTaskStatus(
                              task.id,
                              task.isCompleted,
                            ),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          // Hiển thị Mô tả
                          subtitle:
                              task.description != null &&
                                  task.description!.isNotEmpty
                              ? Text(task.description!)
                              : null,
                          // Nút Sửa và Xóa nằm bên phải
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () =>
                                    _showTaskDialog(existingTask: task),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => provider.deleteTask(task.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
