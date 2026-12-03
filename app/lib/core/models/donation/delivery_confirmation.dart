class DeliveryConfirmation {
  final String donationId;
  final String codeHash;
  final DateTime expiresAt;
  final int failedAttempts;
  final DateTime createdAt;

  DeliveryConfirmation({
    required this.donationId,
    required this.codeHash,
    required this.expiresAt,
    required this.failedAttempts,
    required this.createdAt,
  });
}
