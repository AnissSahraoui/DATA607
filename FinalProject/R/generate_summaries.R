# Generates the LLM summaries used in the final project.
#
# Each trial's fact sheet (data/fact_sheets.csv, written by the report) is sent
# to three open-weight models running locally through Ollama's REST API
# (https://ollama.com). Settings are fixed (temperature 0, seed 607) so the
# run can be repeated. Results are appended to data/summaries.csv, and trials
# already summarized are skipped, so the script can be stopped and restarted.
#
# Setup: install Ollama, then
#   ollama pull llama3.1:8b
#   ollama pull mistral:7b
#   ollama pull gemma2:9b
# Run from the FinalProject folder:  Rscript R/generate_summaries.R

library(tidyverse)
library(httr2)

models <- c("llama3.1:8b", "mistral:7b", "gemma2:9b")
out_file <- "data/summaries.csv"

prompt_template <- paste(
  "Below are the registered results of a clinical trial.",
  "Write a plain-language summary of the results for patients and the public,",
  "in one paragraph of about 150 words.",
  "Report the main benefit result and the main harms (side effects), with the numbers for each group.",
  "Use only the information below.",
  "",
  "%s",
  sep = "\n"
)

summarize <- function(model, fact_sheet) {
  resp <- request("http://localhost:11434/api/generate") |>
    req_body_json(list(
      model = model,
      prompt = sprintf(prompt_template, fact_sheet),
      stream = FALSE,
      options = list(temperature = 0, seed = 607, num_ctx = 8192, num_predict = 600)
    )) |>
    req_timeout(600) |>
    req_retry(max_tries = 3) |>
    req_perform() |>
    resp_body_json()
  tibble(summary = str_trim(resp$response),
         prompt_tokens = resp$prompt_eval_count %||% NA_integer_,
         output_tokens = resp$eval_count %||% NA_integer_,
         seconds = (resp$total_duration %||% NA_real_) / 1e9)
}

sheets <- read_csv("data/fact_sheets.csv", show_col_types = FALSE)
done <- if (file.exists(out_file)) read_csv(out_file, show_col_types = FALSE) else
  tibble(nct_id = character(), model = character())

installed <- request("http://localhost:11434/api/tags") |> req_perform() |>
  resp_body_json() |> pluck("models") |> map_chr("name")
missing <- setdiff(models, installed)
if (length(missing)) message("Not installed yet, skipped: ", paste(missing, collapse = ", "))

todo <- crossing(model = intersect(models, installed), nct_id = sheets$nct_id) |>
  anti_join(done, by = c("model", "nct_id")) |>
  left_join(sheets, by = "nct_id")

message(nrow(todo), " summaries to generate")
for (i in seq_len(nrow(todo))) {
  row <- todo[i, ]
  res <- summarize(row$model, row$fact_sheet) |>
    mutate(nct_id = row$nct_id, model = row$model, generated = format(Sys.time(), "%Y-%m-%d"), .before = 1)
  write_csv(res, out_file, append = file.exists(out_file))
  message(i, "/", nrow(todo), "  ", row$model, "  ", row$nct_id, "  ", round(res$seconds, 1), "s")
}
