import 'package:flutter/material.dart';

class NavSectionItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const NavSectionItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

class EducationEntry {
  final String institution;
  final String qualification;
  final String dates;
  final List<String> details;

  const EducationEntry({
    required this.institution,
    required this.qualification,
    required this.dates,
    required this.details,
  });
}

class ExperienceEntry {
  final String title;
  final String organization;
  final String duration;
  final List<String> responsibilities;

  const ExperienceEntry({
    required this.title,
    required this.organization,
    required this.duration,
    required this.responsibilities,
  });
}

class CertificateItem {
  final String assetPath;
  final String title;
  final String issuer;
  final String? verifyUrl;

  const CertificateItem({
    required this.assetPath,
    required this.title,
    required this.issuer,
    this.verifyUrl,
  });
}

class SkillGroup {
  final String title;
  final IconData icon;
  final List<String> skills;

  const SkillGroup({
    required this.title,
    required this.icon,
    required this.skills,
  });
}

class ContactEntry {
  final String label;
  final String value;
  final IconData icon;
  final String? actionUri;

  const ContactEntry({
    required this.label,
    required this.value,
    required this.icon,
    this.actionUri,
  });
}
