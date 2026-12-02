import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Consent facade around Google's User Messaging Platform (UMP).
///
/// Policy: no ad may be requested before [gatherConsent] has completed and
/// [canRequestAds] returns true. [StudioBootstrap] enforces this order.
abstract class ConsentService {
  /// Requests the latest consent info and shows the consent form if required.
  Future<void> gatherConsent();

  /// Whether ads may be requested under the user's current consent state.
  Future<bool> canRequestAds();

  /// Whether a "Privacy options" entry point must be shown in Settings.
  Future<bool> isPrivacyOptionsRequired();

  /// Shows the privacy options form so the user can change their choice.
  Future<void> showPrivacyOptions();
}

class UmpConsentService implements ConsentService {
  const UmpConsentService();

  @override
  Future<void> gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
          if (error != null) {
            debugPrint('Consent form error: ${error.message}');
          }
          if (!done.isCompleted) done.complete();
        });
      },
      (FormError error) {
        // On failure we fall through. canRequestAds() reflects any consent
        // gathered previously, so ads stay off if consent is unknown.
        debugPrint('Consent info update failed: ${error.message}');
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future;
  }

  @override
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  @override
  Future<bool> isPrivacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((FormError? error) {
      if (error != null) debugPrint('Privacy options error: ${error.message}');
    });
  }
}
