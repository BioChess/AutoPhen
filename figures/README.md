# Figures of the manuscript

Final figures of the manuscript and the supplementary information, created by
the scripts of the repository. PNG (300 dpi) and PDF are kept here; the TIFF
versions (300 dpi, for the journal and PowerPoint) are created in the same
folder but are not uploaded to GitHub, because the files are large.

| File | Script | Notes |
|---|---|---|
| Figure1_panel_colony_distance | analyses/figure1_colony_distance.R | Panel of Figure 1; the rest of the figure is assembled in PowerPoint |
| Figure2_simulated_examples | analyses/figure2_simulated_examples.R | Needs simulations/02_run_workflow.R |
| Figure3_simulation_date_errors | simulations/04_simulation_figures.R | Error of the dates in the simulations |
| Figure4_examples | analyses/figure4_examples.R | Needs scripts 01 and 03 with dataset <- 'full' |
| Figure5_method_comparison | analyses/figure5_method_comparison.R | Needs analyses/baselines/01_run_baselines.R and 02_evaluate_baselines.R |
| FigureS1_classification_flowchart | analyses/flowchart/figureS1_classification_flowchart.gv (Graphviz) | Flowchart of the segment classification |
| FigureS2_shiny_app | – (screenshots assembled with Python/PIL) | Interactive reclassification app (02_Supervised_reclassification.R): A overview, B by segment, C by position, D results |
| FigureS3_simulation_parameters | simulations/04_simulation_figures.R | |
| FigureS4a-c_simulated_tracks_(short, medium, long) | simulations/04_simulation_figures.R | |
| FigureS5a_simulation_ratios, FigureS5b_simulation_ratio_error | simulations/04_simulation_figures.R | |
| FigureS6_sensitivity_summary | analyses/sensitivity/03_sensitivity_figures.R | (A) parameters users can adjust; (B) internal parameters |
| FigureS7_sensitivity_kde_level | analyses/sensitivity/03_sensitivity_figures.R | Dates within 3 days for KDE levels 50-95% (needs the kde_* variants) |

The figures use real tracks (Figures 1 and 4) that are not in the repository;
they are created from the results of the full dataset.
