# CLAUDE.md — matlab_gmf_functions

Reusable MATLAB functions for GMF records.

## Hard rules

- **No actual GMF data in this repo.** No GMF pulls, Excel or `.mat`
  extracts, real serials, exclusion lists, or outputs. Tests build
  synthetic records (`tests/make_synthetic_gmf_rev1.m`) and write files
  only in a temporary folder. `.gitignore` blocks `data/`, `.xlsx`, `.xls`,
  and `.mat`; don't force-add them.
- No credentials or API keys. Don't copy `api_key.mat` or the Google Maps
  key in commented `plot_google_map` lines from `GMF_Functions`.
- Keep functions generic. Analysis-specific selection and rules stay with
  the analysis that uses them, not here.
- **Don't mention private repos** by name, link, or file path in code,
  comments, docs, or commit messages (Nick, December 14, 2026).

## MATLAB rules

- **Maps (Nick, December 18, 2026: "Don't use plot google map any more. Use the geo plot. Look in the bugsplat repo for how I do it"):** draw maps with `geoplot` (points and lines), `geoplot(geopolyshape(...))` (areas) or `geoscatter`, then `legend`, `geobasemap streets-light` and `saveas` or `exportgraphics`, as the public Generic_Bugsplat repo does (`plot_multi_radial_zones_reli_geoplot_rev5.m`). Never call `plot_google_map`, and never copy it or an API key into a repo.
- MATLAB R2025b. Built-in first; a custom block carries a one-line comment
  naming the built-ins considered.
- `app` is the first argument; `[]` for headless runs. Messages go through
  `gmf_log_rev1`.
- `arguments` blocks, `snake_case`, version-suffixed files (`_rev1`),
  `error()` with an identifier. Don't edit a superseded revision.
- Every function has tests in `tests/`. Run `runtests("tests")` and
  `checkcode` on changed files before each commit.

## Git

- Work on a branch, then merge finished work to `main` and push without
  asking (Nick, December 14, 2026: "Merge to main always").
