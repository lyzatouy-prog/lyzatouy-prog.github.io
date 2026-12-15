import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is only configured for the web build (see firebase_options.dart).
  if (kIsWeb) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  }

  runApp(const MyPortfolio());
}

// ==========================================
// 1. MAIN APPLICATION
// ==========================================

class MyPortfolio extends StatelessWidget {
  const MyPortfolio({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Can we try again?',

      // Track screen views in Firebase Analytics on the web build.
      navigatorObservers: [
        if (kIsWeb)
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F9FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3457D5),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),

      home: const PortfolioScreen(),
    );
  }
}

// ==========================================
// 2. PORTFOLIO SCREEN
// ==========================================

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final ValueNotifier<int> selectedIndex = ValueNotifier(0);

  final List<String> menuItems = [
    'Home',
    'About',
    'Experience',
    'Certifications',
    'Skills',
    'Contact',
  ];

  final List<IconData> menuIcons = [
    Icons.home_outlined,
    Icons.person_outline,
    Icons.work_outline,
    Icons.workspace_premium_outlined,
    Icons.code_outlined,
    Icons.mail_outline,
  ];

  final List<GlobalKey> sectionKeys = List.generate(6, (index) => GlobalKey());

  // Navigate to selected section
  Future<void> navigateTo(int index) async {
    final targetContext = sectionKeys[index].currentContext;

    if (targetContext == null) return;

    selectedIndex.value = index;

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }

  void updateSelectedSection() {
    final activationLine = MediaQuery.paddingOf(context).top + 120;
    var visibleIndex = 0;

    for (var index = 0; index < sectionKeys.length; index++) {
      final renderObject = sectionKeys[index].currentContext
          ?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;

      if (renderObject.localToGlobal(Offset.zero).dy > activationLine) break;
      visibleIndex = index;
    }

    if (visibleIndex != selectedIndex.value && mounted) {
      selectedIndex.value = visibleIndex;
    }
  }

  @override
  void dispose() {
    selectedIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 800;

        return Scaffold(
          // MOBILE NAVIGATION
          bottomNavigationBar: isMobile
              ? ValueListenableBuilder<int>(
                  valueListenable: selectedIndex,
                  builder: (context, index, child) {
                    return NavigationBar(
                      selectedIndex: index,
                      onDestinationSelected: navigateTo,
                      destinations: List.generate(
                        menuItems.length,
                        (index) => NavigationDestination(
                          icon: Icon(menuIcons[index]),
                          label: menuItems[index],
                        ),
                      ),
                    );
                  },
                )
              : null,

          body: Row(
            children: [
              // DESKTOP SIDEBAR
              if (!isMobile)
                ValueListenableBuilder<int>(
                  valueListenable: selectedIndex,
                  builder: (context, index, child) {
                    return Sidebar(
                      selectedIndex: index,
                      menuItems: menuItems,
                      menuIcons: menuIcons,
                      onItemSelected: navigateTo,
                    );
                  },
                ),

              // MAIN CONTENT
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification &&
                        notification.depth == 0) {
                      updateSelectedSection();
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 20 : 48,
                            vertical: 40,
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              HomeSection(
                                key: sectionKeys[0],
                                isMobile: isMobile,
                              ),

                              SizedBox(height: isMobile ? 64 : 88),

                              AboutSection(key: sectionKeys[1]),

                              SizedBox(height: isMobile ? 64 : 88),

                              ExperienceSection(key: sectionKeys[2]),

                              SizedBox(height: isMobile ? 64 : 88),

                              CertificationSection(key: sectionKeys[3]),

                              SizedBox(height: isMobile ? 64 : 88),

                              SkillsSection(key: sectionKeys[4]),

                              SizedBox(height: isMobile ? 64 : 88),

                              ContactSection(key: sectionKeys[5]),

                              SizedBox(height: isMobile ? 40 : 60),

                              const PortfolioFooter(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// 3. DESKTOP SIDEBAR
// ==========================================

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final List<String> menuItems;
  final List<IconData> menuIcons;
  final Function(int) onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.menuItems,
    required this.menuIcons,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Material(
        color: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),
              const CircleAvatar(
                radius: 35,
                backgroundImage: AssetImage('assets/images/lyza_pro.jpg'),
              ),
              const SizedBox(height: 14),
              const Text(
                'TOYPHA LYZA',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Technical Support Engineer',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: List.generate(menuItems.length, (index) {
                    final selected = selectedIndex == index;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 3,
                      ),
                      child: ListTile(
                        selected: selected,
                        selectedTileColor: const Color(0xFFE8EDFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: Icon(
                          menuIcons[index],
                          color: selected
                              ? const Color(0xFF3457D5)
                              : Colors.grey,
                        ),
                        title: Text(
                          menuItems[index],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: selected
                                ? const Color(0xFF3457D5)
                                : Colors.black87,
                          ),
                        ),
                        onTap: () => onItemSelected(index),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PortfolioFooter extends StatelessWidget {
  const PortfolioFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.code, size: 18, color: Color(0xFF3457D5)),
              const SizedBox(width: 8),
              Text(
                'Toypha Lyza',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Built with <3 using Flutter',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          const Text(
            '© 2026 Toypha Lyza. All rights reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 4. HOME SECTION
// ==========================================

class HomeSection extends StatelessWidget {
  final bool isMobile;

  const HomeSection({super.key, required this.isMobile});

  static const String _githubUrl = 'https://github.com/lyzatouy-prog';
  static const String _linkedInUrl =
      'https://www.linkedin.com/in/toypha-lyza-37b619209/';

  static Future<void> _openExternalUrl(
    BuildContext context,
    String url,
    String label,
  ) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $label. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );

    final introduction = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HELLO, WELCOME TO MY PORTFOLIO',
          style: TextStyle(
            color: Color(0xFF3457D5),
            letterSpacing: 2,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "I'm Toypha Lyza",
          style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'Technical Support Engineer | Telecommunications & '
          'Network Engineering',
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF3457D5),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Fourth-year Telecommunications and Network Engineering '
          'student with hands-on experience in CCTV installation, '
          'IP camera configuration, network troubleshooting, and '
          'ICT/ELV system maintenance.',
          style: TextStyle(fontSize: 15, height: 1.8, color: Colors.black54),
        ),
        const SizedBox(height: 25),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    _openExternalUrl(context, _githubUrl, 'GitHub'),
                style: buttonStyle,
                icon: const Icon(Icons.code, size: 18),
                label: const Text('GitHub'),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () =>
                    _openExternalUrl(context, _linkedInUrl, 'LinkedIn'),
                style: buttonStyle,
                icon: const Icon(Icons.work_outline, size: 18),
                label: const Text('LinkedIn'),
              ),
            ],
          ),
        ),
      ],
    );

    final profileSize = isMobile ? 180.0 : 280.0;
    final profileImage = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: profileSize,
          maxHeight: profileSize,
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE8EDFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3457D5), width: 4),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/lyza_pro.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
        ),
      ),
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 430),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                profileImage,
                const SizedBox(height: 36),
                introduction,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 2, child: introduction),
                const SizedBox(width: 50),
                Expanded(flex: 1, child: profileImage),
              ],
            ),
    );
  }
}

