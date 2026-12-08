# Analyses

Code to reproduce the analyses, tables and figures of the paper. All scripts
are run from the project root (open `AutoPhen.Rproj`). The analyses start from the
prepared full dataset (`data/All_positions.csv`, `data/All_metadata.csv` and
the reference classification in `data/reference/`), which is not in the
repository but in Zenodo (<https://doi.org/10.5281/zenodo.24943933>; unzip it in the root of
the repository, so that the files are in `data/`); the simulated tracks are created by `simulations/01_simulate_tracks.R`.

| Folder / script | What it does | Output |
|---|---|---|
| `../simulations/` | Simulated tracks with known dates: simulation, workflow, evaluation and figures (see its scripts 01-04) | `output/simulations/` |
| `sensitivity/` | Sensitivity of the results to the parameters of the workflow (see its README) | `output/sensitivity/` |
| `baselines/` | Comparison with other methods: segclust2d with a simple rule, migrateR and a hidden Markov model (see its README) | `output/baselines/` |
| `figure1_colony_distance.R` | Panel of the distance to the colony of Figure 1 | `figures/` |
| `figure2_simulated_examples.R` | Figure 2: examples of simulated tracks | `figures/` |
| `figure4_method_comparison.R` | Figure 4: comparison with simpler methods (from `baselines/02_evaluate_baselines.R`) | `figures/` |
| `figure5_examples.R` | Figure 5: one example track of each species | `figures/` |
| `main_tables.R` | Tables 2-3 of the main text and Table S3 (simulations with GLS-like error and real tracks) | `output/tables/` |

The final figures of the paper are saved in `figures/` (see its README).
