# Instructions for Claude in this project

This project is a participant's copy of the template for the workshop "Reproducible research with R and AI". It analyses one dataset, from raw data to a manuscript draft, and is run with one command: `source("analysis/run.R")`. The participant reads and commits every change you make, so keep each change small and explain it.

## Structure

| Path | What it holds |
| --- | --- |
| `data-raw/` | The raw data, written only by the download step, which creates the folder when it is missing. Never edited by hand; git ignores its contents. |
| `R/` | The functions, one step of the analysis each. |
| `tests/testthat/` | The tests of the functions. |
| `analysis/run.R` | The one script that runs everything, in order. |
| `outputs/` | Figures and tables. They can be deleted and regenerated at any time. |
| `manuscript/` | The Quarto manuscript draft, rendered to HTML and Word. It reads `outputs/` and does not rerun the analysis. |
| `explore/` | The local LLM exploration. `run.R` does not depend on it. |
| `DESCRIPTION` | The packages the project needs. |

Everything in `outputs/` and in the manuscript draft comes from `data-raw/` and the code.

## Conventions

- Functions go in `R/`, each documented with a roxygen comment. The project is loaded with `devtools::load_all()`.
- Function names, arguments, and outputs follow the exercise sheets. Do not rename them.
- Paths are relative to the project root. No absolute paths, no `setwd()`.
- Values such as thresholds or a bounding box are function arguments, not constants inside a function.
- Numbers in the manuscript are computed inline from `outputs/`, never typed.
- References come from a DOI or a tool, never from memory.
- Ask before adding a package, and add it to `DESCRIPTION`.
- Change only what the request asks for.

## Rules

1. Commit only code you have read and understood. The AI's explanation of its own code is not a review: check the change against the checklist.
2. Raw data stays as downloaded: code reads it but never changes it.
3. Commit each change on its own, with a message saying what changed and why.
4. Never give confidential or sensitive data (personal data, locations of threatened species) to a hosted model such as Claude or ChatGPT.
5. Disclose AI use in the manuscript and in each commit made with AI.

## Review checklist

Check every change against this list, and say what you checked.

| Check | Example | How to check |
| --- | --- | --- |
| Paths | `read.csv("/Users/.../gbif.csv")`, `setwd()` | Look for paths starting with `/`, `~` or `C:`, and for `setwd()` |
| Rows lost or added without warning | `filter(year > 2000)` drops missing years; `inner_join()` drops unmatched species; `drop_na()`; a join on a non-unique key duplicates rows | Count rows before and after each step |
| Hard-coded values | Bounding box or threshold inside a function; a count typed in the text | Look for numbers inside functions and in the manuscript text |
| Invented functions or arguments | A function that does not exist in the package; a misnamed argument silently ignored | Run it; read `?function` |
| Packages | A package that does not exist or is not the one meant; a GitHub package not updated in years; a new package missing from `DESCRIPTION` | Look it up on CRAN or GitHub: it exists, it is the one meant, it is maintained; it is in `DESCRIPTION` |
| Scope | Asked to fix the figure, it also rewrote cleaning, edited raw data, or added an unlisted package | Read the whole diff |