// ==========================================
// 5. ABOUT SECTION
// ==========================================

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioSection(
      title: 'About',
      subtitle:
          'Telecommunications, network infrastructure, and technical support.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fourth-year Telecommunications and Network Engineering student '
            'at the Institute of Technology of Cambodia (ITC), with an '
            'Associate Degree background in Electronics and Information '
            'Technology at the National Technical Training Institute (NTTI). '
            'Experienced in CCTV installation, IP camera configuration, '
            'network troubleshooting, and ICT/ELV system maintenance through '
            'practical training and internship experience. Interested in '
            'telecommunications, satellite communications, network '
            'infrastructure, and security technologies. Eager to strengthen '
            'technical knowledge and gain further hands-on engineering '
            'experience.',
            style: TextStyle(fontSize: 15, height: 1.8, color: Colors.black54),
          ),
          const SizedBox(height: 28),
          const Text(
            'Education',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          const EducationItem(
            institution: 'Institute of Technology of Cambodia (ITC)',
            qualification: 'Bachelor of Engineering in Telecommunications and Network Engineering',
            dates: 'January 2024 – Present',
            details: ['Fourth-year student.'],
          ),
          const SizedBox(height: 14),
          const EducationItem(
            institution: 'National Technical Training Institute (NTTI)',
            qualification:
                'Associate Degree in Electronics and Information Technology',
            dates: 'January 2025 – Present',
            details: [
              'Department of Electrical and Electronic.',
              'Academic requirements completed; degree pending.',
            ],
          ),
        ],
      ),
    );
  }
}

class EducationItem extends StatelessWidget {
  final String institution;
  final String qualification;
  final String dates;
  final List<String> details;

