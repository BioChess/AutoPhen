# =============================================================================
# FIGURE 2: EXAMPLES OF SIMULATED TRACKS (SHORT-, MEDIUM- AND LONG-DISTANCE MIGRATION)
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: One simulated track with GLS-like error for each migration
#   distance, with the areas (KDE 90%) and the dates estimated by the workflow
#   and the true dates of the simulation (triangles at the position of the true
#   track on each true date). Same style and colours as Figure 5.
#   Each map is a square around its track (same_extent <- FALSE), so the areas
#   and dates can be seen; with same_extent <- TRUE all maps have the same
#   extent. Distances in km from the breeding site (azimuthal equidistant
#   projection).
# Input:  output/simulations/gls/Phenology_tracks.csv (simulations/02),
#         simulations/data/ (metadata, true dates and true positions)
# Output: output/simulations/_results/Figure2_simulated_examples (PNG, PDF)
# =============================================================================

pacman::p_load('tidyverse', 'lubridate', 'sf', 'adehabitatHR', 'track2KBA',
               'patchwork')

source('functions/phenology_dates_functions.R')
source('parameters.R')
source(file.path('functions', 'figure_style.R'))   # theme_paper(), save_fig()


# =============================================================================
# 1. SETTINGS ----
# =============================================================================

sim_dir <- file.path('simulations', 'data')
in_file <- file.path('output', 'simulations', 'gls', 'Phenology_tracks.csv')
out_dir <- file.path('output', 'simulations', '_results')

# Example tracks: base movement, GLS-like error, with a class agreement close
# to the median of their distance class and all dates within 3 days
examples <- tribble(
  ~ID,       ~title,
  'SIM0056', 'Short-distance migration',
  'SIM0656', 'Medium-distance migration',
  'SIM1279', 'Long-distance migration')

# Projection centred on the breeding site (0, 0), in km
aeqd_km <- '+proj=aeqd +lat_0=0 +lon_0=0 +x_0=0 +y_0=0 +units=km +datum=WGS84'
use_equinox <- TRUE   # GLS-like error

# FALSE: each map a square around its track; TRUE: the same extent in all maps
same_extent <- FALSE


# =============================================================================
# 2. READ DATA ----
# =============================================================================

metadata <- read_csv(file.path(sim_dir, 'sim_metadata.csv'), show_col_types = FALSE)
true_dates <- read_csv(file.path(sim_dir, 'sim_truth_dates.csv'), show_col_types = FALSE)
true_pos <- read_csv(file.path(sim_dir, 'sim_truth_positions.csv'),
                     show_col_types = FALSE) %>%
  filter(geo_trip %in% examples$ID)
# The file is large: read only the example tracks
tracks <- read_csv(in_file, show_col_types = FALSE, lazy = TRUE) %>%
  mutate(ID = as.character(ID)) %>%
  filter(ID %in% examples$ID) %>%
  collect()

missing_ids <- setdiff(examples$ID, unique(tracks$ID))
if (length(missing_ids) > 0) {
  stop('Tracks not found in ', in_file, ': ', paste(missing_ids, collapse = ', '))
}

sf_use_s2(FALSE)

# No land in the simulations
no_land <- st_sf(geometry = st_sfc(crs = 4326))


# =============================================================================
# 3. MAPS ----
# =============================================================================

# Position of the true track on each true date (km)
true_points <- true_dates %>%
  filter(sim_id %in% examples$ID) %>%
  pivot_longer(c(B1_dep, W_arr, W_dep, B2_arr), names_to = 'date_type',
               values_to = 'date') %>%
  mutate(date = as.Date(date))
true_points <- true_points %>%
  rowwise() %>%
  mutate(pos = list(true_pos %>%
                      filter(geo_trip == sim_id,
                             as.Date(Date_Time) == date) %>%
                      slice(1))) %>%
  ungroup() %>%
  mutate(x_km = map_dbl(pos, ~ .x$x_true_km[1]),
         y_km = map_dbl(pos, ~ .x$y_true_km[1]),
         col = c(B1_dep = 'steelblue4', W_arr = 'orange4', W_dep = 'orange2',
                 B2_arr = 'steelblue2')[date_type]) %>%
  select(-pos)

# Extent of the maps (km), converted to degrees for coord_sf(), which takes
# the limits in degrees (default_crs). Near the equator (where the breeding
# site is) 1 degree is about 111 km in both directions.
xy_km <- function(trk) st_coordinates(st_transform(
  st_as_sf(trk, coords = c('x', 'y'), crs = 4326), aeqd_km))
