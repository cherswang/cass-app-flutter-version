import 'package:flutter/material.dart';
import 'dart:async';
import '../api/attendance_api.dart';
import '../utils/location_service.dart';
import '../utils/toast_util.dart';
import '../utils/user_manager.dart';

class CheckInPage extends StatefulWidget {
  const CheckInPage({Key? key}) : super(key: key);

  @override
  _CheckInPageState createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = false;
  String _checkinType = '上班打卡';
  String _currentCheckinType = 'morning';
  bool _morningChecked = false;
  bool _afternoonChecked = false;
  String _morningCheckinTime = '';
  String _afternoonCheckinTime = '';
  bool _showConfirmDialog = false;
  String _checkinRemark = '';
  final TextEditingController _remarkController = TextEditingController();
  Map<String, dynamic> _currentLocation = {};
  String _addressInfo = '';
  Map<String, String> _checkinTimeRules = {
    'morningStart': '09:00',
    'morningEnd': '12:00',
    'afternoonStart': '13:00',
    'afternoonEnd': '18:00',
  };

  // 统计页面相关
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  String _selectedStatus = '全部';
  String _selectedType = '全部';
  List<dynamic> _records = [];
  int _currentPage = 1;
  int _pageSize = 15;
  bool _hasMore = true;
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();
  List<int> _years = [];
  List<int> _months = List.generate(12, (index) => index + 1);
  List<String> _statusOptions = ['全部', '上班打卡', '下班打卡'];
  List<String> _typeOptions = ['全部', '正常', '补卡', '迟到', '有事早退', '早退'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _remarkController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50) {
      if (!_isLoading && _hasMore) {
        _loadMoreRecords();
      }
    }
  }

  Future<void> _initData() async {
    await _loadTodayStatus();
    await _getCurrentLocation();
    await _loadAttendConfig();
    _updateCheckinType();
    _loadYears();
    _searchRecords();
  }

  Future<void> _loadAttendConfig() async {
    try {
      final userInfo = await UserManager().getUserInfo();
      if (userInfo == null || userInfo.attend == null || userInfo.attend!.isEmpty) {
        print('用户信息或考勤配置ID为空');
        return;
      }
      
      final configId = userInfo.attend!;
      print('获取考勤配置，configId: $configId');
      
      final config = await AttendanceApi.getAttendConfigById(configId);
      
      if (config != null) {
        print('获取到的考勤配置: $config');
        setState(() {
          if (config['beginTime'] != null) {
            _checkinTimeRules['morningStart'] = config['beginTime'].toString();
          }
          if (config['endTime'] != null) {
            _checkinTimeRules['afternoonEnd'] = config['endTime'].toString();
          }
        });
        print('更新后的打卡时间规则: $_checkinTimeRules');
      }
    } catch (error) {
      print('加载考勤配置失败: $error');
    }
  }

  void _updateCheckinType() {
    final now = DateTime.now();
    final hours = now.hour;
    
    if (hours < 12) {
      if (_morningChecked) {
        _checkinType = '更新\n上班打卡';
      } else {
        _checkinType = '上班打卡';
      }
    } else {
      if (_afternoonChecked) {
        _checkinType = '更新\n下班打卡';
      } else {
        _checkinType = '下班打卡';
      }
    }
  }

  Future<void> _loadTodayStatus() async {
    try {
      print('开始获取今日打卡状态');
      final statusData = await AttendanceApi.getTodayStatus();
      
      if (statusData.isEmpty) {
        print('打卡状态数据为空');
        return;
      }
      
      print('获取到的打卡状态数据: $statusData');
      
      setState(() {
        // 处理上午打卡状态
        _morningChecked = statusData['morningChecked'] == true || 
                         statusData['morningStatus'] == 'checked' ||
                         statusData['morningStatus'] == 'success' ||
                         statusData['morningStatus'] == 1;
                         
        // 处理下午打卡状态
        _afternoonChecked = statusData['afternoonChecked'] == true || 
                          statusData['afternoonStatus'] == 'checked' ||
                          statusData['afternoonStatus'] == 'success' ||
                          statusData['afternoonStatus'] == 1;
        
        // 处理上午打卡时间 - 如果已打卡但时间为空，显示"已打卡"
        if (_morningChecked) {
          _morningCheckinTime = statusData['morningTime']?.toString() ?? 
                              statusData['morningCheckinTime']?.toString() ?? 
                              statusData['morningTimeStr']?.toString() ?? 
                              '已打卡';
        } else {
          _morningCheckinTime = '';
        }
                            
        // 处理下午打卡时间 - 如果已打卡但时间为空，显示"已打卡"
        if (_afternoonChecked) {
          _afternoonCheckinTime = statusData['afternoonTime']?.toString() ?? 
                               statusData['afternoonCheckinTime']?.toString() ?? 
                               statusData['afternoonTimeStr']?.toString() ?? 
                               '已打卡';
        } else {
          _afternoonCheckinTime = '';
        }
      });
      
      print('更新后的打卡状态: 上午=$_morningChecked, 下午=$_afternoonChecked');
      print('更新后的打卡时间: 上午=$_morningCheckinTime, 下午=$_afternoonCheckinTime');
    } catch (error) {
      print('加载今日打卡状态失败: $error');
    }
  }

  void _handleCheckin() {
    final now = DateTime.now();
    final hours = now.hour;
    if (hours < 12) {
      if (_morningChecked) {
        ToastUtil.showInfo('上班已打卡，请勿重复打卡');
        return;
      }
      _currentCheckinType = 'morning';
    } else {
      if (_afternoonChecked) {
        _currentCheckinType = 'afternoon';
      } else {
        _currentCheckinType = 'afternoon';
      }
    }
    _showConfirmDialog2();
  }

  void _confirmCheckin() async {
    setState(() {
      _loading = true;
    });
    try {
      print('开始打卡，类型: $_currentCheckinType, 备注: $_checkinRemark, 位置: $_currentLocation');
      
      final success = await AttendanceApi.submitCheckin(
        checkinType: _currentCheckinType,
        remark: _checkinRemark,
        latitude: _currentLocation['latitude'] ?? 0,
        longitude: _currentLocation['longitude'] ?? 0,
        address: _addressInfo,
      );
      
      print('打卡结果: $success');
      
      if (!success) {
        print('打卡失败: 接口返回false');
        ToastUtil.showInfo('打卡失败，请重试');
        return;
      }
      
      final now = DateTime.now();
      final timeString = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (_currentCheckinType == 'morning') {
          _morningChecked = true;
          _morningCheckinTime = timeString;
        } else {
          _afternoonChecked = true;
          _afternoonCheckinTime = timeString;
        }
        _showConfirmDialog = false;
        _checkinRemark = '';
        _remarkController.text = '';
      });
      
      print('打卡成功，更新状态');
      
      await _loadTodayStatus();
      _searchRecords();
      
      ToastUtil.showSuccess('打卡成功');
      print('打卡流程完成');
    } catch (error) {
      print('打卡失败: $error');
      ToastUtil.showInfo('打卡失败，请重试');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _cancelCheckin() {
    setState(() {
      _showConfirmDialog = false;
      _checkinRemark = '';
      _remarkController.text = '';
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      print('开始获取定位...');
      final position = await LocationService.determinePosition();
      print('获取到的定位信息: lat=${position.latitude}, lng=${position.longitude}');
      
      setState(() {
        _currentLocation = {
          'latitude': position.latitude,
          'longitude': position.longitude,
        };
      });
      
      await _getAddressFromLocation();
    } catch (error) {
      print('获取定位失败: $error');
      setState(() {
        _addressInfo = '定位失败';
      });
    }
  }

  Future<void> _getAddressFromLocation() async {
    try {
      print('开始逆地理编码...');
      final address = await LocationService.getAddressFromCoordinates(
        _currentLocation['latitude'] ?? 0,
        _currentLocation['longitude'] ?? 0,
      );
      print('获取到的地址信息: $address');
      
      setState(() {
        _addressInfo = address;
      });
    } catch (error) {
      print('逆地理编码失败: $error');
      setState(() {
        _addressInfo = '地址解析失败';
      });
    }
  }

  Future<void> _loadYears() async {
    try {
      final years = await AttendanceApi.getMyAttendYear();
      setState(() {
        _years = years;
        if (_years.isNotEmpty && !_years.contains(_selectedYear)) {
          _selectedYear = _years.first;
        }
      });
    } catch (error) {
      print('加载年份失败: $error');
    }
  }

  Future<void> _searchRecords() async {
    setState(() {
      _currentPage = 1;
      _records = [];
      _hasMore = true;
    });
    await _loadRecords();
  }

  Future<void> _loadMoreRecords() async {
    if (_isLoading || !_hasMore) return;
    setState(() {
      _currentPage++;
    });
    await _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      print('开始加载打卡记录: page=$_currentPage, year=$_selectedYear, month=$_selectedMonth');
      
      // 根据uniapp的逻辑转换筛选参数
      String statusParam = '';
      String attendTypeParam = '';
      
      if (_selectedStatus != '全部') {
        // status参数应该是索引：1=上班打卡，2=下班打卡
        final statusIndex = _statusOptions.indexOf(_selectedStatus);
        statusParam = statusIndex.toString();
      }
      
      if (_selectedType != '全部') {
        // attendType参数应该是索引-1：0=正常，1=补卡，2=迟到，3=有事早退，4=早退
        final typeIndex = _typeOptions.indexOf(_selectedType);
        attendTypeParam = (typeIndex - 1).toString();
      }
      
      final records = await AttendanceApi.getAttendanceRecords(
        page: _currentPage,
        pageSize: _pageSize,
        year: _selectedYear.toString(),
        month: _selectedMonth.toString().padLeft(2, '0'),
        status: statusParam,
        attendType: attendTypeParam,
      );
      
      print('获取到打卡记录: ${records.length}条');
      
      setState(() {
        if (_currentPage == 1) {
          _records = records;
        } else {
          _records.addAll(records);
        }
        _hasMore = records.length >= _pageSize;
        _isLoading = false;
      });
    } catch (error) {
      print('加载打卡记录失败: $error');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          '考勤打卡',
          style: TextStyle(
            color: Color(0xFF262626),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF1890FF),
          unselectedLabelColor: const Color(0xFF595959),
          indicatorColor: const Color(0xFF1890FF),
          tabs: const [
            Tab(text: '打卡'),
            Tab(text: '统计'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCheckinPage(),
          _buildStatisticPage(),
        ],
      ),
    );
  }

  Widget _buildCheckinPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          _buildAttendRecord(),
          const SizedBox(height: 15),
          _buildCheckinArea(),
        ],
      ),
    );
  }

  Widget _buildAttendRecord() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '今日打卡记录',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF262626),
                ),
              ),
              TextButton(
                onPressed: () {
                  _tabController.animateTo(1);
                },
                child: const Text(
                  '查看全部',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF1890FF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildAttendRecordList(),
        ],
      ),
    );
  }

  Widget _buildAttendRecordList() {
    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Column(
        children: [
          _buildAttendRecordItem('上班${_checkinTimeRules['morningStart']}', _morningCheckinTime, _morningChecked),
          const SizedBox(height: 10),
          _buildAttendRecordItem('下班${_checkinTimeRules['afternoonEnd']}', _afternoonCheckinTime, _afternoonChecked),
        ],
      ),
    );
  }

  Widget _buildAttendRecordItem(String label, String time, bool checked) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF5A5A5A),
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Text(
                time.isNotEmpty ? time : (checked ? '已打卡' : '未打卡'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: checked ? FontWeight.bold : FontWeight.normal,
                  color: checked ? Color(0xFF52C41A) : Color(0xFF262626),
                ),
              ),
              if (checked && label.contains('下班')) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    _currentCheckinType = 'afternoon';
                    _showConfirmDialog2();
                  },
                  child: const Text(
                    '更新打卡',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF1890FF),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckinArea() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          GestureDetector(
            onTap: _handleCheckin,
            child: _buildAnimatedCheckinButton(),
          ),
          _buildCheckinTip(_addressInfo, isLocation: true),
        ],
      ),
    );
  }

  Widget _buildAnimatedCheckinButton() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 1.0, end: 1.02),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Container(
          width: 180,
          height: 180,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1890FF),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1890FF).withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Transform.scale(
            scale: value,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _checkinType,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCheckinTip(String text, {bool isLocation = false}) {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FFED),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFB7EB8F)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLocation)
            const Icon(
              Icons.location_on,
              size: 14,
              color: Color(0xFF52C41A),
            ),
          if (isLocation) const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF52C41A),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticPage() {
    return Column(
      children: [
        _buildFilterBar(),
        Expanded(
          child: _buildRecordList(),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: _buildFilterItem(
              '年份',
              _selectedYear.toString(),
              () => _showYearPicker(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _buildFilterItem(
              '月份',
              _selectedMonth.toString().padLeft(2, '0'),
              () => _showMonthPicker(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _buildFilterItem(
              '状态',
              _selectedStatus,
              () => _showStatusPicker(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: _buildFilterItem(
              '类型',
              _selectedType,
              () => _showTypePicker(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterItem(String label, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF262626),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: Color(0xFF8C8C8C),
            ),
          ],
        ),
      ),
    );
  }

  void _showYearPicker() {
    _showPicker(
      '选择年份',
      _years.map((y) => y.toString()).toList(),
      _years.indexOf(_selectedYear),
      (index) {
        setState(() {
          _selectedYear = _years[index];
        });
        _searchRecords();
      },
    );
  }

  void _showMonthPicker() {
    _showPicker(
      '选择月份',
      _months.map((m) => m.toString().padLeft(2, '0')).toList(),
      _selectedMonth - 1,
      (index) {
        setState(() {
          _selectedMonth = _months[index];
        });
        _searchRecords();
      },
    );
  }

  void _showStatusPicker() {
    _showPicker(
      '选择状态',
      _statusOptions,
      _statusOptions.indexOf(_selectedStatus),
      (index) {
        setState(() {
          _selectedStatus = _statusOptions[index];
        });
        _searchRecords();
      },
    );
  }

  void _showTypePicker() {
    _showPicker(
      '选择类型',
      _typeOptions,
      _typeOptions.indexOf(_selectedType),
      (index) {
        setState(() {
          _selectedType = _typeOptions[index];
        });
        _searchRecords();
      },
    );
  }

  void _showPicker(String title, List<String> items, int initialIndex, Function(int) onChanged) {
    int selectedIndex = initialIndex;
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 300,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        onChanged(selectedIndex);
                        Navigator.pop(context);
                      },
                      child: const Text(
                        '确定',
                        style: TextStyle(color: Color(0xFF1890FF)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListWheelScrollView.useDelegate(
                  itemExtent: 44,
                  perspective: 0.005,
                  diameterRatio: 1.2,
                  physics: const FixedExtentScrollPhysics(),
                  controller: FixedExtentScrollController(initialItem: initialIndex),
                  onSelectedItemChanged: (index) {
                    selectedIndex = index;
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: (context, index) {
                      if (index < 0 || index >= items.length) return null;
                      return Container(
                        alignment: Alignment.center,
                        child: Text(
                          items[index],
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecordList() {
    if (_records.isEmpty && !_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox,
              size: 64,
              color: Color(0xFFD9D9D9),
            ),
            SizedBox(height: 16),
            Text(
              '暂无打卡记录',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF8C8C8C),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: _records.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _records.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return _buildRecordItem(_records[index]);
      },
    );
  }

  Widget _buildRecordItem(dynamic record) {
    // 根据uniapp的字段映射
    final String nowTime = record['nowTime']?.toString() ?? '';
    final String createTime = record['createTime']?.toString() ?? '';
    final int status = record['status'] is int ? record['status'] : int.tryParse(record['status']?.toString() ?? '0') ?? 0;
    final String attendType = record['attendType']?.toString() ?? '';
    final String address = record['address']?.toString() ?? '';
    final String remark = record['remark']?.toString() ?? '';
    
    return GestureDetector(
      onTap: () => _showRecordDetail(record),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade100),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F7FF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          status == 1 ? '上班打卡' : '下班打卡',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1890FF),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        nowTime.isNotEmpty ? nowTime : (createTime.isNotEmpty ? createTime : ''),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF262626),
                        ),
                      ),
                    ],
                  ),
                  _buildStatusTag(attendType),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _buildDetailRow('打卡时间：', createTime),
                  const SizedBox(height: 6),
                  _buildDetailRow('打卡方式：', status == 1 ? '已打卡' : '下班打卡'),
                  const SizedBox(height: 6),
                  _buildDetailRow('打卡状态：', _getAttendTypeText(attendType)),
                  if (remark.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildDetailRow('备注：', remark),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 根据attendType获取状态标签颜色
  Widget _buildStatusTag(String attendType) {
    Color color;
    String text = _getAttendTypeText(attendType);
    
    switch (attendType) {
      case '0':
        color = const Color(0xFF52C41A); // 正常 - 绿色
        break;
      case '1':
        color = const Color(0xFF1890FF); // 补卡 - 蓝色
        break;
      case '2':
        color = const Color(0xFFFAAD14); // 迟到 - 黄色
        break;
      case '3':
        color = const Color(0xFFFF4D4F); // 有事早退 - 红色
        break;
      case '4':
        color = const Color(0xFFFF4D4F); // 早退 - 红色
        break;
      default:
        color = const Color(0xFF8C8C8C); // 未知 - 灰色
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
        ),
      ),
    );
  }

  // 根据attendType获取状态文本（与uniapp一致）
  String _getAttendTypeText(String attendType) {
    switch (attendType) {
      case '0':
        return '正常';
      case '1':
        return '补卡';
      case '2':
        return '迟到';
      case '3':
        return '有事早退';
      case '4':
        return '早退';
      default:
        return '无';
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF8C8C8C),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF262626),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showRecordDetail(dynamic record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '打卡详情',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF262626),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailItem('打卡类型', (record['status'] == 1 || record['status'] == '1') ? '上班打卡' : '下班打卡'),
                  _buildDetailItem('打卡时间', record['createTime']?.toString() ?? ''),
                  _buildDetailItem('打卡状态', _getAttendTypeText(record['attendType']?.toString() ?? '')),
                  _buildDetailItem('打卡地点', record['address']?.toString() ?? '无'),
                  _buildDetailItem('备注', record['remark']?.toString() ?? '无'),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF8C8C8C),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF262626),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog2() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认打卡'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('打卡类型: ${_currentCheckinType == 'morning' ? '上班打卡' : '下班打卡'}'),
              const SizedBox(height: 8),
              Text('打卡地点: $_addressInfo'),
              const SizedBox(height: 16),
              TextField(
                controller: _remarkController,
                decoration: const InputDecoration(
                  hintText: '请输入备注（可选）',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (value) {
                  setState(() {
                    _checkinRemark = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _cancelCheckin();
              },
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      _confirmCheckin();
                    },
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('确认'),
            ),
          ],
        );
      },
    );
  }
}
