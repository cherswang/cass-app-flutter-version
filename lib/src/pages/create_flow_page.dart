import 'package:flutter/material.dart';
import '../utils/toast_util.dart';

class CreateFlowPage extends StatefulWidget {
  const CreateFlowPage({Key? key}) : super(key: key);

  @override
  State<CreateFlowPage> createState() => _CreateFlowPageState();
}

class _CreateFlowPageState extends State<CreateFlowPage> {
  final List<Map<String, dynamic>> _flowTemplates = [
    {
      'id': 'purchase',
      'name': '采购申请',
      'icon': Icons.shopping_cart,
      'color': Colors.blue,
      'description': '提交物料采购申请流程',
    },
    {
      'id': 'repair',
      'name': '设备维修',
      'icon': Icons.build,
      'color': Colors.orange,
      'description': '提交设备维修申请流程',
    },
    {
      'id': 'leave',
      'name': '请假申请',
      'icon': Icons.calendar_today,
      'color': Colors.green,
      'description': '提交请假申请流程',
    },
    {
      'id': 'overtime',
      'name': '加班申请',
      'icon': Icons.access_time,
      'color': Colors.purple,
      'description': '提交加班申请流程',
    },
    {
      'id': 'expense',
      'name': '报销申请',
      'icon': Icons.receipt,
      'color': Colors.teal,
      'description': '提交费用报销申请流程',
    },
    {
      'id': 'transfer',
      'name': '调岗申请',
      'icon': Icons.transfer_within_a_station,
      'color': Colors.indigo,
      'description': '提交岗位调动申请流程',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('发起流程'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择流程类型',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: _flowTemplates.length,
                itemBuilder: (context, index) {
                  final template = _flowTemplates[index];
                  return _buildFlowTemplateCard(template);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowTemplateCard(Map<String, dynamic> template) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _createFlow(template),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: template['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  template['icon'],
                  size: 32,
                  color: template['color'],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                template['name'],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                template['description'],
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createFlow(Map<String, dynamic> template) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: template['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    template['icon'],
                    size: 24,
                    color: template['color'],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template['name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        template['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              '确认要发起此流程吗？',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _submitFlow(template);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('确认发起'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submitFlow(Map<String, dynamic> template) {
    ToastUtil.showSuccess('已发起${template['name']}流程');
    // 这里可以添加实际的流程发起逻辑
  }
}