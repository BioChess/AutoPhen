# =============================================================================
# SENSITIVITY TESTS 04: FIGURES
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Two kinds of figures:
#   (1) One panel per parameter, with the values of each track: agreement of
#       the classification (fig_sens_class) and mean error of the dates
#       (fig_sens_dates). The value of the main analysis is in colour.
#   (2) Summary of all tests (fig_sens_summary; Figure S6): mean paired
#       difference with the main analysis (variant - default) and bootstrap
#       95% CI, for the agreement of the classification and for the dates
#       within 3 days. (A) parameters that users can adjust; (B) internal
#       parameters of the method.
#   (3) Dates within 3 days for KDE levels from 50% to 95% (fig_sens_kde;
#       Figure S7), compared with the supervised reference and with the other
#       analysts.
#
# Input:  output/sensitivity/_results/ (from 02_evaluate_variants.R)
# Output: output/sensitivity/_results/fig_sens_*.png and .pdf
# =============================================================================

pacman::p_load('tidyverse', 'patchwork', 'scales')
source('analyses/sensitivity/sensitivity_variants.R')
source(file.path('functions', 'figure_style.R'))   # theme_paper(), colours, save_fig()

res_dir   <- file.path('output', 'sensitivity', '_results')
per_track <- read_csv(file.path(res_dir, 'sens_per_track.csv'),
                      show_col_types = FALSE, col_types = cols(ID = 'c'))
summ      <- read_csv(file.path(res_dir, 'sens_summary.csv'), show_col_types = FALSE)

col_default <- col_main    # main analysis
col_variant <- col_other   # other values

theme_sens <- theme_paper() +
  theme(panel.grid.major.x = element_blank(),
        legend.position = 'none')

# Short names of the parameters for the figures
param_short <- c(
  'Minimum segment duration (days)' = 'Minimum segment\nduration (days)',
  'Segmentation coordinates' = 'Segmentation\ncoordinates',
  'KDE bandwidth (x href)' = 'KDE bandwidth\n(x href)',
  'Straightness and ang_vector threshold' = 'ST and MVA\nthresholds',
  'Sinuosity threshold' = 'SI threshold',
  'ang_vector of rule R5' = 'MVA threshold,\nmigratory + breeding',
  'Colony days radius (km)' = 'Colony days\nradius (km)',
  'Colony days random seed' = 'Colony days\nrandom seed',
  'Segmentation without clustering' = 'Segmentation\nwithout clustering',
  'Rule C6 (far breeding next to wintering)' = 'Breeding far from\ncolony (rule C6)',
  'Departure' = 'Departure date\ndefinition')
short_param <- function(x) {
  x <- as.character(x)
  unname(ifelse(x %in% names(param_short), param_short[x], x))
}
param_levels <- unique(short_param(map_chr(variants[-1], 'parameter')))
# Short names of some values
value_short <- c('Random (100 km)' = 'Random', 'Longitude, latitude' = 'Lon, lat',
                 'Projected (km)' = 'km',
                 'Lavielle nseg' = 'Lavielle', 'Same nseg as segclust' = 'Same nseg')
short_value <- function(x) unname(ifelse(x %in% names(value_short), value_short[x], x))
# In the panels, the four values of 'Colony days' are written in two lines
# (alternately), so they do not overlap
panel_value <- function(x) {
  x <- short_value(x)
  unname(ifelse(x %in% c('Anchored', 'Removed'), paste0('\n', x), x))
}

# =============================================================================
# 1. ONE PANEL PER PARAMETER ----
# =============================================================================
# The results of 'default' are repeated in each panel, with the default value
# of that parameter, so each panel compares the values of one parameter.

params <- per_track %>% filter(variant != 'default') %>%
  distinct(parameter, default, step)
default_rows <- per_track %>% filter(variant == 'default') %>% select(-parameter, -default, -value, -step)

panel_data <- bind_rows(
  per_track %>% filter(variant != 'default') %>% mutate(is_default = FALSE),
  crossing(params, default_rows) %>% mutate(value = default, is_default = TRUE)
)

