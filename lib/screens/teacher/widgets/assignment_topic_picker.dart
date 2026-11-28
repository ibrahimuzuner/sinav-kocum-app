import 'package:flutter/material.dart';
import '../../../services/predefined_data.dart';

/// Öğretmenlerin ödev verirken müfredat konularını liste şeklinde
/// arayıp seçebilmesini sağlayan zengin liste bileşeni.
class AssignmentTopicPicker extends StatefulWidget {
  final String courseName;
  final String? targetExam;
  final String selectedTopic;
  final ValueChanged<String> onTopicSelected;
  final bool isDark;

  const AssignmentTopicPicker({
    super.key,
    required this.courseName,
    this.targetExam,
    required this.selectedTopic,
    required this.onTopicSelected,
    required this.isDark,
  });

  @override
  State<AssignmentTopicPicker> createState() => _AssignmentTopicPickerState();
}

class _AssignmentTopicPickerState extends State<AssignmentTopicPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'all'; // 'all', 'tyt', 'ayt'
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final allTopics = PredefinedData.getAssignmentTopics(
      courseName: widget.courseName,
      targetExam: widget.targetExam,
    );

    final hasTyt = allTopics.any((t) => t.id.startsWith('tyt_'));
    final hasAyt = allTopics.any((t) => t.id.startsWith('ayt_'));
    final showSegment = hasTyt && hasAyt;

    final filteredTopics = allTopics.where((t) {
      if (_filter == 'tyt' && !t.id.startsWith('tyt_')) return false;
      if (_filter == 'ayt' && !t.id.startsWith('ayt_')) return false;
      if (_searchQuery.isNotEmpty) {
        return t.name.toLowerCase().contains(_searchQuery);
      }
      return true;
    }).toList();

    final tytCount = allTopics.where((t) => t.id.startsWith('tyt_')).length;
    final aytCount = allTopics.where((t) => t.id.startsWith('ayt_')).length;

    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final cardBg = isDark ? const Color(0xFF0F172A) : Colors.white;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.format_list_bulleted_rounded, size: 18, color: Color(0xFF4F46E5)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${widget.courseName} Müfredat Konuları',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${filteredTopics.length} Konu',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Ödev vermek istediğiniz konuyu listeden seçin:',
            style: TextStyle(fontSize: 11.5, color: isDark ? Colors.white60 : const Color(0xFF64748B)),
          ),
          const SizedBox(height: 8),

          // TYT / AYT Filtre Çipleri
          if (showSegment) ...[
            Row(
              children: [
                _buildFilterChip(
                  label: 'Tümü (${allTopics.length})',
                  selected: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                  isDark: isDark,
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  label: 'TYT ($tytCount)',
                  selected: _filter == 'tyt',
                  badgeColor: const Color(0xFF2563EB),
                  onTap: () => setState(() => _filter = 'tyt'),
                  isDark: isDark,
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  label: 'AYT ($aytCount)',
                  selected: _filter == 'ayt',
                  badgeColor: const Color(0xFF7C3AED),
                  onTap: () => setState(() => _filter = 'ayt'),
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],

          // Konu Arama Çubuğu
          SizedBox(
            height: 38,
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'Konu ara... (Örn: Üslü sayılar, Hücre, Dalgalar)',
                hintStyle: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : const Color(0xFF94A3B8)),
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                filled: true,
                fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Konu Listesi
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
            child: filteredTopics.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Aramanızla eşleşen konu bulunamadı.\nAşağıdan serbest ödev başlığı yazabilirsiniz.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  )
                : Scrollbar(
                    thumbVisibility: true,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: filteredTopics.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      ),
                      itemBuilder: (context, index) {
                        final topic = filteredTopics[index];
                        final isSelected = widget.selectedTopic == topic.name;
                        final isTyt = topic.id.startsWith('tyt_');
                        final isAyt = topic.id.startsWith('ayt_');

                        return InkWell(
                          onTap: () => widget.onTopicSelected(topic.name),
                          child: Container(
                            color: isSelected
                                ? const Color(0xFF4F46E5).withValues(alpha: isDark ? 0.25 : 0.12)
                                : Colors.transparent,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Row(
                              children: [
                                if (isTyt)
                                  _buildBadge('TYT', const Color(0xFF2563EB))
                                else if (isAyt)
                                  _buildBadge('AYT', const Color(0xFF7C3AED))
                                else
                                  const Icon(Icons.circle, size: 7, color: Color(0xFF4F46E5)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    topic.name,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected
                                          ? const Color(0xFF4F46E5)
                                          : (isDark ? Colors.white : const Color(0xFF1E293B)),
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF4F46E5))
                                else
                                  Icon(
                                    Icons.radio_button_unchecked_rounded,
                                    size: 16,
                                    color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),

          if (widget.selectedTopic.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.check_rounded, size: 14, color: Color(0xFF10B981)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Seçilen: ${widget.selectedTopic}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onTopicSelected(''),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: const Text('Temizle', style: TextStyle(fontSize: 11, color: Colors.redAccent)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required bool isDark,
    Color? badgeColor,
  }) {
    final activeColor = badgeColor ?? const Color(0xFF4F46E5);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: isDark ? 0.3 : 0.15)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeColor : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected ? activeColor : (isDark ? Colors.white70 : const Color(0xFF475569)),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
