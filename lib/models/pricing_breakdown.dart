class PricingBreakdown {
  const PricingBreakdown({
    required this.packagePrice,
    required this.additionalCharges,
    required this.discount,
    required this.total,
    this.couponCode,
    this.couponDescription,
  });

  final int packagePrice;
  final int additionalCharges;
  final int discount;
  final int total;
  final String? couponCode;
  final String? couponDescription;
}
