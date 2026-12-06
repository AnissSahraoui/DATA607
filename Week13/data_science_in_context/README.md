# Data Science in Context: When the Data Moves

A 6-minute presentation on **model drift**: why a model that passes its tests can get worse after
it is deployed, what that costs businesses, and how to catch it early in R.

- **Slides:** https://rpubs.com/benadam0/model-drift
- **Code:** this folder

## What it covers

1. **The problem**, using my Project 4 spam filter: it caught 86.5% of spam on held-out test
   emails but only 79.1% on a second collection from the same corpus.
2. **Three kinds of shift**: covariate shift (inputs change), label shift (the outcome mix changes),
   and concept drift (what the inputs mean changes).
3. **Business cases**: Zillow Offers (2021), models trained before the pandemic (2020), and routine
   monitoring in credit scoring, fraud and forecasting.
4. **R example**: a population stability index (PSI) written in a few lines, applied to the spam
   filter's inputs and scores. The model's score has a PSI of 0.46 on the second collection, and the
   share of emails flagged goes from 14% to 39%, so the change shows up before any labels arrive.
5. **What to do**: a monitoring checklist, and the retraining result from Project 4 (recall from
   79.1% to 94.2%).
6. **Learning path**: six resources, from an introductory post to an R package for monitoring.

## Files

| File | What it is |
| --- | --- |
| `model_drift_presentation.qmd` | Slides (Quarto revealjs) with the R code |
| `model_drift_presentation.html` | Rendered slides (open in a browser) |
| `scores.csv` | One row per email: the spam filter's score and a few input features |
| `make_scores.R` | Rebuilds `scores.csv` by running the Project 4 pipeline |
| `style.css` | Small style tweaks for the slides |

## Reproduce

Requires R with `tidyverse` and `scales`, and Quarto.

```bash
quarto render model_drift_presentation.qmd
```

To rebuild `scores.csv` from scratch (downloads the SpamAssassin corpus, needs `tidytext`,
`glmnet` and `Matrix`, takes a few minutes):

```bash
Rscript make_scores.R
```
