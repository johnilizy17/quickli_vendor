class TermsSection {
  final String title;
  final String? description;
  final List<TermsSubItem> subItems;

  const TermsSection({
    required this.title,
    this.description,
    this.subItems = const [],
  });
}

class TermsSubItem {
  final String? title;
  final String? text;
  final String? extraText;
  final bool isRoman;
  final List<TermsListItem> listedItems;

  const TermsSubItem({
    this.title,
    this.text,
    this.extraText,
    this.isRoman = false,
    this.listedItems = const [],
  });
}

class TermsListItem {
  final String? title;
  final String? text;

  const TermsListItem({this.title, this.text});
}

const List<TermsSection> quickliVendorTerms = [
  TermsSection(
    title: 'About Quickli App',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'Quickli App is an innovative digital platform seeking to revolutionize hospitality and last mile delivery industry in Nigeria by connecting buyers and sellers for the purchase and sale of food, groceries and other household items online. Quickli App operates as a facilitator of transactions and provides a safe and convenient shopping experience by connecting customers with verified vendors and trusted neighborhood riders.'),
          TermsListItem(text: 'Quickli App Limited is a company registered under the laws of the Federal Republic of Nigeria.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Acceptance of Terms',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'By using the Platform, you confirm that you:'),
          TermsListItem(text: 'Are at least 18 years of age or possess legal parental/guardian consent if you are a minor.'),
          TermsListItem(text: 'Have the legal capacity to enter a binding contract under Nigerian law.'),
          TermsListItem(text: 'Agree to comply with these Terms and all applicable local, state, national, and international laws and regulations.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Account Registration And Security',
    description: 'To fully use Quickli App, you may need to register an account. You agree to:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'Provide true, accurate, current, and complete information.'),
          TermsListItem(text: 'Maintain and promptly update your profile information.'),
          TermsListItem(text: 'Keep your login credentials confidential.'),
          TermsListItem(text: 'Notify Quickli App immediately of any unauthorized use of your account.'),
          TermsListItem(text: 'Quickli App reserves the right to suspend or terminate any account suspected of fraudulent, deceptive, or unlawful activity.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Role of Quickli App',
    description: 'Quickli App is a marketplace facilitator, not the manufacturer, owner, or seller of the goods listed on the Platform (unless explicitly stated).',
    subItems: [
      TermsSubItem(
        isRoman: true,
        title: 'We:',
        listedItems: [
          TermsListItem(text: 'Provide the Platform for transactions.'),
          TermsListItem(text: 'Offer payment facilitation through secure payment gateways.'),
          TermsListItem(text: 'Provide customer support to ensure safe transactions.'),
        ],
      ),
      TermsSubItem(
        isRoman: true,
        title: 'We do not:',
        listedItems: [
          TermsListItem(text: 'Own listed products unless specified.'),
          TermsListItem(text: 'Guarantee the quality, legality, or authenticity of products listed by third-party sellers.'),
          TermsListItem(text: 'Act as a party in disputes between buyers and sellers, although we may intervene at our discretion.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'User Obligations',
    description: 'As a User, you agree:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'To use the Platform only for lawful purposes.'),
          TermsListItem(text: 'Not to upload, post, or transmit content that is harmful, threatening, defamatory, obscene, or otherwise objectionable.'),
          TermsListItem(text: 'Not to violate the intellectual property rights of Quickli App or any third party.'),
          TermsListItem(text: 'Not to engage in fraudulent transactions or payment reversals.'),
          TermsListItem(text: 'Not to interfere with the operation of Quickli App, including introducing viruses, malware, or harmful code.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Seller Terms and Responsibilities',
    description: 'If you list products as a Seller on Quickli App, you agree to:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        title: '6.1 Product Listings',
        listedItems: [
          TermsListItem(text: 'Provide accurate descriptions, images, and prices.'),
          TermsListItem(text: 'Ensure products comply with applicable Nigerian laws (e.g., SONCAP certifications for regulated goods).'),
          TermsListItem(text: 'Not list counterfeit, banned, or illegal items.'),
        ],
      ),
      TermsSubItem(
        isRoman: true,
        title: '6.2 Order Fulfilment',
        listedItems: [
          TermsListItem(text: 'Process and deliver orders within the agreed time frame.'),
          TermsListItem(text: 'Use reputable logistics providers to ensure timely delivery.'),
        ],
      ),
      TermsSubItem(
        isRoman: true,
        title: '6.3 Returns and Refunds',
        listedItems: [
          TermsListItem(text: 'Accept returns in accordance with Return Policy (Refer to Quickli App refund policy document).'),
          TermsListItem(text: 'Issue refunds promptly when required.'),
        ],
      ),
      TermsSubItem(
        isRoman: true,
        title: '6.4 Compliance',
        listedItems: [
          TermsListItem(text: 'Comply with the Federal Competition and Consumer Protection Act (FCCPA) and other relevant Nigerian regulations.'),
          TermsListItem(text: 'Pay applicable taxes and levies, including VAT where applicable.'),
          TermsListItem(text: 'Quickli App reserves the right to delist any product or suspend Seller accounts for violations of these terms.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Product Pricing and Payments',
    description: 'All prices on Quickli App are listed in Nigerian Naira (₦) unless otherwise specified.',
    subItems: [
      TermsSubItem(
        isRoman: true,
        title: '7.1 Payment Methods',
        listedItems: [
          TermsListItem(text: 'Quickli App accepts:'),
          TermsListItem(text: 'Debit and credit cards (MasterCard, Visa, Verve)'),
          TermsListItem(text: 'Bank transfers'),
          TermsListItem(text: 'USSD payments'),
        ],
      ),
      TermsSubItem(
        text: 'All transactions are processed via secure payment gateways to protect your financial data.',
      ),
      TermsSubItem(
        isRoman: true,
        title: '7.2 Order Acceptance',
        text: 'Orders are confirmed when you receive an order acknowledgment email or notification. However, Quickli App or the Seller reserves the right to cancel any order due to: stock unavailability, pricing errors, suspected fraud or abuse, or force majeure events.',
      ),
    ],
  ),
  TermsSection(
    title: 'Shipping, Delivery, and Risk of Loss',
    subItems: [
      TermsSubItem(
        isRoman: true,
        title: '8.1 Delivery',
        listedItems: [
          TermsListItem(text: 'Delivery timelines are estimates, not guarantees.'),
          TermsListItem(text: 'Logistics partners handle delivery, and delays may occur due to third-party actions or unforeseen circumstances.'),
        ],
      ),
      TermsSubItem(
        isRoman: true,
        title: '8.2 Risk Transfer',
        text: 'Risk of loss or damage to products passes to the buyer upon delivery to the specified address.',
      ),
    ],
  ),
  TermsSection(
    title: 'Refund Terms and Policy',
    description: 'At Quickli App Ltd we are committed to ensuring customer satisfaction. If you are not entirely satisfied with your purchase, we are here to help. This refund terms and policy shall guide the purchase, payment and placement of orders of products by you from Quickli App. For more information, please see our refund policy notice.',
  ),
  TermsSection(
    title: 'Intellectual Property',
    description: 'All materials on Quickli App, including logos, graphics, icons, images, software, and content, are the exclusive property of Quickli App Limited or licensed third parties.',
    subItems: [
      TermsSubItem(
        isRoman: true,
        title: 'You may not:',
        listedItems: [
          TermsListItem(text: 'Reproduce, distribute, or create derivative works without prior written consent.'),
          TermsListItem(text: 'Use Quickli App trademarks without authorization.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Warranties and Disclaimers',
    description: 'Quickli App provides the Platform on an "as is" and "as available" basis.',
    subItems: [
      TermsSubItem(
        isRoman: true,
        title: 'We do not guarantee that:',
        listedItems: [
          TermsListItem(text: 'The Platform will be error-free, uninterrupted, or secure.'),
          TermsListItem(text: 'Products purchased will meet your expectations, though we encourage Sellers to comply with high standards.'),
          TermsListItem(text: 'Quickli App disclaims all implied warranties, including merchantability, fitness for a particular purpose, and non-infringement to the fullest extent allowed by law.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Limitation of Liability',
    description: 'To the maximum extent permitted by law, Quickli App is not liable for:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'Indirect, incidental, or consequential damages.'),
          TermsListItem(text: 'Loss of profits, data, or goodwill.'),
          TermsListItem(text: 'Disputes between users, buyers, or sellers.'),
          TermsListItem(text: 'Any issues arising from third-party service providers or logistics companies.'),
          TermsListItem(text: 'Our maximum liability in any circumstance is limited to the amount paid for the specific transaction giving rise to the claim.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Indemnification',
    description: 'You agree to indemnify and hold Quickli App, its officers, directors, employees, and affiliates harmless from any claims, liabilities, damages, losses, or expenses (including legal fees) arising from:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'Your breach of these Terms.'),
          TermsListItem(text: 'Your misuse of the Platform.'),
          TermsListItem(text: 'Any violation of third-party rights.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Privacy Policy',
    description: 'Quickli App values your privacy. Our Privacy Policy explains how we collect, use, and protect your data. By using the Platform, you consent to data practices outlined in the Privacy Policy. For more information, please see our privacy policy notice.',
  ),
  TermsSection(
    title: 'Compliance with Laws',
    description: 'Quickli App operates in compliance with:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'The Nigerian Data Protection Act (NDPA)'),
          TermsListItem(text: 'The Federal Competition and Consumer Protection Act (FCCPA)'),
          TermsListItem(text: 'Applicable tax laws and regulations.'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Force Majeure',
    description: 'Quickli App is not liable for delays or failures in performance caused by events beyond reasonable control, including but not limited to:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'Natural disasters'),
          TermsListItem(text: 'War or terrorism'),
          TermsListItem(text: 'Government regulations'),
          TermsListItem(text: 'Power or internet failures'),
        ],
      ),
    ],
  ),
  TermsSection(
    title: 'Termination',
    description: 'Quickli App may terminate or suspend access to the Platform without prior notice for:',
    subItems: [
      TermsSubItem(
        isRoman: true,
        listedItems: [
          TermsListItem(text: 'Breach of these Terms'),
          TermsListItem(text: 'Fraudulent activities'),
          TermsListItem(text: 'Legal or regulatory compliance reasons'),
        ],
      ),
      TermsSubItem(
        text: 'Upon termination, your right to use the Platform ceases immediately.',
      ),
    ],
  ),
  TermsSection(
    title: 'Dispute Resolution',
    subItems: [
      TermsSubItem(
        title: '18.1 Amicable Settlement',
        text: 'Parties shall first attempt to resolve disputes amicably through negotiation.',
      ),
      TermsSubItem(
        title: '18.2 Mediation/Arbitration',
        text: 'If amicable settlement fails, disputes shall be resolved by mediation or arbitration under the Arbitration and Conciliation Act, Cap A18, Laws of the Federation of Nigeria 2004.',
      ),
      TermsSubItem(
        title: '18.3 Jurisdiction',
        text: 'These Terms are governed by the laws of the Federal Republic of Nigeria. Disputes shall be subject to the exclusive jurisdiction of the Nigerian courts.',
      ),
    ],
  ),
  TermsSection(
    title: 'Changes to Terms',
    description: 'Quickli App reserves the right to modify these Terms at any time. Updates will be posted on the Platform. Continued use constitutes acceptance of the revised Terms.',
  ),
  TermsSection(
    title: 'Contact Information',
    description: 'For questions, support, or complaints, contact:',
    subItems: [
      TermsSubItem(text: 'Quickli App Limited'),
      TermsSubItem(text: 'Email: info@quickliapp.com'),
      TermsSubItem(text: 'Website: www.quickliapp.com'),
      TermsSubItem(text: 'Phone: 09055559450'),
    ],
  ),
  TermsSection(
    title: 'Acknowledgment',
    description: 'By using Quickli App, you confirm that you have read, understood, and agree to these Terms and Conditions.',
  ),
];
