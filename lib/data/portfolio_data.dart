import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';

class PortfolioData {
  PortfolioData._();

  static const String fullName = 'Toypha Lyza';
  static const String sidebarName = 'TOYPHA LYZA';
  static const String roleTitle = 'Telecommunications Engineer';
  static const String heroGreeting = 'HELLO, WELCOME TO MY PORTFOLIO';
  static const String heroHeadline =
      'Technical Support Engineer | Telecommunications & Network Engineering';
  static const String heroBio =
      'Fourth-year Telecommunications and Network Engineering student with '
      'hands-on experience in CCTV installation, IP camera configuration, '
      'network troubleshooting, and ICT/ELV system maintenance.';
  static const String profileImageAsset = 'assets/images/lyza_pro.jpg';

  static const String aboutSummary =
      'Fourth-year Telecommunications and Network Engineering student at the '
      'Institute of Technology of Cambodia (ITC), with an Associate Degree '
      'background in Electronics and Information Technology at the National '
      'Technical Training Institute (NTTI). Experienced in CCTV installation, '
      'IP camera configuration, network troubleshooting, and ICT/ELV system '
      'maintenance through practical training and internship experience. '
      'Interested in telecommunications, satellite communications, network '
      'infrastructure, and security technologies. Eager to strengthen '
      'technical knowledge and gain further hands-on engineering experience.';

  static const List<NavSectionItem> navItems = [
    NavSectionItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    NavSectionItem(
      label: 'About',
      icon: Icons.person_outline,
      selectedIcon: Icons.person_rounded,
    ),
    NavSectionItem(
      label: 'Experience',
      icon: Icons.work_outline,
      selectedIcon: Icons.work_rounded,
    ),
    NavSectionItem(
      label: 'Certifications',
      icon: Icons.workspace_premium_outlined,
      selectedIcon: Icons.workspace_premium_rounded,
    ),
    NavSectionItem(
      label: 'Skills',
      icon: Icons.memory_outlined,
      selectedIcon: Icons.memory_rounded,
    ),
    NavSectionItem(
      label: 'Contact',
      icon: Icons.mail_outline,
      selectedIcon: Icons.mail_rounded,
    ),
  ];

  static const List<EducationEntry> education = [
    EducationEntry(
      institution: 'Institute of Technology of Cambodia (ITC)',
      qualification:
          'Bachelor of Engineering in Telecommunications and Network Engineering',
      dates: 'January 2024 – Present',
      details: ['Fourth-year student.'],
    ),
    EducationEntry(
      institution: 'National Technical Training Institute (NTTI)',
      qualification:
          'Associate Degree in Electronics and Information Technology',
      dates: 'January 2025 – Present',
      details: [
        'Department of Electrical and Electronic.',
        'Academic requirements completed; degree pending.',
      ],
    ),
  ];

  static const List<ExperienceEntry> experiences = [
    ExperienceEntry(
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
    ExperienceEntry(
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
  ];

  static const List<CertificateItem> certificates = [
    CertificateItem(
      assetPath: 'assets/certifications/CGSP-CCTV.jpg',
      title: 'CGSP - CCTV',
      issuer: 'Certified General Security Professional',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/CGSA-CCTV.jpg',
      title: 'CGSA - CCTV',
      issuer: 'Certified General Security Associate',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/CGSA-Access Control.jpg',
      title: 'CGSA - Access Control',
      issuer: 'Certified General Security Associate',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/HCSA-CCTV.jpg',
      title: 'HCSA - CCTV',
      issuer: 'Hikvision Certified Security Associate',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/HCSA-Alarm.jpg',
      title: 'HCSA - Alarm',
      issuer: 'Hikvision Certified Security Associate',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/HCSA-Networking.jpg',
      title: 'HCSA - Networking',
      issuer: 'Hikvision Certified Security Associate',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/HCSA-Video Intercom.jpg',
      title: 'HCSA - Video Intercom',
      issuer: 'Hikvision Certified Security Associate',
      verifyUrl: 'https://www.credly.com/badges/',
    ),
    CertificateItem(
      assetPath: 'assets/certifications/SN_Internship_certi.jpg',
      title: 'SN CCTV Certificate',
      issuer: 'SN CCTV (Security Camera)',
    ),
  ];

  static const List<SkillGroup> skillGroups = [
    SkillGroup(
      title: 'Networking & IT Support',
      icon: Icons.lan_outlined,
      skills: [
        'TCP/IP and IPv4 Addressing',
        'Basic Subnetting and Network Troubleshooting',
        'Ethernet and RJ45 Cabling',
        'Fiber Optic Splicing',
        'Network Switches and Wi-Fi Troubleshooting',
        'Windows Maintenance and Troubleshooting',
        'Printer Troubleshooting',
      ],
    ),
    SkillGroup(
      title: 'CCTV & ELV Systems',
      icon: Icons.videocam_outlined,
      skills: [
        'CCTV and IP Camera Installation and Configuration',
        'DVR/NVR Configuration',
        'IP Camera Activation using HiTools Delivery',
        'Basic Access Control and Security System Troubleshooting',
        'Video Surveillance Systems',
      ],
    ),
    SkillGroup(
      title: 'Relevant Coursework — ITC',
      icon: Icons.school_outlined,
      skills: [
        'TCP/IP and Internet',
        'Computer Networks',
        'Operating Systems (Linux)',
        'Microcontrollers and Sensors',
      ],
    ),
    SkillGroup(
      title: 'Relevant Coursework — NTTI',
      icon: Icons.engineering_outlined,
      skills: [
        'Installation and Maintenance of Intrusion and Access Control Systems',
        'Video Surveillance System Installation',
        'PLC and System Programming',
        'Communication and Networking System Installation',
        'IoT Integration System Installation',
        'Industrial Sensors',
      ],
    ),
    SkillGroup(
      title: 'Key Technical Areas',
      icon: Icons.security_outlined,
      skills: [
        'IP Networking and Configuration',
        'Network-Based Security Solutions',
        'Access Control and Alarm Systems',
        'Video Intercom Systems',
        'Video Surveillance Systems',
        'System Installation and Troubleshooting',
      ],
    ),
  ];

  static const List<ContactEntry> contacts = [
    ContactEntry(
      label: 'Location',
      value: "Ou Baek K'am, Sen Sok, Phnom Penh, Cambodia",
      icon: Icons.location_on_outlined,
    ),
    ContactEntry(
      label: 'Email',
      value: 'lyzatouy@gmail.com',
      icon: Icons.email_outlined,
      actionUri: 'mailto:lyzatouy@gmail.com',
    ),
    ContactEntry(
      label: 'Phone',
      value: '+855 16 917 299',
      icon: Icons.phone_outlined,
      actionUri: 'tel:+85516917299',
    ),
  ];
}