map_limits <- function(trk) {
  if (same_extent) {
    xy <- xy_km(tracks)
    half <- max(abs(range(xy))) + 300
    centre <- c(0, 0)
  } else {
    xy <- xy_km(trk)
    half <- max(diff(range(xy[, 1])), diff(range(xy[, 2]))) / 2 + 300
    centre <- c(mean(range(xy[, 1])), mean(range(xy[, 2])))
  }
  list(x = (centre[1] + c(-half, half)) / 111.32,
       y = (centre[2] + c(-half, half)) / 111.32)
}

maps <- list()
for (i in seq_len(nrow(examples))) {
  id   <- examples$ID[i]
  info <- metadata %>% filter(geo_trip == id)
  trk  <- tracks %>% filter(ID == id)
  res  <- suppressMessages(
    phenology_track(track.ph = trk, info = info,
                    min_stage_length = lmin, kde_level = kde_level, adv = adv,
                    use_equinox = use_equinox, world = no_land, make_plot = TRUE,
                    map_args = list(point_size = 1.8, colony_size = 2.4,
                                    path_width = 0.2)))
  tp <- true_points %>% filter(sim_id == id)
  tp_sf <- st_as_sf(tp, coords = c('x_km', 'y_km'), crs = aeqd_km)
  lims <- map_limits(trk)
  maps[[id]] <- suppressMessages(
    res$map +
      # True dates (triangles)
      geom_sf(data = tp_sf, aes(fill = I(col)), shape = 24, size = 1.8,
              colour = 'black', stroke = 0.3, inherit.aes = FALSE) +
      coord_sf(crs = aeqd_km, default_crs = st_crs(4326), datum = aeqd_km,
               xlim = lims$x, ylim = lims$y, lims_method = 'box',
               expand = FALSE) +
      scale_x_continuous(labels = function(x) x / 1000) +
      scale_y_continuous(labels = function(x) x / 1000) +
      labs(title = paste0(LETTERS[i], '. ', examples$title[i]),
           subtitle = paste0(format(round(true_dates$dist_km[true_dates$sim_id == id], -1),
                                    big.mark = ','), ' km to the wintering area'),
           x = 'x (1000 km)', y = 'y (1000 km)') +
      theme_paper(base_size = 8) +
      theme(legend.position = 'none',
            panel.grid.major = element_line(colour = 'grey92', linewidth = 0.2),
            plot.title = element_text(face = 'bold', size = rel(1)),
            plot.subtitle = element_text(size = rel(0.9), colour = 'grey30'),
            plot.margin = margin(2, 4, 2, 2)))
  cat(id, ': n_WA =', res$dates$n_WA, '\n')
}


# =============================================================================
# 4. LEGEND AND FIGURE ----
# =============================================================================

items <- c('Breeding area (start)', 'Breeding area (end)', 'Wintering area',
           'Breeding site', 'Observed track (GLS-like error)',
           'Departure from breeding area', 'Arrival at wintering area',
           'Departure from wintering area', 'Arrival at breeding area')
legend_df <- tibble(
  item  = factor(items, levels = items),
  fill  = c(alpha('orange', 0.5), alpha('orange4', 0.5), alpha('steelblue', 0.5),
            'orchid3', NA, 'steelblue4', 'orange4', 'orange2', 'steelblue2'),
  shape = c(22, 22, 22, 23, NA, 21, 21, 21, 21),
  size  = c(4, 4, 4, 2.6, NA, 2.2, 2.2, 2.2, 2.2),
  y = rev(seq_along(items)) + 1)
legend_panel <- ggplot(legend_df, aes(0, y)) +
  annotate('segment', x = -0.06, xend = 0.06, y = legend_df$y[5],
           yend = legend_df$y[5], linewidth = 0.4) +
  geom_point(data = filter(legend_df, !is.na(shape)),
             aes(fill = I(fill), shape = I(shape), size = I(size)),
             colour = 'black', stroke = 0.3) +
  # True dates: triangles next to the circles of the estimated dates
  geom_point(data = legend_df[6:9, ], aes(x = 0.14, fill = I(fill)), shape = 24,
             size = 2.2, colour = 'black', stroke = 0.3) +
  geom_text(aes(label = item), x = 0.26, hjust = 0, size = 2.5) +
  annotate('text', x = -0.06, y = 1, hjust = 0, size = 2.3, colour = 'grey30',
           label = 'Dates: circles, estimated; triangles, true') +
  scale_x_continuous(limits = c(-0.1, 1.4)) +
  scale_y_continuous(limits = c(0.5, 10.5)) +
  theme_void()

fig <- wrap_plots(c(maps, list(legend_panel)), ncol = 2)
save_fig(fig, out_dir, 'Figure2_simulated_examples', 17, 17,
         paper_name = 'Figure2_simulated_examples')
cat('\nFigure saved in', out_dir, '\n')
