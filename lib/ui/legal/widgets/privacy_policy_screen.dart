import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Privacy Policy',
            style: AppTextStyles.titleM(context)
                .copyWith(color: AppColors.textDark)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: const PrivacyPolicyContent(),
    );
  }
}

class PrivacyPolicyContent extends StatelessWidget {
  const PrivacyPolicyContent({super.key});

  TextSpan _sectionTitle(BuildContext ctx, String text) => TextSpan(
        text: '\n$text\n',
        style: AppTextStyles.titleS(ctx)
            .copyWith(fontWeight: FontWeight.w700, color: AppColors.textDark),
      );

  TextSpan _para(BuildContext ctx, String text) => TextSpan(
        text: '$text\n',
        style: AppTextStyles.bodyM(ctx)
            .copyWith(color: AppColors.textDark, height: 1.4),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Scrollbar(
          child: SingleChildScrollView(
            child: RichText(
              text: TextSpan(
                children: [
                  _para(context, 'Last Updated: August 20, 2025'),
                  _para(context,
                      'This Privacy Policy explains how AgapAI ("we", "our") collects, uses, stores, and shares information when you use the Platform.'),
                  _sectionTitle(context, '1. Information We Collect'),
                  _para(context,
                      'Account Data: email, username, profile details you provide.'),
                  _para(context,
                      'Usage Data: interactions, session progress, feature usage, device and log data.'),
                  _para(context,
                      'Content Data: text extracted from uploads, summaries, explanations you record.'),
                  _para(context,
                      'Technical Data: IP address (obfuscated where possible), device identifiers, operating system, app version.'),
                  _sectionTitle(context, '2. How We Use Information'),
                  _para(context,
                      'Provide & Improve: personalize learning experience, generate summaries, evaluate explanations.'),
                  _para(context,
                      'Analytics: aggregate performance metrics to enhance feature quality.'),
                  _para(context,
                      'Security & Compliance: detect abuse, enforce Terms, meet legal obligations.'),
                  _sectionTitle(context, '3. Legal Bases (Where Applicable)'),
                  _para(context,
                      'Performance of a contract (providing the service), legitimate interests (improving and securing), consent (optional features), compliance with legal obligations.'),
                  _sectionTitle(context, '4. Data Sharing'),
                  _para(context,
                      'Vendors: cloud hosting, authentication, storage, analytics—bound by confidentiality obligations.'),
                  _para(context,
                      'Legal: if required to comply with law or protect rights.'),
                  _para(
                      context, 'No Sale: we do not sell personal information.'),
                  _sectionTitle(context, '5. International Transfers'),
                  _para(context,
                      'Data may be processed in jurisdictions with different data protection laws. Safeguards (e.g., contractual clauses) are applied where required.'),
                  _sectionTitle(context, '6. Retention'),
                  _para(context,
                      'We retain personal data only as long as necessary for purposes described or as required by law, then securely delete or anonymize it.'),
                  _sectionTitle(context, '7. Security'),
                  _para(context,
                      'We implement administrative, technical, and physical safeguards. No method is 100% secure; users should also maintain good security practices.'),
                  _sectionTitle(context, '8. Your Rights'),
                  _para(context,
                      'Access, correction, deletion, portability, restriction, objection, and withdrawal of consent (where applicable). Exercise via support@agapai.example.'),
                  _sectionTitle(context, '9. Children'),
                  _para(context,
                      'We do not knowingly collect personal data from children under the age of digital consent without appropriate authorization.'),
                  _sectionTitle(context, '10. Third-Party Links'),
                  _para(context,
                      'The Platform may link to external resources not operated by us; this Policy does not cover third-party sites.'),
                  _sectionTitle(context, '11. Changes to This Policy'),
                  _para(context,
                      'Material updates will be notified through the Platform or by email. Continued use constitutes acceptance.'),
                  _sectionTitle(context, '12. Contact'),
                  _para(
                      context, 'Questions or requests: support@agapai.example'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
