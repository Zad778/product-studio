import 'package:flutter/material.dart';
import '../../../core/widgets/copyright_footer.dart';
import '../../product_scanner/presentation/product_capture_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('لا يمكن فتح الرابط $urlString');
    }
  }

  void _openGallery() async {
    if (Platform.isAndroid) {
      final intent = AndroidIntent(
        action: 'android.intent.action.VIEW',
        type: 'image/*',
        flags: [0x10000000],
      );
      await intent.launch();
    } else {
      _launchURL('photos-redirect://');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      // القائمة الجانبية الأنيقة (Drawer)
      drawer: Drawer(
        backgroundColor: const Color(0xFF1A1A1A),
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.cyan.shade900, Colors.black]),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.settings_suggest, size: 50, color: Colors.cyan),
                    SizedBox(height: 10),
                    Text('Product Studio', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('v0.12', style: TextStyle(color: Colors.cyan, fontSize: 12)),
                  ],
                ),
              ),
            ),
            _buildDrawerItem(Icons.chat, 'تواصل واتساب', Colors.green, () => _launchURL('https://wa.me/966500681258')),
            _buildDrawerItem(Icons.phone, 'اتصال هاتفي', Colors.blue, () => _launchURL('tel:+966500681258')),
            _buildDrawerItem(Icons.email, 'البريد الإلكتروني', Colors.red, () => _launchURL('mailto:Mhkc66@gmail.com')),
            const Divider(color: Colors.white10),
            _buildDrawerItem(Icons.share, 'مشاركة التطبيق', Colors.amber, () {
              Share.share('حمل تطبيق Product Studio لتصوير المنتجات باحترافية!');
            }),
            const Spacer(),
            const CopyrightFooter(),
            const SizedBox(height: 10),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Product Studio'),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_open_rounded, size: 30, color: Colors.cyan),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.cyan.shade900, Colors.black]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.cyan.withOpacity(0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.cyan, size: 40),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('أهلاً بك!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('جاهز لتصوير منتجاتك باحترافية؟', style: TextStyle(fontSize: 13, color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  _buildActionCard(
                    context,
                    'تصوير جديد',
                    Icons.camera_enhance,
                    Colors.cyan,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProductCaptureScreen()),
                    ),
                  ),
                  _buildActionCard(
                    context,
                    'المعرض',
                    Icons.photo_library,
                    Colors.amber,
                    _openGallery,
                  ),
                  _buildActionCard(
                    context,
                    'التعليمات',
                    Icons.menu_book,
                    Colors.grey,
                    () => _showInstructions(context),
                  ),
                  // تم إزالة زر المشاركة من هنا ونقله للقائمة الجانبية
                ],
              ),
            ),
            const CopyrightFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
      onTap: onTap,
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 45, color: color),
            const SizedBox(height: 15),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('نصائح التصوير:', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.cyan)),
            const SizedBox(height: 20),
            _instructionLine(Icons.wb_incandescent, 'إضاءة قوية وموحدة.'),
            _instructionLine(Icons.center_focus_strong, 'المنتج في مركز الصورة.'),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                child: const Text('فهمت', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _instructionLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 24),
          const SizedBox(width: 15),
          Text(text, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
