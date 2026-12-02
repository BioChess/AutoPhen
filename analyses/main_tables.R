# =============================================================================
# TABLES 2-4 OF THE PAPER
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Tables of the main text, from the outputs of the workflow.
#   Table 2  Error of the dates in the simulations, per type of observation
#            error, distance class and date: dates not estimated, bias
#            (median signed error), median absolute error, and percentage of
#            dates within 1, 3 and 7 days.
#   Table 3  Additional trajectory metrics used in the first clustering
#            (besides the core metrics), per distance class of the simulations
#            (GLS-like error) and per species (real tracks). Only metrics used
#            in at least 5% of the tracks of some group are shown.
#   Table 4  Segmentation and classification per distance class of the
#            simulations (GLS-like error) and per species: segments, clusters,
#            segments of each class, agreement, and flagged segments.
#   Simulations: tracks with GLS-like error and no migration at an equinox
#   ('gls'); the other types of error are in the supplementary information.
# Input:  output/simulations/_results/sim_per_track.csv (simulations/03)
#         output/simulations/gls/Summary_segmentation.csv,
#         output/simulations/gls/Segmentation_results.csv (simulations/02)
#         output/full/Summary_segmentation.csv,
#         output/full/Segmentation_results.csv (01 with dataset <- 'full')
#         data/All_metadata.csv (species names)
# Output: output/tables/Table2_simulation_dates.csv
#         output/tables/Table3_extra_metrics.csv
#         output/tables/Table4_segments.csv
# =============================================================================

pacman::p_load('tidyverse')

out_dir <- file.path('output', 'tables')
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

sim_res <- file.path('output', 'simulations', '_results')
sim_dir <- file.path('output', 'simulations', 'gls')
real_dir <- file.path('output', 'full')

# Format: mean ± SD
msd <- function(x, d = 1) {
  sprintf(paste0('%.', d, 'f \u00b1 %.', d, 'f'), mean(x, na.rm = TRUE),
          sd(x, na.rm = TRUE))
}

# Groups of the tables: distance classes of the simulations, then species
# (in the order of Figure 4)
sp_order <- c('CALBOR', 'CALDIO', 'CALEDW', 'PUFPUF', 'PUFMAU', 'HYDCAS', 'HYDJAB')
md <- read_csv(file.path('data', 'All_metadata.csv'), show_col_types = FALSE) %>%
  distinct(Sp, Common_name)
sp_names <- setNames(md$Common_name, md$Sp)

sim_tracks <- read_csv(file.path(sim_res, 'sim_per_track.csv'),
                       show_col_types = FALSE) %>%
  select(ID, distance, error)

# Summary and segments of the simulations (GLS-like error) and real tracks
read_group <- function(dir, sim = FALSE) {
  summ <- read_csv(file.path(dir, 'Summary_segmentation.csv'),
                   show_col_types = FALSE, col_types = cols(ID = 'c'))
  segs <- read_csv(file.path(dir, 'Segmentation_results.csv'),
                   show_col_types = FALSE, col_types = cols(ID = 'c'))
  if (sim) {
    summ <- summ %>% inner_join(sim_tracks, by = 'ID') %>%
      filter(error == 'gls') %>%
      mutate(group = str_to_sentence(paste(distance, 'distance')))
  } else {
    summ <- summ %>%
      mutate(Sp = ifelse(Sp == 'PUFYEL', 'PUFMAU', Sp),   # Balearic shearwater
             group = sp_names[Sp])
  }
  segs <- segs %>% filter(ID %in% summ$ID) %>%
    left_join(summ %>% select(ID, group), by = 'ID')
  list(summ = summ, segs = segs)
}
sim  <- read_group(sim_dir, sim = TRUE)
real <- read_group(real_dir)

group_levels <- c('Long distance', 'Medium distance', 'Short distance',
                  sp_names[sp_order])
summ_all <- bind_rows(sim$summ, real$summ) %>%
  mutate(group = factor(group, levels = group_levels))
segs_all <- bind_rows(sim$segs, real$segs) %>%
  mutate(group = factor(group, levels = group_levels))


# =============================================================================
# TABLE 2: ERROR OF THE DATES IN THE SIMULATIONS ----
# =============================================================================

date_names <- c(B1_dep = 'Breeding area departure',
                W_arr  = 'Wintering area arrival',
                W_dep  = 'Wintering area departure',
                B2_arr = 'Breeding area arrival')
error_names <- c(none = 'No error', gls = 'GLS-like error',
                 gls_eq = 'GLS-like error, equinox migration')

distance_names <- c(long = 'Long', medium = 'Medium', short = 'Short')

# Error of each date (estimated minus true date, days) per simulated track.
# Percentages are of all the tracks, so dates not estimated count as wrong.
tab2 <- read_csv(file.path(sim_res, 'sim_per_track.csv'),
                 show_col_types = FALSE) %>%
  select(ID, error, distance, err_B1_dep, err_W_arr, err_W_dep, err_B2_arr) %>%
  pivot_longer(starts_with('err_'), names_to = 'date', values_to = 'diff',
               names_prefix = 'err_') %>%
  group_by(error, distance, date) %>%
  summarise(N = n(),
            `Not estimated` = sum(is.na(diff)),
            `Bias (days)` = median(diff, na.rm = TRUE),
            `Median abs. error (days)` = median(abs(diff), na.rm = TRUE),
            pct1 = round(100 * mean(abs(diff) <= 1 & !is.na(diff)), 1),
            pct3 = round(100 * mean(abs(diff) <= 3 & !is.na(diff)), 1),
            pct7 = round(100 * mean(abs(diff) <= 7 & !is.na(diff)), 1),
            .groups = 'drop') %>%
  mutate(`Observation error` = factor(error_names[error], levels = error_names),
         Distance = factor(distance_names[distance], levels = distance_names),
         Date = factor(date_names[date], levels = date_names)) %>%
  arrange(`Observation error`, Distance, Date) %>%
  select(`Observation error`, Distance, Date, `Not estimated`:pct7) %>%
  rename_with(~ c('\u2264 1 day (%)', '\u2264 3 days (%)', '\u2264 7 days (%)'),
              c(pct1, pct3, pct7))
