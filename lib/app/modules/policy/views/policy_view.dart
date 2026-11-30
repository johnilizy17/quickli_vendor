import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:quickli_vendor/app/constants/color_constant.dart';
import 'package:quickli_vendor/app/modules/policy/controllers/policy_controller.dart';
import 'package:quickli_vendor/app/widgets/text/custom_text.dart';
import 'package:quickli_vendor/app/widgets/webview/app_web_view.dart';

class PolicyView extends GetView<PolicyController> {
  const PolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18.sp,
                      color: ColorConstant.qBlack,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  customText(
                    text: 'Privacy & Security',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            // ── Policy links ────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7FA),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    _PolicyRow(
                      label: 'Terms & conditions',
                      onTap: () => _openPolicyPage(
                        'Terms and Conditions',
                        'https://www.quickliapp.com/terms',
                        _getTermsContent(),
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 16.w,
                      endIndent: 16.w,
                      color: Colors.grey.shade200,
                    ),
                    _PolicyRow(
                      label: 'Data policy',
                      onTap: () => _openPolicyPage(
                        'Data Policy',
                        'https://www.quickliapp.com/privacy-policy',
                        _getPrivacyContent(),
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 16.w,
                      endIndent: 16.w,
                      color: Colors.grey.shade200,
                    ),
                    _PolicyRow(
                      label: 'Refund policy',
                      onTap: () => _openPolicyPage(
                        'Refund Policy',
                        'https://www.quickliapp.com/refund-policy',
                        _getRefundContent(),
                      ),
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // ── Deactivate account button (bottom) ──────────────────
          ],
        ),
      ),
    );
  }

  void _openPolicyPage(String title, String url, String fallbackContent) {
    Get.to(
      () => AppWebViewPage(
        title: title,
        url: url,
        fallbackContent: fallbackContent,
      ),
    );
  }

  String _getTermsContent() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Terms and Conditions - Quickli</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            margin: 0;
            padding: 20px;
            color: #333;
            background-color: #fff;
        }
        h1 { color: #7679EC; margin-bottom: 10px; }
        h2 { color: #5A5ED8; margin-top: 30px; }
        h3 { color: #666; }
        p { margin-bottom: 15px; }
        .last-updated { color: #888; font-size: 14px; }
    </style>
</head>
<body>
    <h1>Terms and Conditions</h1>
    <p class="last-updated">Last updated: December 2024</p>
    
    <h2>1. Acceptance of Terms</h2>
    <p>By using the Quickli mobile application and services, you agree to comply with and be bound by these Terms and Conditions.</p>
    
    <h2>2. Description of Service</h2>
    <p>Quickli is a delivery platform that connects users with local vendors for food, groceries, and other essentials through our network of riders and walkers.</p>
    
    <h2>3. User Accounts</h2>
    <p>You must create an account to use our services. You are responsible for maintaining the confidentiality of your account information.</p>
    
    <h2>4. Orders and Payments</h2>
    <p>All orders are subject to vendor availability. Payment is processed securely through our platform.</p>
    
    <h2>5. Delivery Services</h2>
    <p>Delivery times are estimates and may vary based on location, weather, and vendor preparation time.</p>
    
    <h2>6. User Conduct</h2>
    <p>Users agree to use the service in compliance with all applicable laws and regulations.</p>
    
    <h2>7. Privacy</h2>
    <p>Your privacy is important to us. Please review our Privacy Policy for details on how we collect and use your information.</p>
    
    <h2>8. Limitation of Liability</h2>
    <p>Quickli shall not be liable for any indirect, incidental, or consequential damages arising from the use of our services.</p>
    
    <h2>9. Changes to Terms</h2>
    <p>We reserve the right to modify these terms at any time. Continued use of the service constitutes acceptance of updated terms.</p>
    
    <h2>10. Contact Information</h2>
    <p>For questions about these terms, please contact us through the app or visit our website.</p>
</body>
</html>
    ''';
  }

  String _getPrivacyContent() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Privacy Policy - Quickli</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            margin: 0;
            padding: 20px;
            color: #333;
            background-color: #fff;
        }
        h1 { color: #7679EC; margin-bottom: 10px; }
        h2 { color: #5A5ED8; margin-top: 30px; }
        h3 { color: #666; }
        p { margin-bottom: 15px; }
        .last-updated { color: #888; font-size: 14px; }
        ul { padding-left: 20px; }
        li { margin-bottom: 8px; }
    </style>
</head>
<body>
    <h1>Privacy Policy</h1>
    <p class="last-updated">Last updated: December 2024</p>
    
    <h2>1. Information We Collect</h2>
    <p>We collect information you provide directly to us, such as:</p>
    <ul>
        <li>Personal information (name, email, phone number)</li>
        <li>Location data for delivery services</li>
        <li>Payment information (processed securely)</li>
        <li>Order history and preferences</li>
    </ul>
    
    <h2>2. How We Use Your Information</h2>
    <p>We use your information to:</p>
    <ul>
        <li>Process and fulfill your orders</li>
        <li>Provide customer support</li>
        <li>Improve our services</li>
        <li>Send important updates about your orders</li>
        <li>Personalize your experience</li>
    </ul>
    
    <h2>3. Information Sharing</h2>
    <p>We may share your information with:</p>
    <ul>
        <li>Vendors to fulfill your orders</li>
        <li>Delivery partners for order delivery</li>
        <li>Service providers who assist our operations</li>
        <li>Legal authorities when required by law</li>
    </ul>
    
    <h2>4. Data Security</h2>
    <p>We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction.</p>
    
    <h2>5. Location Data</h2>
    <p>We collect location data to provide accurate delivery services. You can control location sharing through your device settings.</p>
    
    <h2>6. Cookies and Tracking</h2>
    <p>We use cookies and similar technologies to improve your experience and analyze usage patterns.</p>
    
    <h2>7. Your Rights</h2>
    <p>You have the right to:</p>
    <ul>
        <li>Access your personal information</li>
        <li>Update or correct your information</li>
        <li>Delete your account</li>
        <li>Opt out of marketing communications</li>
    </ul>
    
    <h2>8. Data Retention</h2>
    <p>We retain your information for as long as necessary to provide services and comply with legal obligations.</p>
    
    <h2>9. Children's Privacy</h2>
    <p>Our services are not intended for children under 13. We do not knowingly collect personal information from children under 13.</p>
    
    <h2>10. Contact Us</h2>
    <p>If you have questions about this Privacy Policy, please contact us through the app or visit our website.</p>
</body>
</html>
    ''';
  }

  String _getRefundContent() {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Refund Policy - Quickli</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            margin: 0;
            padding: 20px;
            color: #333;
            background-color: #fff;
        }
        h1 { color: #7679EC; margin-bottom: 10px; }
        h2 { color: #5A5ED8; margin-top: 30px; }
        h3 { color: #666; }
        p { margin-bottom: 15px; }
        .last-updated { color: #888; font-size: 14px; }
        ul { padding-left: 20px; }
        li { margin-bottom: 8px; }
    </style>
</head>
<body>
    <h1>Refund Policy</h1>
    <p class="last-updated">Last updated: December 2024</p>
    
    <h2>1. Refund Eligibility</h2>
    <p>You may be eligible for a refund in the following circumstances:</p>
    <ul>
        <li>Order not delivered within the estimated time frame</li>
        <li>Items missing from your order</li>
        <li>Incorrect items delivered</li>
        <li>Quality issues with food or products</li>
        <li>Order cancelled by vendor or delivery partner</li>
    </ul>
    
    <h2>2. Refund Process</h2>
    <p>To request a refund:</p>
    <ul>
        <li>Contact customer support through the app</li>
        <li>Provide order details and reason for refund</li>
        <li>Our team will review your request within 24 hours</li>
        <li>Approved refunds are processed within 3-5 business days</li>
    </ul>
    
    <h2>3. Refund Methods</h2>
    <p>Refunds will be processed using the original payment method:</p>
    <ul>
        <li>Credit/Debit cards: 3-5 business days</li>
        <li>Digital wallets: 1-3 business days</li>
        <li>Bank transfers: 5-7 business days</li>
    </ul>
    
    <h2>4. Partial Refunds</h2>
    <p>In cases where only part of your order is affected, we may issue partial refunds for the affected items plus applicable taxes and fees.</p>
    
    <h2>5. Delivery Fee Refunds</h2>
    <p>Delivery fees may be refunded if:</p>
    <ul>
        <li>Order is not delivered</li>
        <li>Significant delay caused by our delivery partner</li>
        <li>Order is cancelled due to vendor unavailability</li>
    </ul>
    
    <h2>6. Non-Refundable Items</h2>
    <p>The following are generally not eligible for refunds:</p>
    <ul>
        <li>Custom or personalized orders</li>
        <li>Perishable items delivered in good condition</li>
        <li>Orders cancelled after preparation has begun</li>
    </ul>
    
    <h2>7. Quality Guarantee</h2>
    <p>We stand behind the quality of items from our vendor partners. If you receive items that don't meet quality standards, we will work to make it right.</p>
    
    <h2>8. Cancellation Policy</h2>
    <p>Orders can be cancelled for a full refund before the vendor begins preparation. Once preparation starts, cancellation may result in partial charges.</p>
    
    <h2>9. Disputes</h2>
    <p>If you're not satisfied with our refund decision, you can escalate the matter to our management team for review.</p>
    
    <h2>10. Contact Information</h2>
    <p>For refund requests or questions about this policy, please contact our customer support team through the app.</p>
</body>
</html>
    ''';
  }
}

// ── Policy row ─────────────────────────────────────────────────────────────────
class _PolicyRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLast;

  const _PolicyRow({
    required this.label,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            customText(
              text: label,
              fontSize: 15.sp,
              fontWeight: FontWeight.w400,
              textColor: Colors.black87,
            ),
            Icon(
              Icons.keyboard_arrow_right_rounded,
              color: Colors.grey.shade500,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}
