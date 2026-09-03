enum FicaTier {
  tier1Basic, // Registered with phone number
  tier2Verified, // SA Smart ID / Passport verified
  tier3Full, // Proof of Address + Income verified (Highest limits)
}

class UserProfile {
  final String id;
  String fullName;
  String phoneNumber;
  String saIdNumber;
  String email;
  FicaTier ficaTier;
  int baseCreditScore;
  double walletBalance;
  DateTime memberSince;
  DateTime lastScoreUpdate;
  int consecutivePurchaseMonths;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.saIdNumber,
    required this.email,
    this.ficaTier = FicaTier.tier2Verified,
    this.baseCreditScore = 680,
    this.walletBalance = 1450.00,
    required this.memberSince,
    required this.lastScoreUpdate,
    this.consecutivePurchaseMonths = 0,
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.isNotEmpty && parts[0].isNotEmpty ? parts[0][0].toUpperCase() : 'U';
  }

  String get firstName => fullName.split(' ').first;

  String get ficaTierLabel {
    switch (ficaTier) {
      case FicaTier.tier1Basic:
        return 'FICA Tier 1 (Basic)';
      case FicaTier.tier2Verified:
        return 'FICA Tier 2 (ID Verified)';
      case FicaTier.tier3Full:
        return 'FICA Tier 3 (Full Compliance)';
    }
  }
}