write_csv(tab2, file.path(out_dir, 'Table2_simulation_dates.csv'))


# =============================================================================
# TABLE 3: EXTRA METRICS USED IN THE FIRST CLUSTERING ----
# =============================================================================
# The core metrics (straightness, sinuosity, mean vector of turning angles and
# mean step length) are used in all tracks. The workflow adds 1 to 3 groups of
# extra metrics and keeps the combination with the highest agreement.

extra_names <- c(sd.dist = 'SD step length',
                 Emax    = 'Maximum expected displacement',
                 sq_disp = 'Expected square displacement',
                 R2n_sd  = 'SD NSCD',
                 dc_mean = 'Mean directional change',
                 dc_sd   = 'SD directional change',
                 mu_xy   = 'Mean x + y',
                 sd_xy   = 'SD x + y',
                 mu_dxy  = 'Mean dx + dy',
                 sd_dxy  = 'SD dx + dy')
core <- c('straightness', 'sinuosity', 'ang_vector', 'mu.dist')

metric_groups <- function(m) {
  v <- setdiff(str_split(m, '-')[[1]], core)
  # paired metrics are counted once
  v <- recode(v, mu.x = 'mu_xy', mu.y = 'mu_xy', sd.x = 'sd_xy', sd.y = 'sd_xy',
              mu.dx = 'mu_dxy', mu.dy = 'mu_dxy', sd.dx = 'sd_dxy', sd.dy = 'sd_dxy')
  unique(v)
}
tab3_long <- summ_all %>%
  select(group, ID, Metrics) %>%
  mutate(extra = map(Metrics, metric_groups)) %>%
  unnest(extra, keep_empty = TRUE) %>%
  mutate(extra = replace_na(extra, 'none'))
n_group <- summ_all %>% count(group, name = 'N')
tab3 <- tab3_long %>%
  count(group, extra) %>%
  left_join(n_group, by = 'group') %>%
  mutate(cell = sprintf('%d (%.1f)', n, 100 * n / N),
         extra = factor(recode(extra, !!!extra_names, none = 'Core metrics only'),
                        levels = c('Core metrics only', extra_names))) %>%
  select(group, N, extra, cell) %>%
  arrange(extra) %>%
  pivot_wider(names_from = extra, values_from = cell, values_fill = '0 (0.0)') %>%
  arrange(group)
# Keep only the metrics used in at least 5% of the tracks of some group
pct_of <- function(x) as.numeric(str_match(x, '\\(([0-9.]+)\\)')[, 2])
keep <- names(tab3)[sapply(tab3, function(x) is.character(x) &&
                             !all(is.na(pct_of(x))) && max(pct_of(x), na.rm = TRUE) >= 5)]
tab3 <- tab3 %>% select(group, N, all_of(keep)) %>%
  rename(`Distance class / species` = group)
write_csv(tab3, file.path(out_dir, 'Table3_extra_metrics.csv'))


# =============================================================================
# TABLE 4: SEGMENTATION, CLASSIFICATION AND FLAGGED SEGMENTS ----
# =============================================================================
# Per track: number of segments and clusters, segments of each class, mean
# agreement (0-1), percentage of flagged segments ('Check') and, among the
# flagged segments, percentage flagged for each reason (a segment can have
# more than one reason). Mean ± SD over tracks.

per_track_flags <- segs_all %>%
  group_by(group, ID) %>%
  summarise(n_check_seg = sum(Check == "Check"),
            check_pct = 100 * mean(Check == 'Check'),
            eq_pct = ifelse(n_check_seg > 0, 100 * sum(Check == "Check" &
                              str_detect(replace_na(Check_reason, ''), 'equinox')) / n_check_seg, NA),
            low_pct = ifelse(n_check_seg > 0, 100 * sum(Check == "Check" &
                              str_detect(replace_na(Check_reason, ''), 'low agreement')) / n_check_seg, NA),
            .groups = 'drop')

tab4 <- summ_all %>%
  left_join(per_track_flags, by = c('group', 'ID')) %>%
  group_by(`Distance class / species` = group) %>%
  summarise(N = n(),
            Segments = msd(n_seg),
            Clusters = msd(n_cluster),
            `Breeding segments` = msd(n_seg_B),
            `Migration segments` = msd(n_seg_mig),
            `Wintering segments` = msd(n_seg_W),
            Agreement = msd(Agreement, 2),
            `Flagged segments` = msd(n_check_seg),
            `Flagged segments (%)` = msd(check_pct),
            `Flagged by equinox (%)` = msd(eq_pct),
            `Flagged by low agreement (%)` = msd(low_pct),
            .groups = 'drop')
write_csv(tab4, file.path(out_dir, 'Table4_segments.csv'))

cat('Tables saved in', out_dir, '\n')
