# DATA 607 — Project 4: Document Classification

A spam filter trained on the [Apache SpamAssassin public corpus](https://spamassassin.apache.org/old/publiccorpus/),
tested on held-out emails and on a later collection of emails it has never seen.

## Approach

- **Data:** 3,192 training-period emails (easy ham, hard ham, spam) after removing duplicates, split
  80/20; a later collection of 2,704 emails as the "new documents" test.
- **Text:** subject and body only. The other headers mostly record how emails were collected
  (e.g. `List-Id` is in 55% of ham but 14% of spam), so they would leak the label.
- **Cleaning:** decode quoted-printable and base64 artefacts, drop MIME markers, strip `<style>`
  blocks and HTML, replace URLs, emails and numbers with placeholder tokens.
- **Features:** `tidytext` tokens, vocabulary from the training set only (4,159 words), plus
  capital-letter share, link count, exclamation marks and HTML flag.
- **Models:** multinomial Naive Bayes (written from scratch) and lasso logistic regression
  (`glmnet`, 5-fold CV).

## Results

| Test set | Model | Accuracy | Recall | False positive rate |
| --- | --- | --- | --- | --- |
| Held-out | Naive Bayes | 95.9% | 86.5% | 2.4% |
| Held-out | Lasso logistic | 96.7% | 86.5% | 1.5% |
| Later collection | Naive Bayes | 90.9% | 82.2% | 0.8% |
| Later collection | Lasso logistic | 89.6% | 79.1% | 0.4% |

- The lasso's false positives are all **hard ham**, legitimate commercial mail written like spam.
- Recall drops on the later collection because newer spam covers topics absent from the training
  spam. Adding half of the later emails to training raises the lasso's recall on the other half
  from 79.1% to 94.2%.

## Files

| File | What it is |
| --- | --- |
| `spam_classification.qmd` | The analysis (Quarto) |
| `spam_classification.html` | Rendered output |

The corpus is downloaded from Apache when the report renders, so no data files are stored here.

## Reproduce

Requires R with `tidyverse`, `tidytext`, `glmnet`, `Matrix`, and Quarto.

```bash
quarto render spam_classification.qmd
```

## Links

- RPubs: https://rpubs.com/benadam0/spam-classification
- GitHub: https://github.com/AnissSahraoui/DATA607/tree/main/Week13

## TidyVerse EXTEND

See [`tidyverse_extend/`](tidyverse_extend/): an extension of Anastasiia G's international tourism
vignette, submitted as [PR #45](https://github.com/acatlin/FALL2026TIDYVERSE/pull/45).

## Data Science in Context

See [`data_science_in_context/`](data_science_in_context/): a presentation on model drift, with an R
example that measures drift in the Project 4 spam filter.
Slides: https://rpubs.com/benadam0/model-drift
