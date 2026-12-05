# Build checklist

Use this when work changes UI. Paths are relative to the harness root (see
`../SKILL.md`). Each line names its rule source; read the section for the values.

- [ ] Style themed UI with colour roles, never raw colours; the allowlist exceptions (artwork, print output, colours that carry data meaning) stay as they are (theme-standard, Colour Roles).
- [ ] Use tokens only, no one-off values (theme-standard, Token Taxonomy and Token-Only Styling).
- [ ] Meet the contrast floors in light and dark mode (theme-standard, Colour Roles).
- [ ] Keep filled-button labels readable on hover and active (theme-standard, Colour Roles).
- [ ] Keep text at or above the typography floor (theme-standard, Typography Floor).
- [ ] Meet the touch target sizes (theme-standard, Responsive and Mobile Token Layer).
- [ ] Build the states the view needs: loading, empty, error (design-standard, Rules and Often missed).
- [ ] Follow the platform baseline for the surface (design-standard, Baseline).
- [ ] For web apps, build new components on the component stack (theme-standard, Component Stack).
- [ ] Respect reduced motion (theme-standard, Motion Token Layer).
- [ ] Native iOS and Android screens follow the native standard (mobile/native-app-standard.md).
- [ ] Skip a design-standard or theme-standard rule only where the product `DESIGN.md` records the deviation with a reason; never skip a native app standard failure class.
- [ ] Run the product's contrast test and axe pass when they exist (design-standard, Automated accessibility checks).