  const EducationItem({
    super.key,
    required this.institution,
    required this.qualification,
    required this.dates,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            institution,
            style: const TextStyle(
              color: Color(0xFF3457D5),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            qualification,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(dates, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 10),
          ResumeBulletList(items: details),
        ],
      ),
    );
  }
}

// ==========================================
// 6. EXPERIENCE SECTION
// ==========================================

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioSection(
      title: 'Professional Experience',
      subtitle: 'Hands-on technical support, CCTV, and ELV experience.',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExperienceItem(
            title: 'Technical Support Intern',
            organization: 'Westec Corporation',
            duration: '3 Months',
            responsibilities: [
              'Assisted the Technical Support Team with inspection, maintenance, and troubleshooting of ICT and ELV systems.',
              'Activated and configured IP cameras using HiTools Delivery.',
              'Configured IPv4 settings and resolved subnet connectivity issues.',
              'Troubleshot CCTV camera settings, including incorrect date and time configurations.',
              'Performed basic Windows maintenance, malware scans, Windows Security checks, and system updates.',
              'Checked Wi-Fi connectivity, network switches, and printers during computer laboratory support activities.',
              'Assisted technicians with technical service activities involving CCTV, access control, UPS, and network equipment.',
            ],
          ),

          const SizedBox(height: 20),

          ExperienceItem(
            title: 'CCTV Technician Trainee',
            organization: 'SN CCTV (Security Camera)',
            duration: '3 Months',
            responsibilities: [
              'Assisted with CCTV camera installation, configuration, and maintenance.',
              'Installed and configured DVR/NVR systems.',
              'Performed UTP cable installation and RJ45 crimping.',
              'Configured IP cameras and basic network settings.',
              'Assisted in troubleshooting CCTV systems and network connectivity issues.',
              'Participated in on-site installation and maintenance projects.',
            ],
          ),
        ],
      ),
    );
  }
}

class ExperienceItem extends StatelessWidget {
  final String title;
  final String organization;
  final String duration;
  final List<String> responsibilities;

  const ExperienceItem({
    super.key,
    required this.title,
    required this.organization,
    required this.duration,
    required this.responsibilities,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          Text(
            organization,
            style: const TextStyle(
              color: Color(0xFF3457D5),
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            duration,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 14),
          ResumeBulletList(items: responsibilities),
        ],
      ),
    );
  }
}

class ResumeBulletList extends StatelessWidget {
  final List<String> items;

  const ResumeBulletList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 7),
                child: Icon(Icons.circle, size: 7, color: Color(0xFF3457D5)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(item, style: const TextStyle(height: 1.6))),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ==========================================
// 7. CERTIFICATION SECTION
// ==========================================

class CertificationSection extends StatelessWidget {
  const CertificationSection({super.key});

