export class UiStyle {
  static readonly controlHeight: number = 48;
  static readonly fieldHeight: number = 56;
  static readonly cardRadius: number = 24;
  static readonly pageInset: number = 16;
  static readonly wideInset: number = 32;
  static readonly wideBreakpoint: number = 840;
  static readonly cardElevation: ShadowStyle = ShadowStyle.OUTER_DEFAULT_XS;
  static readonly drawerElevation: ShadowStyle = ShadowStyle.OUTER_DEFAULT_MD;
  static pageTransition(): TransitionEffect {
    return TransitionEffect.OPACITY.animation({ duration: 160, curve: Curve.EaseOut });
  }
}
