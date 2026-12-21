# ==============================================================================
# Statistical Analysis: Head Shake as a Marker of Sentential Negation in Russian
# Author: Anastasiia Dobrynina (HSE University)
# ==============================================================================
# Reproduces the Cumulative Link Mixed Model (CLMM) and Tukey-adjusted pairwise
# comparisons reported in Section 3.2 of the paper.
# ==============================================================================

library(tidyverse)
library(ordinal)
library(emmeans)

# ------------------------------------------------------------------------------
# 1. Load data (local repository path with fallback to GitHub)
# ------------------------------------------------------------------------------

github_url <- paste0(
  "https://raw.githubusercontent.com/AnastasiaDobrynina/",
  "headshake-as-negation-in-russian/main/data/prepared_trials.csv"
)

local_paths <- c(
  "data/prepared_trials.csv",
  "../data/prepared_trials.csv",
  "prepared_trials.csv"
)

existing_local <- local_paths[file.exists(local_paths)]
data_source <- if (length(existing_local) > 0) existing_local[1] else github_url

df <- read.csv(data_source, stringsAsFactors = FALSE)

# ------------------------------------------------------------------------------
# 2. Prepare variables
# ------------------------------------------------------------------------------

df <- df %>%
  mutate(
    condition = case_when(
      item_type == "filler" & grammaticality == "ok"      ~ "filler_ok",
      item_type == "filler" & grammaticality == "*"       ~ "filler_bad",
      polarity == "neg" & scope == "word"                 ~ "neg_word",
      polarity == "neg" & scope %in% c("group", "phrase") ~ "neg_phrase",
      polarity == "pos" & scope == "word"                 ~ "pos_word",
      polarity == "pos" & scope %in% c("group", "phrase") ~ "pos_phrase"
    ),
    condition = factor(
      condition,
      levels = c(
        "filler_bad", "filler_ok",
        "pos_word", "pos_phrase",
        "neg_word", "neg_phrase"
      )
    ),
    participant_id = factor(participant_id),
    item = factor(item),
    rating = factor(rating, levels = 1:7, ordered = TRUE)
  )

stopifnot(!any(is.na(df$condition)))

# ------------------------------------------------------------------------------
# 3. Cumulative Link Mixed Model (CLMM)
# ------------------------------------------------------------------------------
# Reference level: filler_bad (ungrammatical baseline)

model <- clmm(
  rating ~ condition + (1 | participant_id) + (1 | item),
  data = df,
  link = "logit"
)

summary(model)

# ------------------------------------------------------------------------------
# 4. Pairwise comparisons with Tukey adjustment (Section 3.2)
# ------------------------------------------------------------------------------
# reverse = TRUE aligns contrast signs with the comparisons reported in the text
# (e.g., targets vs. filler_bad, negative vs. positive, targets vs. filler_ok).

emm <- emmeans(model, ~ condition)
pairs(emm, reverse = TRUE, adjust = "tukey")

# ------------------------------------------------------------------------------
# 5. Reproducibility info
# ------------------------------------------------------------------------------

sessionInfo()
