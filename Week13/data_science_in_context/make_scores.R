# Rebuilds scores.csv, the small file the slides read.
# It runs the Project 4 pipeline (../spam_classification.qmd): downloads the
# SpamAssassin archives, trains the lasso filter, then saves one row per email
# with the model's spam score and a few input features.
# Run from this folder: Rscript make_scores.R   (takes a few minutes)

pipeline <- tempfile(fileext = ".R")
knitr::purl("../spam_classification.qmd", output = pipeline, documentation = 0, quiet = TRUE)
source(pipeline)

keep <- function(df, set, score) {
  df |> transmute(set, label, source = folder, score,
                  cap_share = round(cap_share, 4), n_urls, n_exclaim, is_html)
}
scores <- bind_rows(
  keep(train, "training",         NA_real_),
  keep(test,  "held-out test",    lasso_predict(X_test, test)),
  keep(later, "later collection", lasso_predict(X_later, later))
) |> mutate(score = round(score, 5))

write_csv(scores, "scores.csv")
count(scores, set, label)
