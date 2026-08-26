enum TextPages {
  privacyPolicy,
  regulation,
  termsAndConditions,
  presidentMessage,
}

extension TextPagesExtension on TextPages {
  int get id {
    switch (this) {
      case TextPages.privacyPolicy:
        return 1;
      case TextPages.regulation:
        return 2;
      case TextPages.termsAndConditions:
        return 3;
      case TextPages.presidentMessage:
        return 4;
    }
  }
}
