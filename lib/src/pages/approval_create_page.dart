import 'package:flutter/material.dart';
import '../api/approval_api.dart';
import '../utils/toast_util.dart';

class ApprovalCreatePage extends StatefulWidget {
  const ApprovalCreatePage({Key? key}) : super(key: key);

  @override
  State<ApprovalCreatePage> createState() => _ApprovalCreatePageState();
}

class _ApprovalCreatePageState extends State<ApprovalCreatePage> {
  bool _loading = false;
  String _activeTab = 'common';
  String _selectedCategory = '';
  String _searchKeyword = '';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _bpmSortList = [];
  List<Map<String, dynamic>> _bpmFlowList = [];
  String _bpmRemark = '';
  bool _showClassField = true;
  bool _showRemarkDialog = false;

  @override
  void initState() {
    super.initState();
    _searchController.text = _searchKeyword;
    _getBpmSortGroup();
    _getMyCommonBpmFlowList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 获取流程分类
  Future<void> _getBpmSortGroup() async {
    try {
      final list = await ApprovalApi.getBpmSortGroup();
      setState(() {
        _bpmSortList = list.map<Map<String, dynamic>>(_normalizeBpmSortItem).toList();
      });
    } catch (error) {
      print('获取流程分类失败: $error');
      ToastUtil.showInfo('获取流程分类失败');
    }
  }

  // 获取常用流程
  Future<void> _getMyCommonBpmFlowList() async {
    setState(() {
      _loading = true;
    });
    try {
      final list = await ApprovalApi.getMyCommonBpmFlowList();
      setState(() {
        _bpmFlowList = list.map<Map<String, dynamic>>(_normalizeBpmFlowItem).toList();
      });
    } catch (error) {
      print('获取常用流程失败: $error');
      ToastUtil.showInfo('获取常用流程失败');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // 获取全部流程
  Future<void> _getAllBpmFlow() async {
    setState(() {
      _loading = true;
    });
    try {
      final list = await ApprovalApi.getAllBpmFlow();
      setState(() {
        _bpmFlowList = list.map<Map<String, dynamic>>(_normalizeBpmFlowItem).toList();
      });
    } catch (error) {
      print('获取全部流程失败: $error');
      ToastUtil.showInfo('获取全部流程失败');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // 根据分类获取流程
  Future<void> _getBpmFlowByCategory(String sortId) async {
    setState(() {
      _loading = true;
    });
    try {
      final list = await ApprovalApi.getBpmFlowByCategory(sortId);
      setState(() {
        _bpmFlowList = list.map<Map<String, dynamic>>(_normalizeBpmFlowItem).toList();
      });
    } catch (error) {
      print('获取分类流程失败: $error');
      ToastUtil.showInfo('获取分类流程失败');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // 搜索流程
  Future<void> _performSearch() async {
    if (_searchKeyword.trim().isEmpty) {
      if (_activeTab == 'common') {
        _getMyCommonBpmFlowList();
      } else {
        _getAllBpmFlow();
      }
      return;
    }

    setState(() {
      _loading = true;
    });
    try {
      final list = await ApprovalApi.searchBpmFlow(_searchKeyword);
      setState(() {
        _bpmFlowList = list.map<Map<String, dynamic>>(_normalizeBpmFlowItem).toList();
      });
    } catch (error) {
      print('搜索流程失败: $error');
      ToastUtil.showInfo('搜索流程失败');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // 清除搜索
  void _clearSearch() {
    setState(() {
      _searchKeyword = '';
      _searchController.text = '';
    });
    if (_activeTab == 'common') {
      _getMyCommonBpmFlowList();
    } else {
      _getAllBpmFlow();
    }
  }

  // 切换标签
  void _switchTab(String tab) {
    setState(() {
      _activeTab = tab;
      _selectedCategory = '';
    });
    if (tab == 'common') {
      _getMyCommonBpmFlowList();
    } else {
      _getAllBpmFlow();
    }
  }

  // 选择分类
  void _selectCategory(String sortId) {
    setState(() {
      _selectedCategory = sortId;
    });
    _getBpmFlowByCategory(sortId);
  }

  // 显示流程说明
  void _showBpmRemark(Map<String, dynamic> item) {
    setState(() {
      _bpmRemark = item['remark'] ?? '暂无说明';
      _showRemarkDialog = true;
    });
  }

  // 关闭说明弹窗
  void _closeRemarkPopup() {
    setState(() {
      _showRemarkDialog = false;
    });
  }

  // 创建流程
  Future<void> _createBpm(String flowId) async {
    setState(() {
      _loading = true;
    });
    try {
      final success = await ApprovalApi.createBpmFlow(flowId, _bpmRemark);
      if (success) {
        ToastUtil.showSuccess('发起流程成功');
      } else {
        ToastUtil.showInfo('发起流程失败，请重试');
      }
    } catch (error) {
      print('创建流程失败: $error');
      ToastUtil.showInfo('创建流程失败');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Map<String, dynamic> _normalizeBpmSortItem(dynamic item) {
    if (item is Map<String, dynamic>) {
      return {
        'sortId': item['sortId']?.toString() ?? item['id']?.toString() ?? '',
        'name': item['name'] ?? item['sortName'] ?? item['title'] ?? '',
      };
    }
    return {'sortId': '', 'name': ''};
  }

  Map<String, dynamic> _normalizeBpmFlowItem(dynamic item) {
    if (item is Map<String, dynamic>) {
      return {
        'flowId': item['flowId']?.toString() ?? item['id']?.toString() ?? '',
        'flowName': item['flowName'] ?? item['name'] ?? item['title'] ?? '',
        'flowSortName': item['flowSortName'] ?? item['sortName'] ?? item['categoryName'] ?? '',
        'createUserName': item['createUserName'] ?? item['creatorName'] ?? item['ownerName'] ?? '',
        'remark': item['remark'] ?? item['description'] ?? '',
      };
    }
    return {
      'flowId': '',
      'flowName': '',
      'flowSortName': '',
      'createUserName': '',
      'remark': '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_showRemarkDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (context) => _buildRemarkDialog(),
        ).then((_) {
          setState(() {
            _showRemarkDialog = false;
          });
        });
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('发起审批'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 搜索栏
              _buildSearchBar(),
              const SizedBox(height: 16),

              // 操作按钮
              if (_showClassField)
                Column(
                  children: [
                    _buildActionButtons(),
                    const SizedBox(height: 16),
                  ],
                ),

              // 流程分类
              if (_showClassField)
                Column(
                  children: [
                    _buildCategorySection(),
                    const SizedBox(height: 16),
                  ],
                ),

              // 流程列表
              _buildFlowListSection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.search, color: Colors.grey),
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchKeyword = value;
                      });
                    },
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '流程名称 / 表单名称',
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                if (_searchKeyword.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: _clearSearch,
                      child: const Icon(Icons.clear, color: Colors.grey),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: _performSearch,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1890FF),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('搜索'),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _switchTab('common'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _activeTab == 'common' ? const Color(0xFF1890FF) : Colors.white,
              foregroundColor: _activeTab == 'common' ? Colors.white : Colors.grey,
              side: BorderSide(
                color: _activeTab == 'common' ? const Color(0xFF1890FF) : Colors.grey[300]!,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('常用'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _switchTab('all'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _activeTab == 'all' ? const Color(0xFF1890FF) : Colors.white,
              foregroundColor: _activeTab == 'all' ? Colors.white : Colors.grey,
              side: BorderSide(
                color: _activeTab == 'all' ? const Color(0xFF1890FF) : Colors.grey[300]!,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('全部'),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '流程分类',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _bpmSortList.length,
            itemBuilder: (context, index) {
              final category = _bpmSortList[index];
              final isSelected = _selectedCategory == category['sortId'];
              return GestureDetector(
                onTap: () => _selectCategory(category['sortId']),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF1890FF) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF1890FF) : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    category['name'],
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFlowListSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '流程列表',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        if (_loading)
          _buildLoadingContainer()
        else if (_bpmFlowList.isEmpty)
          _buildEmptyContainer()
        else
          _buildFlowGrid(),
      ],
    );
  }

  Widget _buildLoadingContainer() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: Color(0xFF1890FF),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '加载中...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContainer() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 60,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          const Text(
            '暂无流程数据',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _bpmFlowList.length,
      itemBuilder: (context, index) {
        final item = _bpmFlowList[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 流程卡片头部
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF0F7FF),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Text(
                  item['flowName'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // 流程卡片内容
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          '分类：',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item['flowSortName'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Text(
                          '管理员：',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item['createUserName'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 流程卡片操作
              const Divider(height: 1, color: Colors.grey),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showBpmRemark(item),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(
                            right: BorderSide(color: Colors.grey),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.grey, size: 16),
                            const SizedBox(height: 2),
                            const Text(
                              '说明',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _createBpm(item['flowId']),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          children: [
                            const Icon(Icons.create_outlined, color: Color(0xFF1890FF), size: 16),
                            const SizedBox(height: 2),
                            const Text(
                              '发起',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF1890FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRemarkDialog() {
    return AlertDialog(
      title: const Text('流程说明'),
      content: Text(_bpmRemark),
      actions: [
        TextButton(
          onPressed: _closeRemarkPopup,
          child: const Text('确定'),
        ),
      ],
    );
  }
}
