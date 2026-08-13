# Gen1Recomp mod-index submission draft

This folder follows the current `gen1recomp-mod-index` shape, but it remains
**not submission-ready** until the matching v0.1.1 release is public and the
remaining release checks below are complete.

Before submitting:

1. Publish and review the dedicated public source repository and v0.1.1
   installable release ZIP.
2. Add the release's exact `downloadURL` to `meta.json`.
3. Re-run strict validation, lint, unit/integration tests, clean-room package
   inspection, and the outstanding manual test matrix.
4. Update `TEST-REPORT.md`, remove draft-only warnings from `description.md`,
   and obtain final human approval for the exact release hash.
5. Recheck the live index for an ID collision immediately before opening the
   index pull request.

For submission, copy `meta.json` and `description.md` into
`mods/<Author>@oak_spare_starter/` in a current checkout of the official index.
