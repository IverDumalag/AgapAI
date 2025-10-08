import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Terms of Service',
            style: AppTextStyles.titleM(context)
                .copyWith(color: AppColors.textDark)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: const TermsOfServiceContent(),
    );
  }
}

class TermsOfServiceContent extends StatelessWidget {
  const TermsOfServiceContent({super.key});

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
                      'PLEASE READ THESE TERMS OF SERVICE ("TERMS") CAREFULLY. BY CREATING AN ACCOUNT OR USING THE PLATFORM YOU AGREE TO BE BOUND.'),
                  _sectionTitle(context, '1. Definitions'),
                  _para(context,
                      '"Platform" means the AgapAI application, website, APIs, and related services.'),
                  _para(context,
                      '"User", "you" refers to the individual accessing or using the Platform.'),
                  _sectionTitle(context, '2. Eligibility & Account'),
                  _para(context,
                      'You represent that you are at least the age of majority in your jurisdiction, or have parental consent. You must provide accurate registration information and maintain the security of your credentials.'),
                  _sectionTitle(context, '3. License Grant'),
                  _para(context,
                      'Subject to compliance with these Terms, we grant you a limited, non-transferable, revocable license to access and use the Platform for personal, non-commercial educational purposes.'),
                  _sectionTitle(context, '4. Acceptable Use'),
                  _para(context,
                      'You agree not to: (a) reverse engineer or interfere with the Platform; (b) attempt unauthorized access; (c) upload malicious code; (d) use the Platform to infringe intellectual property; (e) misuse any data obtained through the Platform.'),
                  _sectionTitle(context, '5. User Content'),
                  _para(context,
                      'You retain ownership of content you submit. You grant us a worldwide, non-exclusive, royalty-free license to host, store, process, and display such content solely to operate and improve the Platform.'),
                  _sectionTitle(context, '6. Intellectual Property'),
                  _para(context,
                      'All trademarks, logos, and proprietary content on the Platform are owned by us or our licensors. No rights are granted except as expressly stated.'),
                  _sectionTitle(context, '7. Privacy'),
                  _para(context,
                      'Your use is also governed by our Privacy Policy. By using the Platform you consent to the collection and processing of information as described there.'),
                  _sectionTitle(context, '8. Third-Party Services'),
                  _para(context,
                      'We may integrate third-party services (e.g., authentication, storage, AI APIs). Their use may be subject to their own terms and privacy policies.'),
                  _sectionTitle(context, '9. Disclaimers'),
                  _para(context,
                      'THE PLATFORM IS PROVIDED "AS IS" AND "AS AVAILABLE" WITHOUT WARRANTIES OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING MERCHANTABILITY, FITNESS, OR NON-INFRINGEMENT.'),
                  _sectionTitle(context, '10. Limitation of Liability'),
                  _para(context,
                      'TO THE MAXIMUM EXTENT PERMITTED BY LAW, WE SHALL NOT BE LIABLE FOR INDIRECT, INCIDENTAL, CONSEQUENTIAL, SPECIAL, OR PUNITIVE DAMAGES, OR ANY LOSS OF DATA OR PROFITS.'),
                  _sectionTitle(context, '11. Indemnification'),
                  _para(context,
                      'You agree to indemnify and hold harmless AgapAI and its affiliates from claims arising out of your misuse of the Platform or violation of these Terms.'),
                  _sectionTitle(context, '12. Suspension & Termination'),
                  _para(context,
                      'We may suspend or terminate access for any violation, suspected fraudulent activity, or to comply with legal obligations.'),
                  _sectionTitle(context, '13. Changes to Terms'),
                  _para(context,
                      'We may update these Terms. Material changes will be notified via the Platform or email. Continued use after changes constitutes acceptance.'),
                  _sectionTitle(context, '14. Governing Law'),
                  _para(context,
                      'These Terms are governed by the laws of your principal place of operation unless otherwise required by applicable law.'),
                  _sectionTitle(context, '15. Contact'),
                  _para(context, 'Questions: support@agapai.example'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
