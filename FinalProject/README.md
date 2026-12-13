# DATA 607 Final Project: Do AI Summaries of Clinical Trials Get the Numbers Right?

Aniss Sahraoui

Three open-weight language models (Llama 3.1 8B, Mistral 7B, Gemma 2 9B) each wrote plain-language
summaries of the same 112 randomized two-arm trials from ClinicalTrials.gov. Every number in every
summary was checked automatically against the trial's registered results, and the checker was
validated by hand.

- **Report:** https://rpubs.com/benadam0/llm-trial-summaries
- **Slides:** https://rpubs.com/benadam0/llm-trial-summaries-slides

## Questions and findings

1. **How often is a numeric claim not supported by the registry?** 3.3% of 1,801 claims, so about one
   summary in six has at least one wrong number.
2. **Are harm claims wrong more often than benefit claims? (H2)** Yes: 4.8% vs 1.9% (p < 0.001). In a
   mixed-effects logistic regression a harm claim has about 3 times the odds of being wrong.
3. **Are most errors numbers given to the wrong arm? (H1)** No: only 5% are. The most common error (47%)
   is a count of people written as a percentage, e.g. "63% had serious adverse events" for 63 of 271.
4. **Do the models differ?** Yes. Gemma 2 made the most errors, nearly all in harm claims; errors also
   rise with trial size.

## Data sources

| Source | Type | File |
|:--|:--|:--|
| Random sample of 400 trials (from my DATA 606 proposal) | CSV | `data/trials_sample.csv` |
| ClinicalTrials.gov API v2 | Web API (JSON) | `data/cohort_studies.json.gz` (cached) |
| Ollama REST API, three local models | Web API (JSON) | `data/summaries.csv` |
| Hand-check labels | CSV | `data/hand_check.csv` |

`data/fact_sheets.csv` holds the text each model was given; the report builds it from the trial records.
`data/claims_checked.csv` holds every claim with its final label; the report writes it and the slides
read it.

## Files

| File | What it is |
|:--|:--|
| `final_project.qmd` / `.html` | The full analysis (Quarto) |
| `presentation.qmd` / `.html` | Slides (Quarto revealjs) |
| `R/generate_summaries.R` | Sends each fact sheet to the three models through Ollama |
| `data/` | All data used by the report |

## Reproduce

The report reads its data from this folder (or from GitHub if run elsewhere), so it renders without
any local setup beyond R packages: `tidyverse`, `jsonlite`, `httr2`, `scales`, `knitr`, `lme4`.

```bash
quarto render final_project.qmd
quarto render presentation.qmd
```

To download the trial records again, set `refresh <- TRUE` in the report. To regenerate the summaries,
install [Ollama](https://ollama.com), pull the three models, and run:

```bash
Rscript R/generate_summaries.R
```