# Order of the values inside each panel: numeric when possible
value_order <- function(d) {
  num <- suppressWarnings(as.numeric(d$value))
  ord <- if (any(!is.na(num))) order(num, na.last = TRUE) else order(!d$is_default, d$value)
  unique(d$value[ord])
}
# x values are 'parameter|value' (the same value can be in several panels);
# only the value is shown in the axis
panel_data <- panel_data %>%
  group_by(parameter) %>%
  mutate(x = paste(parameter, value, sep = '|'),
         x_order = match(value, value_order(pick(value, is_default)))) %>%
  ungroup() %>%
  arrange(parameter, x_order) %>%
  mutate(x = factor(x, levels = unique(x)),
         parameter = factor(short_param(parameter), levels = param_levels))

panel_plot <- function(d, y, ylab, ytrans = 'identity', ybreaks = waiver()) {
  ggplot(d, aes(x, .data[[y]], fill = is_default, colour = is_default)) +
    geom_boxplot(outlier.shape = NA, width = 0.6, alpha = 0.25, linewidth = 0.3) +
    geom_jitter(width = 0.15, height = 0, size = 0.4, alpha = 0.5) +
    scale_fill_manual(values = c(`TRUE` = col_default, `FALSE` = col_variant)) +
    scale_colour_manual(values = c(`TRUE` = col_default, `FALSE` = col_variant)) +
    scale_x_discrete(labels = function(x) panel_value(sub('.*[|]', '', x))) +
    scale_y_continuous(trans = ytrans, breaks = ybreaks) +
    facet_wrap(~ parameter, scales = 'free_x', ncol = 4) +
    labs(x = NULL, y = ylab) +
    theme_sens
}

# Classification: only the parameters that change the classification
p_class <- panel_plot(panel_data %>% filter(step == '01'),
                      'class_agreement', 'Agreement with the reference classification\n(proportion of positions per track)')
# (only in the repository, not in the paper)
save_fig(p_class, res_dir, 'fig_sens_class', 17, 17)

# Dates: all parameters
p_dates <- panel_plot(panel_data, 'mean_abs_error',
                      'Mean absolute difference with the reference dates\n(days per track)',
                      ytrans = pseudo_log_trans(sigma = 1, base = 10),
                      ybreaks = c(0, 1, 2, 3, 5, 10, 20, 50, 100))
# (only in the repository, not in the paper)
save_fig(p_dates, res_dir, 'fig_sens_dates', 17, 21)


# =============================================================================
# 2. SUMMARY OF ALL TESTS ----
# =============================================================================

# Parameters that users can adjust to their data (section 1 of parameters.R,
# and the treatment of the colony days, which depends on the data available).
# The others are internal parameters of the method (list 'adv'), which we
# recommend not to change.
user_params <- c('Kmax', 'ncluster', 'Minimum segment duration (days)',
                 'Equinox window (days)', 'KDE level (%)', 'Colony days')

sum_long <- summ %>%
  filter(variant != 'default', group != 'KDE gradient') %>%
  transmute(variant, group, parameter, value,
            d_class, d_class_low, d_class_high,
            d_within3, d_within3_low, d_within3_high, step,
            panel = ifelse(parameter %in% user_params, 'user', 'internal')) %>%
  pivot_longer(c(d_class, d_within3), names_to = 'metric', values_to = 'diff') %>%
  mutate(low  = ifelse(metric == 'd_class', d_class_low, d_within3_low),
         high = ifelse(metric == 'd_class', d_class_high, d_within3_high),
         # the classification does not change in the step '03' variants
         diff = ifelse(metric == 'd_class' & step == '03', NA, diff),
         metric = recode(metric,
                         d_class   = 'Agreement of the classification',
                         d_within3 = 'Dates within 3 days of the reference'),
         parameter = factor(short_param(parameter), levels = param_levels),
         group = factor(group, levels = c('Requested', 'Additional')),
         label = short_value(value))

