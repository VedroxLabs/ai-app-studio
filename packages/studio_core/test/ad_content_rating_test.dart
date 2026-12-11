import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/studio_core.dart';

void main() {
  test('default max ad content rating stays PG', () {
    expect(GoogleAdsService().maxAdContentRating, AdContentRating.pg);
    expect(GoogleAdsService().requestConfiguration.maxAdContentRating, 'PG');
  });

  test('apps can request G', () {
    final ads = GoogleAdsService(maxAdContentRating: AdContentRating.g);
    expect(ads.requestConfiguration.maxAdContentRating, 'G');
  });

  test('StudioServices.production passes the rating through', () {
    final pg = StudioServices.production(privacyPolicyUrl: 'https://e.x/p');
    final g = StudioServices.production(
      privacyPolicyUrl: 'https://e.x/p',
      maxAdContentRating: AdContentRating.g,
    );
    expect((pg.ads as GoogleAdsService).maxAdContentRating, AdContentRating.pg);
    expect((g.ads as GoogleAdsService).maxAdContentRating, AdContentRating.g);
  });

  test('SDK values match Google Mobile Ads constants', () {
    expect(AdContentRating.values.map((r) => r.sdkValue), [
      'G',
      'PG',
      'T',
      'MA',
    ]);
  });
}
