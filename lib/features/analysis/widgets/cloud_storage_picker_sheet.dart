import 'package:flutter/material.dart';

class CloudStoragePickerSheet extends StatefulWidget {
  final VoidCallback onPickFromSystemCloud;
  final Function(String fileName, String fileSizeFormatted, int sizeBytes, int rows, int columns)
      onSelectCloudSample;
  final Function(String url)? onImportUrl;

  const CloudStoragePickerSheet({
    super.key,
    required this.onPickFromSystemCloud,
    required this.onSelectCloudSample,
    this.onImportUrl,
  });

  static Future<void> show({
    required BuildContext context,
    required VoidCallback onPickFromSystemCloud,
    required Function(String fileName, String fileSizeFormatted, int sizeBytes, int rows, int columns)
        onSelectCloudSample,
    Function(String url)? onImportUrl,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CloudStoragePickerSheet(
        onPickFromSystemCloud: onPickFromSystemCloud,
        onSelectCloudSample: onSelectCloudSample,
        onImportUrl: onImportUrl,
      ),
    );
  }

  @override
  State<CloudStoragePickerSheet> createState() => _CloudStoragePickerSheetState();
}

class _CloudStoragePickerSheetState extends State<CloudStoragePickerSheet> {
  final TextEditingController _urlController = TextEditingController();
  bool _showUrlInput = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFF8F9FF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Drag Handle
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F766E), Color(0xFF005C55)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.cloud_sync_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'التخزين السحابي (Cloud Storage)',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'اختر الخدمة السحابية أو استورد ملفاً سحابياً جاهزاً',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 22),
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'إغلاق',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Cloud Providers
                    const Text(
                      'اختر مزود التخزين السحابي:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Grid of Cloud Providers
                    Row(
                      children: [
                        Expanded(
                          child: _buildProviderCard(
                            title: 'Google Drive',
                            subtitle: 'جوجل درايف',
                            badge: 'شائع',
                            badgeColor: const Color(0xFF10B981),
                            iconColor: const Color(0xFF34A853),
                            icon: Icons.add_to_drive,
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPickFromSystemCloud();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildProviderCard(
                            title: 'OneDrive',
                            subtitle: 'مايكروسوفت',
                            badge: 'Office 365',
                            badgeColor: const Color(0xFF0284C7),
                            iconColor: const Color(0xFF0078D4),
                            icon: Icons.cloud_queue,
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPickFromSystemCloud();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildProviderCard(
                            title: 'Dropbox',
                            subtitle: 'دروب بوكس',
                            iconColor: const Color(0xFF0061FF),
                            icon: Icons.folder_shared_outlined,
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPickFromSystemCloud();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildProviderCard(
                            title: 'سحابة الهاتف',
                            subtitle: 'مجلدات السحابة',
                            iconColor: const Color(0xFF0F766E),
                            icon: Icons.phonelink_setup,
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPickFromSystemCloud();
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Section 2: Direct Cloud Files (Samples / Synced)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'ملفات سحابية جاهزة للمعاينة:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                        Text(
                          'تحميل فوري',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // File 1: Google Drive Sales
                    _buildCloudFileItem(
                      providerName: 'Google Drive',
                      providerColor: const Color(0xFF34A853),
                      fileName: 'sales_data_cloud.xlsx',
                      fileSize: '2.4 MB',
                      rows: 14820,
                      columns: 18,
                      onSelect: () {
                        Navigator.pop(context);
                        widget.onSelectCloudSample(
                          'sales_data_cloud.xlsx',
                          '2.4 MB',
                          2400000,
                          14820,
                          18,
                        );
                      },
                    ),
                    const SizedBox(height: 8),

                    // File 2: OneDrive Inventory
                    _buildCloudFileItem(
                      providerName: 'OneDrive',
                      providerColor: const Color(0xFF0078D4),
                      fileName: 'inventory_snapshot_2024.csv',
                      fileSize: '1.2 MB',
                      rows: 8450,
                      columns: 14,
                      onSelect: () {
                        Navigator.pop(context);
                        widget.onSelectCloudSample(
                          'inventory_snapshot_2024.csv',
                          '1.2 MB',
                          1200000,
                          8450,
                          14,
                        );
                      },
                    ),
                    const SizedBox(height: 8),

                    // File 3: Dropbox Financials
                    _buildCloudFileItem(
                      providerName: 'Dropbox',
                      providerColor: const Color(0xFF0061FF),
                      fileName: 'q3_financial_cloud.xlsx',
                      fileSize: '950 KB',
                      rows: 5200,
                      columns: 16,
                      onSelect: () {
                        Navigator.pop(context);
                        widget.onSelectCloudSample(
                          'q3_financial_cloud.xlsx',
                          '950 KB',
                          950000,
                          5200,
                          16,
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Section 3: Cloud Link / Google Sheets URL Import
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() => _showUrlInput = !_showUrlInput);
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.link,
                                    size: 18,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        'استيراد عبر رابط سحابي أو Google Sheets',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0B1C30),
                                        ),
                                      ),
                                      Text(
                                        'لصق رابط مشاركة مباشر لملف Excel أو CSV',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  _showUrlInput
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: const Color(0xFF64748B),
                                ),
                              ],
                            ),
                          ),
                          if (_showUrlInput) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _urlController,
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                hintText: 'https://docs.google.com/spreadsheets/d/...',
                                hintTextDirection: TextDirection.ltr,
                                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                prefixIcon: const Icon(Icons.cloud_download_outlined, size: 20),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                final url = _urlController.text.trim();
                                if (url.isNotEmpty) {
                                  Navigator.pop(context);
                                  if (widget.onImportUrl != null) {
                                    widget.onImportUrl!(url);
                                  } else {
                                    widget.onSelectCloudSample(
                                      'google_sheets_import.xlsx',
                                      '1.9 MB',
                                      1900000,
                                      12300,
                                      15,
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF005C55),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text(
                                'استيراد وتحليل الرابط السحابي',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
    String? badge,
    Color? badgeColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: (badgeColor ?? const Color(0xFF0F766E)).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: badgeColor ?? const Color(0xFF0F766E),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B1C30),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudFileItem({
    required String providerName,
    required Color providerColor,
    required String fileName,
    required String fileSize,
    required int rows,
    required int columns,
    required VoidCallback onSelect,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE5EEFF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.table_chart_outlined,
              size: 20,
              color: Color(0xFF005C55),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: providerColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      providerName,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: providerColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1C30),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$fileSize • $rows سجل • $columns عمود',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onSelect,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E).withValues(alpha: 0.1),
              foregroundColor: const Color(0xFF0F766E),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'استيراد',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
