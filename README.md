# Head Shake as a Marker of Sentential Negation in Spoken Russian

This repository contains the experimental materials: video stimuli, anonymized data, and analysis scripts for the paper **Dobrynina, Anastasia (2026).** *Head Shake as a Marker of Sentential Negation in Spoken Russian.* HSE University.

## Overview

In this study, we investigate whether the head shake (HS) in spoken Russian can function as an optional exponent of sentential negation, rather than being restricted to affective or response uses. Using a video acceptability judgment experiment (PCIbex, 7-point scale), we test neutral polar questions with inner negation and matched positive counterparts, manipulating the prosodic alignment of HS (prosodic word $\omega$ vs. phonological phrase $\varphi$).

## Repository Structure

```text
headshake-as-negation-in-russian/
├── stimuli/
│   ├── stimuli_contexts_and_sentences.csv       # Full list of 12 target and 12 filler item sets (Russian + glosses/translations)
│   └── latin_square_lists.csv                   # Distribution of the 96 videos across 4 experimental lists (V1–V4)
├── video/
│   └── V1/ ... V4/                              # All 96 video stimuli grouped by list (named <list>_<stimulus_id>.mp4)
├── data/
│   ├── raw_pcibex_anonymized.csv                # Anonymized raw PCIbex log (N = 27 recruited; emails, comments, IP hashes, and User-Agent removed)
│   └── prepared_trials.csv                      # Screened trial-level ratings and reading times used for modeling (N = 26 retained; 624 trials)
├── analysis/
│   ├── data_preparation.ipynb                   # PCIbex parsing, participant screening, descriptive statistics, and plots (Python)
│   └── analysis.R                               # CLMM modeling (ordinal) and planned pairwise contrasts (emmeans)
├── figures/
│   ├── rating_distribution.png                  # Overall distribution of acceptability ratings
│   └── ratings_by_polarity_and_condition.png    # Mean acceptability ratings (95% CI) by polarity and condition
└── README.md
```

## Experimental Design Summary

* **Target stimuli (48 unique videos):** 12 lexicalizations based on Russian aspectual verb pairs, crossed in a $2 \times 2$ design:
  * **Polarity:** Negative (`neg`) vs. Positive (`pos`)
  * **HS Scope:** Prosodic word (`word`, $\omega$) vs. Phonological phrase (`phrase`, $\varphi$)
* **Filler stimuli (48 unique videos):** 12 separate situational contexts reusing the same 12 verb pairs, produced without HS or other co-speech gestures, crossed in a $2 \times 2$ design:
  * **Polarity:** Negative vs. Positive
  * **Grammaticality:** Grammatical (`filler_ok`) vs. Ungrammatical (`filler_bad`)
* **Distribution:** The 96 stimuli were distributed across 4 lists (V1–V4) using a Latin-square design applied independently to targets and fillers. Each participant completed one list (24 trials: 12 targets + 12 fillers) in a randomized order, seeing each target and filler lexicalization exactly once.

## Data and Analysis

The dataset (`data/prepared_trials.csv`) contains 624 observations from 26 native Russian speakers (after excluding 1 participant based on z-score screening criteria). In `data/raw_pcibex_anonymized.csv` and `data/prepared_trials.csv`, the `video_name` column preserves the original PCIbex filenames (e.g., `V3_V1-0001.mp4`), whereas the files in `video/` are renamed to `<list>_<stimulus_id>.mp4` (e.g., `V3_T01_pos_word.mp4`), where items `0001`–`0012` correspond to `T01`–`T12` and `0013`–`0024` correspond to `F01`–`F12`.

Data preprocessing, screening, descriptive statistics, and plots are reproduced in Python via `analysis/data_preparation.ipynb`. Statistical analysis was conducted in **R** using Cumulative Link Mixed Models (CLMM):
* `ordinal` (Christensen, 2023) — for fitting CLMMs with crossed random intercepts for participants and items.
* `emmeans` (Lenth, 2025) — for post-hoc pairwise comparisons.

To reproduce the statistical analysis, open `analysis/analysis.R` in R/RStudio and run the script from the repository root directory.

## How to Cite

If you use the materials, data, or code from this repository, please cite:

```bibtex
@unpublished{dobrynina2026headshake,
  author = {Dobrynina, Anastasia},
  title  = {Head Shake as a Marker of Sentential Negation in Spoken Russian},
  year   = {2026},
  note   = {Manuscript, HSE University}
}
```

## Contact

For questions or comments, please contact Anastasia Dobrynina at **aidobrynina12@gmail.com**.
