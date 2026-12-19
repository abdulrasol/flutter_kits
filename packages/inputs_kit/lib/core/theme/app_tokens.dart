import 'package:flutter/widgets.dart';

/// Spacing scale, in logical pixels. Use for padding, margins and gaps
/// instead of literal numbers. Off-scale values round to the nearest step
/// (6 → [xs] or [sm], 10 → [sm] or [md], 14 → [md] or [lg]).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Page gutter: tighter on phones, roomier on desktop.
  static const double pageMobile = 16;
  static const double pageDesktop = 32;
}

/// Fixed gaps for use between children of a `Row` or `Column`.
abstract final class AppGap {
  static const h4 = SizedBox(height: AppSpacing.xs);
  static const h8 = SizedBox(height: AppSpacing.sm);
  static const h12 = SizedBox(height: AppSpacing.md);
  static const h16 = SizedBox(height: AppSpacing.lg);
  static const h24 = SizedBox(height: AppSpacing.xxl);
  static const h32 = SizedBox(height: AppSpacing.xxxl);

  static const w4 = SizedBox(width: AppSpacing.xs);
  static const w8 = SizedBox(width: AppSpacing.sm);
  static const w12 = SizedBox(width: AppSpacing.md);
  static const w16 = SizedBox(width: AppSpacing.lg);
  static const w24 = SizedBox(width: AppSpacing.xxl);
}

/// Corner radii. [xs] for bars and markers, [sm] for inputs and small tiles, [md] for cards, [lg] for
/// panels, [xl] for surface cards and sheets, [xxl] for dialogs, [pill] for
/// buttons, chips and toggles.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xxlAll = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Font sizes for the few places that build a `TextStyle` by hand (dense
/// calendar cells, badges). Everywhere else, take a style from
/// `Theme.of(context).textTheme`.
abstract final class AppFontSize {
  static const double micro = 9;
  static const double tiny = 10;
  static const double caption = 11;
  static const double small = 12;
  static const double dense = 13;
  static const double body = 14;
  static const double bodyLarge = 16;
  static const double title = 20;
}

/// Animation durations.
abstract final class AppDuration {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 400);
}

/// Shared control heights, matching common buttons and fields.
abstract final class AppSize {
  static const double buttonHeight = 42;
  static const double fieldHeight = 46;
  static const double iconSm = 18;
  static const double iconMd = 22;
}
