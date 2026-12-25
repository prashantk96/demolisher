class IapProduct {
  const IapProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.fallbackPrice,
    required this.nonConsumable,
  });

  final String id;
  final String title;
  final String description;
  final String fallbackPrice;
  final bool nonConsumable;
}

/// Store SKU catalog. Configure matching SKUs in Google Play Console and App Store Connect.
class IapConfig {
  IapConfig._();

  static const String removeAdsId = 'demolition_remove_ads';
  static const String starterPackId = 'demolition_starter_pack';
  static const String skinsPackId = 'demolition_obsidian_skins';
  static const String sandboxPackId = 'demolition_sandbox_worlds';
  static const String campaignExpansionId = 'demolition_mega_expansion';

  static const List<IapProduct> products = [
    IapProduct(
      id: removeAdsId,
      title: 'Remove Interstitial Ads',
      description: 'Play uninterrupted forever (optional rewarded ads stay available).',
      fallbackPrice: '\$2.99',
      nonConsumable: true,
    ),
    IapProduct(
      id: starterPackId,
      title: 'Contractor Starter Pack',
      description: '+2,500 Cash & +40 Tokens to jumpstart your fleet.',
      fallbackPrice: '\$1.99',
      nonConsumable: false,
    ),
    IapProduct(
      id: skinsPackId,
      title: 'Stealth Steel Skin Pack',
      description: 'Cosmetic matte black & brushed titanium paint jobs.',
      fallbackPrice: '\$3.99',
      nonConsumable: true,
    ),
    IapProduct(
      id: sandboxPackId,
      title: 'Extra Sandbox Arenas',
      description: 'Unlock Quarry & Harbour sandbox test yards.',
      fallbackPrice: '\$4.99',
      nonConsumable: true,
    ),
    IapProduct(
      id: campaignExpansionId,
      title: 'Mega Campaign Expansion',
      description: 'Bonus contracts and cosmetic garage hangar upgrades.',
      fallbackPrice: '\$5.99',
      nonConsumable: true,
    ),
  ];

  static Set<String> get productIds => products.map((p) => p.id).toSet();
}
