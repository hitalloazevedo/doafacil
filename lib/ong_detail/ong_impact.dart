/// Monthly transparency numbers shown on the ONG detail page.
///
/// There is no donations backend yet, so the page uses [placeholder] until
/// real aggregates are available.
class OngImpact {
  const OngImpact({required this.monthlyDonationCount});

  static const placeholder = OngImpact(monthlyDonationCount: 120);

  final int monthlyDonationCount;
}
