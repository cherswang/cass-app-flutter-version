import 'package:flutter/material.dart';
import '../api/app_menu_api.dart';
import '../utils/toast_util.dart';
import 'checkin_page.dart';
import 'approval_page.dart';
import 'approval_create_page.dart';

class AppCenterPage extends StatefulWidget {
  const AppCenterPage({Key? key}) : super(key: key);

  @override
  State<AppCenterPage> createState() => _AppCenterPageState();
}

class _AppCenterPageState extends State<AppCenterPage> {
  bool _loading = false;
  List<AppCategory> _appCategories = [];

  @override
  void initState() {
    super.initState();
    _fetchAppRouters();
  }

  Future<void> _fetchAppRouters() async {
    setState(() {
      _loading = true;
    });

    try {
      final response = await AppMenuApi.getAppRouters();
      if (response['code'] == 200 && response['data'] != null) {
        final menuData = response['data'];
        if (menuData is List) {
          _processMenuData(menuData);
        } else {
          _loadDefaultCategories();
        }
      } else {
        _loadDefaultCategories();
      }
    } catch (e) {
      print('获取应用菜单失败: $e');
      _loadDefaultCategories();
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _processMenuData(List<dynamic> menuData) {
    final processedCategories = menuData.map((category) {
      // 过滤隐藏的分类
      if (category['hidden'] == '1' || category['status'] == '0') {
        return null;
      }

      // 过滤隐藏的子应用
      final filteredChildren = (category['children'] as List<dynamic>? ?? [])
          .where((app) => app['hidden'] != '1' && app['status'] != '0')
          .map((app) => AppItem(
                id: app['id']?.toString() ?? '',
                name: app['name'] ?? '',
                icon: _getIconData(app['icon'] ?? 'list'),
                path: app['path'] ?? '',
                color: _getCategoryColor(category['name'] ?? ''),
                badgeCount: app['badgeCount'] ?? 0,
              ))
          .toList();

      if (filteredChildren.isEmpty) {
        return null;
      }

      return AppCategory(
        id: category['id']?.toString() ?? '',
        name: category['name'] ?? '',
        color: _getCategoryColor(category['name'] ?? ''),
        apps: filteredChildren,
      );
    }).where((category) => category != null).cast<AppCategory>().toList();

    setState(() {
      _appCategories = processedCategories.isNotEmpty ? processedCategories : _getDefaultCategories();
    });
  }

  void _loadDefaultCategories() {
    setState(() {
      _appCategories = _getDefaultCategories();
    });
  }

  List<AppCategory> _getDefaultCategories() {
    return [
      AppCategory(
        id: 'common',
        name: '常用应用',
        color: const Color(0xFF1890FF),
        apps: const [
          AppItem(
            id: 'checkin',
            name: '打卡',
            icon: Icons.access_time,
            color: Color(0xFF1890FF),
            path: '/checkin',
          ),
          AppItem(
            id: 'approval',
            name: '流程审批',
            icon: Icons.description_outlined,
            color: Color(0xFF52C41A),
            path: '/approval',
          ),
          AppItem(
            id: 'create-flow',
            name: '发起流程',
            icon: Icons.add_circle_outline,
            color: Color(0xFFFA8C16),
            path: '/createFlow',
          ),
        ],
      ),
      AppCategory(
        id: 'production',
        name: '生产应用',
        color: const Color(0xFF722ED1),
        apps: const [
          AppItem(
            id: 'work-order',
            name: '工单管理',
            icon: Icons.work_outline,
            color: Color(0xFF722ED1),
            path: '/workOrder',
          ),
          AppItem(
            id: 'task-report',
            name: '任务报工',
            icon: Icons.assignment_turned_in_outlined,
            color: Color(0xFF1890FF),
            path: '/taskReport',
          ),
        ],
      ),
      AppCategory(
        id: 'quality',
        name: '质量应用',
        color: const Color(0xFF52C41A),
        apps: const [
          AppItem(
            id: 'quality-check',
            name: '质量检验',
            icon: Icons.check_circle_outline,
            color: Color(0xFF52C41A),
            path: '/qualityInspection',
          ),
          AppItem(
            id: 'issue-report',
            name: '异常上报',
            icon: Icons.report_problem_outlined,
            color: Color(0xFFF5222D),
            path: '/issueReport',
          ),
        ],
      ),
    ];
  }

  IconData _getIconData(String iconName) {
    const iconMap = {
      'clock': Icons.access_time,
      'file-text': Icons.description_outlined,
      'plus-circle': Icons.add_circle_outline,
      'work': Icons.work_outline,
      'checkmark': Icons.check_circle_outline,
      'warn': Icons.warning_outlined,
      'medal': Icons.verified_outlined,
      'gear': Icons.settings_outlined,
    };
    return iconMap[iconName] ?? Icons.apps;
  }

  Color _getCategoryColor(String categoryName) {
    const colorMap = {
      '生产应用': Color(0xFF1890FF),
      '质量应用': Color(0xFF52C41A),
      '设备应用': Color(0xFFFA8C16),
      '仓储应用': Color(0xFFFA541C),
      '常用应用': Color(0xFF1890FF),
    };
    return colorMap[categoryName] ?? const Color(0xFF1890FF);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchAppRouters,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final category in _appCategories) ...[
              _buildCategoryCard(context, category),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, AppCategory category) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: category.apps.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final app = category.apps[index];
              return _buildAppItem(context, app);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAppItem(BuildContext context, AppItem app) {
    return GestureDetector(
      onTap: () => _openApp(context, app),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: app.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(app.icon, color: Colors.white, size: 24),
              ),
              if (app.badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        app.badgeCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxWidth: 60),
            child: Text(
              app.name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _openApp(BuildContext context, AppItem app) {
    switch (app.id) {
      case 'checkin':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CheckInPage()),
        );
        break;
      case 'approval':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ApprovalPage()),
        );
        break;
      case 'create-flow':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ApprovalCreatePage()),
        );
        break;
      default:
        ToastUtil.showInfo('打开应用：${app.name}');
        break;
    }
  }
}

class AppCategory {
  final String id;
  final String name;
  final Color color;
  final List<AppItem> apps;

  const AppCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.apps,
  });
}

class AppItem {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String path;
  final int badgeCount;

  const AppItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.path,
    this.badgeCount = 0,
  });
}
