# =============================================================================
# FIGURE 4: COMPARISON WITH SIMPLER METHODS
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Mean (and bootstrap 95% CI) per track of the correct
#   classification of the positions and of the dates within 3 days, for
#   AutoPhen and three simpler methods (segclust2d + simple rule, migrateR and
#   a hidden Markov model), per type of data (simulations without error, with
#   GLS-like error, with GLS-like error and one migration at an equinox, and
#   real GLS tracks of Calonectris compared with the supervised reference).
# Input:  output/baselines/_results/baselines_per_track.csv
#         (analyses/baselines/02_evaluate_baselines.R)
# Output: output/baselines/_results/Figure4_method_comparison (PNG, PDF)
#         figures/Figure4_method_comparison (PNG, PDF, TIFF)
# =============================================================================

pacman::p_load('tidyverse')
source(file.path('functions', 'figure_style.R'))   # theme_paper(), colours, save_fig()
source('analyses/sensitivity/sensitivity_functions.R')   # boot_ci()
set.seed(1)

res_dir  <- file.path('output', 'baselines', '_results')
per_track <- read_csv(file.path(res_dir, 'baselines_per_track.csv'),
                      show_col_types = FALSE, col_types = cols(ID = 'c'))

# Names of the methods in the figure (the AutoPhen classes with dates from the
# class changes are only in the tables of the supplementary information)
method_short <- c(autophen            = 'AutoPhen',
                  segclust_simple_50  = 'segclust2d + rule (50 km/day)',
                  segclust_simple_100 = 'segclust2d + rule (100 km/day)',
                  segclust_simple_200 = 'segclust2d + rule (200 km/day)',
                  migrateR            = 'migrateR (NSD models)',
                  hmm                 = 'Hidden Markov model (3 states)')

# Panel labels (plotmath, to write Calonectris in italics)
error_labels <- c(none   = 'atop(bold("Simulated,"), bold("no error"))',
                  gls    = 'atop(bold("Simulated,"), bold("GLS error"))',
                  gls_eq = 'atop(bold("Simulated, GLS error,"), bold("equinox migration"))',
                  `real (GLS)` = 'atop(bolditalic("Calonectris")*bold(","), bold("real GLS tracks"))')
measure_labels <- c(within3         = 'bold("Dates within 3 days")',
                    class_agreement = 'bold("Correct classification")')

fig_dat <- per_track %>%
  filter(method %in% names(method_short)) %>%
  pivot_longer(c(class_agreement, within3), names_to = 'measure', values_to = 'v') %>%
  group_by(error, method, measure) %>%
  summarise(mean = mean(v, na.rm = TRUE),
            lo = boot_ci(v)[1], hi = boot_ci(v)[2], .groups = 'drop') %>%
  mutate(is_main = method == 'autophen',
         method  = factor(method_short[method], levels = rev(method_short)),
         error   = factor(error_labels[error], levels = error_labels),
         measure = factor(measure_labels[measure], levels = measure_labels))

fig <- ggplot(fig_dat, aes(x = 100 * mean, y = method, colour = is_main)) +
  geom_errorbar(aes(xmin = 100 * lo, xmax = 100 * hi), width = 0.3,
                linewidth = 0.4, orientation = 'y') +
  geom_point(size = 1.6) +
  scale_colour_manual(values = c(`TRUE` = col_main, `FALSE` = col_other),
                      guide = 'none') +
  scale_x_continuous(limits = c(0, 100), breaks = c(0, 50, 100)) +
  facet_grid(measure ~ error, labeller = label_parsed) +
  labs(x = 'Percentage (mean per track and bootstrap 95% CI)', y = NULL) +
  theme_paper() +
  theme(panel.grid.major.y = element_blank(),
        panel.spacing.x = unit(0.45, 'cm'),
        strip.text = element_text(size = rel(0.8)),
        strip.clip = 'off')

save_fig(fig, res_dir, 'Figure4_method_comparison', 17, 10,
         paper_name = 'Figure4_method_comparison', tiff = TRUE)
cat('Figure saved in', res_dir, 'and figures/\n')
