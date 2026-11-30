# Analyses

Code to reproduce the analyses, tables and figures of the paper. All scripts
are run from the project root (open `AutoPhen.Rproj`). The real tracks are not
in the repository (folder `data/`, see the Data availability statement of the
paper); the simulated tracks are created by `simulations/01_simulate_tracks.R`.

| Folder / script | What it does | Output |
|---|---|---|
| `prepare_full_dataset.R` | Joins and cleans the GLS positions of all species into the two input files of the workflow | `data/All_positions.csv`, `data/All_metadata.csv` |
| `prepare_PUFYEL_positions.R` | Positions of the yelkouan shearwater tracks from their twilight files (used by `prepare_full_dataset.R`) | `data/PUFYEL/` |
| `prepare_GPS_example.R` | Example GPS track (to show that the workflow works with other devices) | `input/` |
| `../simulations/` | Simulated tracks with known dates: simulation, workflow, evaluation and figures (see its scripts 01-04) | `output/simulations/` |
| `sensitivity/` | Sensitivity of the results to the parameters of the workflow (see its README) | `output/sensitivity/` |
| `baselines/` | Comparison with other methods: segclust2d with a simple rule, migrateR and a hidden Markov model (see its README) | `output/baselines/` |
| `figure1_colony_distance.R` | Panel of the distance to the colony of Figure 1 | `figures/` |
| `figure2_simulated_examples.R` | Figure 2: examples of simulated tracks | `figures/` |
| `figure3_examples.R` | Figure 3: one example track of each species | `figures/` |

The final figures of the paper are saved in `figures/` (see its README).