  static Future<void> _openCredly(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse('https://www.credly.com/badges/'),
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Credly. Please try again.'),
        ),
      );
    }
  }

  static const certificates = [
    ('assets/certifications/CGSA-Access Control.jpg', 'CGSA - Access Control'),
    ('assets/certifications/CGSA-CCTV.jpg', 'CGSA - CCTV'),
    ('assets/certifications/CGSP-CCTV.jpg', 'CGSP - CCTV'),
    ('assets/certifications/HCSA-Alarm.jpg', 'HCSA - Alarm'),
    ('assets/certifications/HCSA-CCTV.jpg', 'HCSA - CCTV'),
    ('assets/certifications/HCSA-Networking.jpg', 'HCSA - Networking'),
    ('assets/certifications/HCSA-Video Intercom.jpg', 'HCSA - Video Intercom'),
    ('assets/certifications/SN_Internship_certi.jpg', 'SN CCTV Certificate'),
  ];

  @override
  Widget build(BuildContext context) {
    return PortfolioSection(
      title: 'Certifications',
      subtitle: 'My training and professional certificates.',

      child: LayoutBuilder(
        builder: (context, constraints) {
          int columns = constraints.maxWidth > 650 ? 3 : 2;

          return GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 0.9,
            children: certificates.map((certificate) {
              return Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.black12),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  mouseCursor: SystemMouseCursors.click,
                  onTap: () => _openCredly(context),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            certificate.$1,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            cacheWidth:
                                (constraints.maxWidth /
                                        columns *
                                        MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          certificate.$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// ==========================================
// 8. SKILLS SECTION
// ==========================================

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioSection(
      title: 'Technical Skills & Coursework',
      subtitle:
          'Practical skills, relevant studies, and technical focus areas.',
      child: Column(
        children: [
          _skillGroup('Networking & IT Support', [
            'TCP/IP and IPv4 Addressing',
            'Basic Subnetting and Network Troubleshooting',
            'Ethernet and RJ45 Cabling',
            'Fiber Optic Splicing',
            'Network Switches and Wi-Fi Troubleshooting',
            'Windows Maintenance and Troubleshooting',
            'Printer Troubleshooting',
          ]),
          const SizedBox(height: 16),
          _skillGroup('CCTV & ELV Systems', [
            'CCTV and IP Camera Installation and Configuration',
            'DVR/NVR Configuration',
            'IP Camera Activation using HiTools Delivery',
            'Basic Access Control and Security System Troubleshooting',
            'Video Surveillance Systems',
          ]),
          const SizedBox(height: 16),
          _skillGroup('Relevant Coursework — ITC', [
            'TCP/IP and Internet',
            'Computer Networks',
            'Operating Systems (Linux)',
            'Microcontrollers and Sensors',
          ]),
          const SizedBox(height: 16),
          _skillGroup('Relevant Coursework — NTTI', [
            'Installation and Maintenance of Intrusion and Access Control Systems',
            'Video Surveillance System Installation',
            'PLC and System Programming',
            'Communication and Networking System Installation',
            'IoT Integration System Installation',
            'Industrial Sensors',
          ]),
          const SizedBox(height: 16),
          _skillGroup('Key Technical Areas', [
            'IP Networking and Configuration',
            'Network-Based Security Solutions',
            'Access Control and Alarm Systems',
            'Video Intercom Systems',
            'Video Surveillance Systems',
            'System Installation and Troubleshooting',
          ]),
        ],
      ),
    );
  }

  Widget _skillGroup(String title, List<String> skills) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: skills.map((skill) {
              return Chip(
                avatar: const Icon(
                  Icons.code,
                  size: 18,
                  color: Color(0xFF3457D5),
                ),
                label: Text(skill),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Colors.black12),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 9. CONTACT SECTION
// ==========================================

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  static const String _recipientEmail = 'lyzatouy@gmail.com';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    final body = 'Name: $name\nEmail: $email\n\n$message';
    final mailtoUri = Uri(
      scheme: 'mailto',
      path: _recipientEmail,
      query:
          'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    );

    final opened = await launchUrl(
      mailtoUri,
      mode: LaunchMode.externalApplication,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opened
              ? 'Opening your email app...'
              : 'Could not open email app. Please email $_recipientEmail directly.',
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF8F9FC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.black12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contactInfoCard = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: Icon(Icons.location_on_outlined),
            title: Text('Location'),
            subtitle: Text("Ou Baek K'am, Sen Sok, Phnom Penh, Cambodia"),
          ),
          ListTile(
            leading: Icon(Icons.email_outlined),
            title: Text('Email'),
            subtitle: Text(_recipientEmail),
          ),
          ListTile(
            leading: Icon(Icons.phone_outlined),
            title: Text('Phone'),
            subtitle: Text('+855 16 917 299'),
          ),
        ],
      ),
    );

    final emailBoxCard = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Send Me an Email',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Write your message below to send directly to $_recipientEmail.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: _fieldDecoration('Your Name', 'Enter your name'),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: _fieldDecoration(
                'Your Email',
                'Enter your email address',
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty || !trimmed.contains('@')) {
                  return 'Please enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subjectController,
              decoration: _fieldDecoration('Subject', 'Enter email subject'),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a subject.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              decoration: _fieldDecoration(
                'Message',
                'Write your message here...',
              ),
              minLines: 4,
              maxLines: 6,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your message.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _sendEmail,
              icon: const Icon(Icons.send_outlined, size: 18),
              label: const Text('Send Email'),
            ),
          ],
        ),
      ),
    );

    return PortfolioSection(
      title: 'Contact Me',
      subtitle: "Let's connect and work together.",
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: contactInfoCard),
                const SizedBox(width: 20),
                Expanded(flex: 3, child: emailBoxCard),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              contactInfoCard,
              const SizedBox(height: 20),
              emailBoxCard,
            ],
          );
        },
      ),
    );
  }
}

// ==========================================
// 10. REUSABLE SECTION WIDGET
// ==========================================

class PortfolioSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const PortfolioSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        Text(
          subtitle,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),

        const SizedBox(height: 25),

        child,
      ],
    );
  }
}
