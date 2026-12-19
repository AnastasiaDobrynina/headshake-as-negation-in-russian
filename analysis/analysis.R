# ==============================================================================
# Statistical Analysis: Head Shake as a Marker of Sentential Negation in Russian
# Author: Anastasiia Dobrynina (HSE University)
# ==============================================================================
# Reproduces the Cumulative Link Mixed Model (CLMM) and planned pairwise
# contrasts reported in Section 3.2 of the paper.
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
      item_type == "filler" & grammaticality == "ok"     ~ "filler_ok",
      item_type == "filler" & grammaticality == "*"      ~ "filler_bad",
      polarity == "neg" & scope == "word"                ~ "neg_word",
      polarity == "neg" & scope %in% c("group", "phrase") ~ "neg_phrase",
      polarity == "pos" & scope == "word"                ~ "pos_word",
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
# 4. Planned pairwise contrasts (Section 3.2)
# ------------------------------------------------------------------------------
# Condition level order:
#   1 = filler_bad, 2 = filler_ok, 3 = pos_word,
#   4 = pos_phrase, 5 = neg_word,  6 = neg_phrase

emm <- emmeans(model, ~ condition)

# Baseline manipulation: grammatical vs. ungrammatical fillers
contrast(emm, method = list(
  "filler_ok vs filler_bad" = c(-1, 1, 0, 0, 0, 0)
))

# Targets vs. ungrammatical baseline
contrast(emm, method = list(
  "pos_word vs filler_bad"   = c(-1, 0, 1, 0, 0, 0),
  "pos_phrase vs filler_bad" = c(-1, 0, 0, 1, 0, 0),
  "neg_word vs filler_bad"   = c(-1, 0, 0, 0, 1, 0),
  "neg_phrase vs filler_bad" = c(-1, 0, 0, 0, 0, 1)
))

# Negative targets vs. grammatical baseline
contrast(emm, method = list(
  "neg_word vs filler_ok"   = c(0, -1, 0, 0, 1, 0),
  "neg_phrase vs filler_ok" = c(0, -1, 0, 0, 0, 1)
))

# Effect of polarity within each HS scope
contrast(emm, method = list(
  "neg_word vs pos_word"     = c(0, 0, -1, 0, 1, 0),
  "neg_phrase vs pos_phrase" = c(0, 0, 0, -1, 0, 1)
))

# Effect of HS scope within each polarity
contrast(emm, method = list(
  "neg_word vs neg_phrase" = c(0, 0, 0, 0, 1, -1),
  "pos_word vs pos_phrase" = c(0, 0, 1, -1, 0, 0)
))

# ------------------------------------------------------------------------------
# 5. Reproducibility info
# ------------------------------------------------------------------------------

sessionInfo()
