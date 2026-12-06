# TidyVerse EXTEND: Anastasiia G's tourism vignette

Extension of a classmate's vignette in [acatlin/FALL2026TIDYVERSE](https://github.com/acatlin/FALL2026TIDYVERSE)
([PR #45](https://github.com/acatlin/FALL2026TIDYVERSE/pull/45)).

The original compares international tourist arrivals in ten countries in 2019 and 2024. The
extension adds an annotated section showing the full 2019–2024 recovery path:

- `count()` to check every country has all six years
- `group_by()` + `mutate()` to index each country to 2019 = 100
- `geom_line()` + `facet_wrap()` for one recovery chart per country
- `slice_min(by = )` to find each country's lowest year and the year it recovered
- `left_join()` with `if_else()` / `is.na()` to keep countries that have not recovered

Only 4 of the 10 countries were back to their 2019 level by 2024. Portugal is the only one above
it in 2022, which the extension flags as worth checking against the source data.

| File | What it is |
| --- | --- |
| `original_anastasiia_g_tourism.qmd` | The vignette before my changes |
| `anastasiia_g_tourism.qmd` | The extended vignette (as submitted in the PR) |
| `anastasiia_g_tourism.html` | Rendered extended vignette |
