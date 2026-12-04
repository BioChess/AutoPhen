# Simulations

Code to test the workflow on simulated tracks with known classes and dates (Appendix S3 of the paper). Run the scripts in order from the project root.

| Script | What it does | Output |
|---|---|---|
| `01_simulate_tracks.R` | Simulates 1800 tracks (3 distances × 4 movement types × 3 types of observation error, 50 tracks each) | `simulations/data/` |
| `02_run_workflow.R` | Runs the workflow (steps 01 and 03, fully automated) on all simulated tracks | `output/simulations/` |
| `03_evaluate_simulations.R` | Compares the estimated classes and dates with the true ones | `output/simulations/_results/` |
| `04_simulation_figures.R` | Figures of the simulations (Figure 3 and Figures S3–S5 of the paper) | `figures/` |

`simulation_functions.R` contains the functions used by the four scripts.

## Design

- **Movement model.** One annual cycle of a central-place forager (breeding, outward migration, wintering, return migration, breeding), simulated with the `marcher` package as an Ornstein-Uhlenbeck process around a moving centre of attraction, with two positions per day. The centre of attraction stays at the breeding site, the wintering area(s) and the stopover, and moves between them at 300–600 km/day. The outward and return routes pass through different waypoints (1/4–1/2 of the distance from one end, 36–60° from the straight line).
- **Migration distance** (breeding site to the first wintering area): short 800–2000 km, medium 3000–5000 km, long 6000–9000 km.
- **Movement types:** base (one breeding and one wintering area); foraging trips during the breeding periods (4–20 days, up to 150–1000 km from the breeding site, 1–15 days at the breeding site between trips); a stopover of 5–15 days during the outward migration; two wintering areas 500–1500 km apart.
- **Observation error:** none (as GPS data); GLS-like error; GLS-like error with one migration at an equinox. The GLS-like error has an SD of 90 km in longitude and 180 km in latitude, autocorrelated (AR(1), φ = 0.5). Within ±15 days of each equinox, the SD of the latitude error is 720 km (φ = 0.9). 3% of the positions are removed at random, and data gaps of 1–3 days are added. In the equinox scenario, one migration (chosen at random) is centred on its equinox and the other equinox falls during the wintering period; in the other GLS scenario, both equinoxes fall during the wintering period.
- **True classes and dates.** The true class of each position is the stage of the centre of attraction (breeding includes foraging trips). A stopover is a short stationary non-breeding stage, so its true class is wintering. True dates: departure from the breeding area, arrival at the first wintering area, departure from the last wintering area, arrival at the breeding area (days).

## Running the workflow on simulated tracks

The tracks are simulated on a plane in km, with the breeding site at (0, 0). To run the workflow, which needs longitude, latitude and calendar dates:

- The plane is placed on an arbitrary point (0° E, 0° N) with an azimuthal equidistant projection. The workflow projects the positions again, centred on the breeding site, so the results do not depend on this point.
- Calendar dates start on 1 May, so the equinox windows of the workflow fall on the true equinoxes.
- Tracks with GLS-like error are run with the equinox rules on (data type `GLS`), and tracks without error with these rules off (data type `GPS`).
- There are no light or wet-dry data, so no colony days are used.
- All tracks are run fully automated, with the default parameters (`parameters.R`) and without supervised reclassification.
