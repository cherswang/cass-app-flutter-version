import 'package:flutter/material.dart';
import '../api/approval_api.dart';
import '../utils/toast_util.dart';

class ApprovalPage extends StatefulWidget {
  const ApprovalPage({Key? key}) : super(key: key);

  @override
  State<ApprovalPage> createState() => _ApprovalPageState();
}

class _ApprovalPageState extends State<ApprovalPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loadingPending = false;
  bool _loadingProcessed = false;
  List<Map<String, dynamic>> _pendingApprovals = [];
  List<Map<String, dynamic>> _processedApprovals = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPendingApprovals();
    _loadProcessedApprovals();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('流程审批'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '待审批'),
            Tab(text: '已处理'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildApprovalList(_pendingApprovals, true),
          _buildApprovalList(_processedApprovals, false),
        ],
      ),
    );
  }

  Widget _buildApprovalList(List<Map<String, dynamic>> approvals, bool isPending) {
    if ((isPending && _loadingPending) || (!isPending && _loadingProcessed)) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    if (approvals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPending ? Icons.inbox : Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              isPending ? '暂无待审批事项' : '暂无已处理事项',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: approvals.length,
      itemBuilder: (context, index) {
        final approval = approvals[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showApprovalDetail(approval, isPending),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          approval['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _buildStatusBadge(approval['status']),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '申请人: ${approval['applicant']}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.category, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '类型: ${approval['type']}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.attach_money, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        approval['amount'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '提交时间: ${approval['submitTime']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  if (!isPending && approval['processTime'] != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '处理时间: ${approval['processTime']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                  if (isPending) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _approveApproval(approval),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('同意'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _rejectApproval(approval),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              foregroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('拒绝'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = Colors.orange;
        text = '待审批';
        break;
      case 'approved':
        color = Colors.green;
        text = '已同意';
        break;
      case 'rejected':
        color = Colors.red;
        text = '已拒绝';
        break;
      default:
        color = Colors.grey;
        text = '未知';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _showApprovalDetail(Map<String, dynamic> approval, bool isPending) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              approval['title'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('申请人', approval['applicant']),
            _buildDetailRow('申请类型', approval['type']),
            _buildDetailRow('申请金额', approval['amount']),
            _buildDetailRow('提交时间', approval['submitTime']),
            if (!isPending) ...[
              _buildDetailRow('处理时间', approval['processTime'] ?? ''),
              _buildDetailRow('处理结果', _getStatusText(approval['status'])),
            ],
            const SizedBox(height: 24),
            if (isPending) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _approveApproval(approval);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('同意'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _rejectApproval(approval);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('拒绝'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('关闭'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'approved':
        return '已同意';
      case 'rejected':
        return '已拒绝';
      default:
        return '未知';
    }
  }

  void _approveApproval(Map<String, dynamic> approval) async {
    final id = approval['id']?.toString() ?? approval['approvalId']?.toString() ?? '';
    if (id.isEmpty) {
      ToastUtil.showInfo('审批 ID 不存在，无法处理');
      return;
    }
    final success = await ApprovalApi.processApproval(id, 'approved');
    if (success) {
      ToastUtil.showSuccess('已同意申请');
      _loadPendingApprovals();
      _loadProcessedApprovals();
    } else {
      ToastUtil.showInfo('审批同意失败，请重试');
    }
  }

  void _rejectApproval(Map<String, dynamic> approval) async {
    final id = approval['id']?.toString() ?? approval['approvalId']?.toString() ?? '';
    if (id.isEmpty) {
      ToastUtil.showInfo('审批 ID 不存在，无法处理');
      return;
    }
    final success = await ApprovalApi.processApproval(id, 'rejected');
    if (success) {
      ToastUtil.showSuccess('已拒绝申请');
      _loadPendingApprovals();
      _loadProcessedApprovals();
    } else {
      ToastUtil.showInfo('审批拒绝失败，请重试');
    }
  }

  Future<void> _loadPendingApprovals() async {
    setState(() {
      _loadingPending = true;
    });
    final list = await ApprovalApi.getPendingApprovals();
    setState(() {
      _pendingApprovals = list.map<Map<String, dynamic>>(_normalizeApproval).toList();
      _loadingPending = false;
    });
  }

  Future<void> _loadProcessedApprovals() async {
    setState(() {
      _loadingProcessed = true;
    });
    final list = await ApprovalApi.getProcessedApprovals();
    setState(() {
      _processedApprovals = list.map<Map<String, dynamic>>(_normalizeApproval).toList();
      _loadingProcessed = false;
    });
  }

  Map<String, dynamic> _normalizeApproval(dynamic item) {
    if (item is Map<String, dynamic>) {
      return {
        'id': item['id']?.toString() ?? item['approvalId']?.toString() ?? item['taskId']?.toString() ?? '',
        'title': item['title'] ?? item['approvalTitle'] ?? item['name'] ?? '',
        'applicant': item['applicant'] ?? item['applyUser'] ?? item['creatorName'] ?? item['userName'] ?? '',
        'type': item['type'] ?? item['approvalType'] ?? item['flowName'] ?? '',
        'amount': item['amount']?.toString() ?? item['money']?.toString() ?? '--',
        'submitTime': item['submitTime'] ?? item['createTime'] ?? item['applyTime'] ?? '',
        'processTime': item['processTime'] ?? item['handleTime'] ?? item['finishedTime'] ?? '',
        'status': item['status'] ?? item['approvalStatus'] ?? item['state'] ?? 'pending',
      };
    }
    return {
      'id': '',
      'title': '',
      'applicant': '',
      'type': '',
      'amount': '--',
      'submitTime': '',
      'processTime': '',
      'status': 'pending',
    };
  }
}