sum_panel <- function(d, title) {
  ggplot(d, aes(diff, label, colour = group)) +
    geom_vline(xintercept = 0, colour = 'grey40', linewidth = 0.4) +
    geom_errorbar(aes(xmin = low, xmax = high), width = 0, linewidth = 0.5,
                  orientation = 'y', na.rm = TRUE) +
    geom_point(size = 1.6, na.rm = TRUE) +
    # variants that only change the dates: the classification is the same
    geom_text(data = filter(d, is.na(diff)), aes(x = 0, label = 'not affected'),
              colour = 'grey50', size = 2.4, hjust = 1.1) +
    scale_colour_manual(values = c(Requested = col_default, Additional = col_dark),
                        labels = c(Requested = 'Main tuning choices',
                                   Additional = 'Additional tests'),
                        name = NULL, drop = FALSE) +
    scale_x_continuous(limits = range(c(sum_long$low, sum_long$high), na.rm = TRUE)) +
    # extra space, so the two-line names of one-value panels are not cut
    scale_y_discrete(expand = expansion(add = 1.1)) +
    facet_grid(parameter ~ metric, scales = 'free_y', space = 'free_y',
               switch = 'y', labeller = labeller(metric = label_wrap_gen(20))) +
    labs(title = title, x = NULL, y = NULL) +
    theme_sens +
    theme(strip.placement = 'outside',
          strip.text.y.left = element_text(angle = 0, hjust = 1, face = 'plain'),
          strip.background.y = element_blank(),
          panel.grid.major.y = element_blank(),
          panel.spacing.x = unit(0.6, 'cm'),
          plot.title = element_text(size = rel(0.95), face = 'bold'),
          strip.clip = 'off',
          legend.position = 'bottom')
}
p_user <- sum_panel(filter(sum_long, panel == 'user'),
                    'Parameters that users can adjust to their data')
p_int  <- sum_panel(filter(sum_long, panel == 'internal'),
                    'Internal parameters of the method')
n_user <- n_distinct(filter(sum_long, panel == 'user')$variant)
n_int  <- n_distinct(filter(sum_long, panel == 'internal')$variant)
# One legend only (panel B has both groups); letters A and B are added
# afterwards as green circles, as in the other figures
p_sum <- (p_user + theme(legend.position = 'none')) / p_int +
  plot_layout(heights = c(n_user + 4, n_int + 4)) +
  plot_annotation(caption = 'Difference with the main analysis (percentage points; mean and bootstrap 95% CI)') &
  theme(plot.caption = element_text(hjust = 0.5, size = rel(1)))
save_fig(p_sum, res_dir, 'fig_sens_summary', 17, 24,
         paper_name = 'FigureS6_sensitivity_summary')


# =============================================================================
# 3. KDE LEVEL FROM 50% TO 95% ----
# =============================================================================
# Dates within 3 days of the supervised reference (author) and of the other
# analysts, for each KDE level, on the same tracks. The other analysts did not
# use this workflow, so they are the independent reference.

kde_vars <- c(default = 90, kde_50 = 50, kde_55 = 55, kde_60 = 60, kde_65 = 65,
              kde_70 = 70, kde_75 = 75, kde_80 = 80, kde_85 = 85, kde_95 = 95)
other_file <- file.path(res_dir, 'other_analysts.csv')
if (all(names(kde_vars) %in% summ$variant) && file.exists(other_file)) {
  # Both lines use the same tracks (those with dates of other analysts)
  oth <- read_csv(other_file, show_col_types = FALSE)
  n_oth <- oth$n_tracks[oth$variant == 'Other analysts']
  kde_dat <- oth %>%
    filter(variant %in% names(kde_vars)) %>%
    transmute(kde = kde_vars[variant], within3,
              compared = recode(compared_with,
                                Reference = 'Supervised reference (author)',
                                `Other analysts` = 'Other analysts'))
  people <- oth$within3[oth$variant == 'Other analysts']
  p_kde <- ggplot(kde_dat, aes(kde, within3, colour = compared)) +
    { if (!is.na(people)) geom_hline(yintercept = people, linetype = 'dashed',
                                     colour = 'grey40', linewidth = 0.4) } +
    { if (!is.na(people)) annotate('text', x = 50, y = people, vjust = -0.5, hjust = 0,
                                   size = 2.6, colour = 'grey30',
                                   label = 'Agreement between people') } +
    geom_vline(xintercept = 90, colour = 'grey80', linewidth = 0.4) +
    geom_line(linewidth = 0.6) + geom_point(size = 1.8) +
    scale_colour_manual(values = c(`Other analysts` = col_main,
                                   `Supervised reference (author)` = col_dark),
                        name = NULL) +
    scale_x_continuous(breaks = seq(50, 95, 5)) +
    labs(x = 'KDE level (%)', y = 'Dates within 3 days (%)',
         caption = paste(n_oth, 'tracks with dates of other analysts')) +
    theme_paper() + theme(legend.position = 'bottom', legend.direction = 'vertical')
  save_fig(p_kde, res_dir, 'fig_sens_kde', 12, 10,
           paper_name = 'FigureS7_sensitivity_kde_level')
} else {
  cat('KDE gradient variants or other analysts not available: no figure of the KDE level\n')
}
