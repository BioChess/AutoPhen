# =============================================================================
# FIGURE 3: EXAMPLES OF THE PHENOLOGICAL DATES OF EACH SPECIES
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Map of one example track of each species with the KDE of each
#   stage (90%) and the phenological dates, from the results of the full
#   dataset (output/full, scripts 01 and 03 with dataset <- 'full').
#   Two versions of the figure (PNG 300 dpi and PDF):
#     Figure3_examples_common  all maps with the same extent (bounding box of
#                              all tracks), so the distance and direction of
#                              the migrations can be compared between panels
#     Figure3_examples         each map with the extent of its track
#   Each panel is also saved as a separate PNG (300 dpi), in case the figure
#   is assembled by hand.
# Input:  output/full/Phenology_tracks.csv, data/All_metadata.csv
# Output: output/full/plots/figure3/
# =============================================================================

pacman::p_load('tidyverse', 'lubridate', 'sf', 'adehabitatHR', 'track2KBA', 'patchwork',
               'rnaturalearth', 'rnaturalearthdata')

source('functions/phenology_dates_functions.R')
source('parameters.R')
source(file.path('functions', 'figure_style.R'))   # theme_paper(), save_fig()


# =============================================================================
# 1. SETTINGS ----
# =============================================================================

in_dir  <- file.path('output', 'full')
out_dir <- file.path(in_dir, 'plots', 'figure3')
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Example tracks (panel order) and the name of each species in the figure
examples <- tribble(
  ~ID,           ~species,
  'BX592001001', "Cory's shearwater",
  'BR711001001', "Scopoli's shearwater",
  'J571001001',  'Cape Verde shearwater',
  'S932001001',  'Manx shearwater',
  'BW118001001', 'Balearic shearwater',
  'CH389001',    'Band-rumped storm petrel',
  'BT730001',    'Cape Verde storm petrel')

# Names of the colonies in the figure (as in colonies.csv → full name)
colony_names <- c(Veneguera = 'Veneguera', CalaMorell = 'Cala Morell',
                  CVelho = 'Curral Velho', Heimaey = 'Heimaey', Mola = 'La Mola',
                  MClara = 'Monta\u00f1a Clara', `Ilheu de Cima` = 'Ilh\u00e9u de Cima')

# Name of the colony (or its code, if it is not in colony_names)
`%|%` <- function(a, b) ifelse(is.na(a), b, a)

# Size of the figure (cm)
fig_width  <- 17
fig_height <- 22


# =============================================================================
# 2. READ DATA ----
# =============================================================================

metadata <- read_csv(file.path('data', 'All_metadata.csv'),
                     show_col_types = FALSE) %>%
  mutate(geo_trip = as.character(geo_trip))
tracks <- read_csv(file.path(in_dir, 'Phenology_tracks.csv'),
                   show_col_types = FALSE) %>%
  mutate(ID = as.character(ID)) %>%
  filter(ID %in% examples$ID)
world <- ne_countries(scale = 'medium', returnclass = 'sf')
sf_use_s2(FALSE)

missing_ids <- setdiff(examples$ID, unique(tracks$ID))
if (length(missing_ids) > 0) {
  stop('Tracks not found in ', in_dir, ': ', paste(missing_ids, collapse = ', '))
}


# =============================================================================
# 3. ONE MAP PER EXAMPLE ----
# =============================================================================
# The dates and KDEs are calculated again with the same function and
# parameters as script 03, so they are the same as in Phenology.csv.

maps  <- list()
infos <- list()
for (i in seq_len(nrow(examples))) {
  id   <- examples$ID[i]
  info <- metadata %>% filter(geo_trip == id)
  trk  <- tracks %>% filter(ID == id)
  res  <- suppressMessages(
    phenology_track(track.ph = trk, info = info,
                    min_stage_length = lmin, kde_level = kde_level, adv = adv,
                    use_equinox = use_equinox, world = world, make_plot = TRUE,
                    map_args = list(point_size = 1.8, colony_size = 2.4,
                                    path_width = 0.25, margin_deg = 4,
                                    land_col = grey(0.85))))
  maps[[id]]  <- res$map
  infos[[id]] <- list(colony = colony_names[info$Colony] %|% info$Colony,
                      years = paste0(year(min(trk$date)), '-', year(max(trk$date))),
                      lon = trk$x, lat = trk$y)
  cat(id, ': n_WA =', res$dates$n_WA, ', Check =', res$dates$Check, '\n')
}

# Common extent: all tracks plus a margin of 4 degrees
common_xlim <- range(unlist(lapply(infos, `[[`, 'lon'))) + c(-4, 4)
common_ylim <- range(unlist(lapply(infos, `[[`, 'lat'))) + c(-4, 4)

# One panel: title (letter and species), subtitle (colony and years), axes
make_panel <- function(id, letter, common) {
  inf <- infos[[id]]
  p <- maps[[id]] +
    labs(title = paste0(letter, '. ', examples$species[examples$ID == id]),
         subtitle = paste0(inf$colony, ', ', inf$years), x = NULL, y = NULL)
  if (common) {
    p <- p +
      scale_x_continuous(breaks = seq(-180, 180, by = 30)) +
      scale_y_continuous(breaks = seq(-90, 90, by = 30)) +
      coord_sf(xlim = common_xlim, ylim = common_ylim, expand = FALSE)
  } else {
    # about 3-4 axis labels in each panel (replaces the 15-degree breaks)
    p <- p +
      scale_x_continuous(breaks = pretty(inf$lon, n = 3)) +
      scale_y_continuous(breaks = pretty(inf$lat, n = 4))
  }
  p + theme_paper(base_size = 8) +
    theme(legend.position = 'none',
          panel.grid.major = element_blank(),
          plot.title = element_text(face = 'bold', size = rel(1)),
          plot.subtitle = element_text(size = rel(0.9), colour = 'grey30'),
          plot.margin = margin(2, 4, 2, 2))
}

# =============================================================================
# 4. LEGEND AND FIGURE ----
# =============================================================================

legend_df <- tibble(
  item = factor(c('Breeding area (start)', 'Breeding area (end)',
                  'Wintering area', 'Colony',
                  'Departure from breeding area', 'Arrival at wintering area',
                  'Departure from wintering area', 'Arrival at breeding area'),
                levels = c('Breeding area (start)', 'Breeding area (end)',
                           'Wintering area', 'Colony',
                           'Departure from breeding area', 'Arrival at wintering area',
                           'Departure from wintering area', 'Arrival at breeding area')),
  fill  = c(alpha('orange', 0.5), alpha('orange4', 0.5), alpha('steelblue', 0.5),
            'orchid3', 'steelblue4', 'orange4', 'orange2', 'steelblue2'),
  shape = c(22, 22, 22, 23, 21, 21, 21, 21),
  size  = c(4, 4, 4, 2.6, 2.2, 2.2, 2.2, 2.2),
  x = 0, y = rev(seq_len(8)))
legend_panel <- ggplot(legend_df, aes(x, y)) +
  geom_point(aes(fill = I(fill), shape = I(shape), size = I(size)),
             colour = 'black', stroke = 0.3) +
  geom_text(aes(label = item), x = 0.15, hjust = 0, size = 2.5) +
  scale_x_continuous(limits = c(-0.1, 1.3)) +
  scale_y_continuous(limits = c(0.5, 8.5)) +
  theme_void()

# --- Version 1: same extent in all maps (panel order as in 'examples') -----
panels_c <- suppressMessages(lapply(seq_len(nrow(examples)), function(i)
  make_panel(examples$ID[i], LETTERS[i], common = TRUE)))
fig_c <- wrap_plots(c(panels_c, list(legend_panel)), design = 'ABC\nDEF\nGHH')
save_fig(fig_c, out_dir, 'Figure3_examples_common', fig_width, 19,
         paper_name = 'Figure3_examples')
for (i in seq_along(panels_c)) {
  ggsave(file.path(out_dir, paste0('panel_common_', LETTERS[i], '_',
                                   examples$ID[i], '.png')),
         panels_c[[i]], width = 6, height = 6.5, units = 'cm', dpi = 300,
         bg = 'white')
}

# --- Version 2: each map with its own extent --------------------------------
# The map of CH389001 is very wide, so it goes last and takes two columns of
# the last row, next to the legend (F and G swap with respect to version 1).
order_own <- c(setdiff(examples$ID, 'CH389001'), 'CH389001')
panels_o <- suppressMessages(lapply(seq_along(order_own), function(i)
  make_panel(order_own[i], LETTERS[i], common = FALSE)))
fig_o <- wrap_plots(c(panels_o, list(legend_panel)),
                    design = 'ABC\nDEF\nGGH', heights = c(1, 1.15, 0.75))
save_fig(fig_o, out_dir, 'Figure3_examples', fig_width, fig_height)
for (i in seq_along(panels_o)) {
  ggsave(file.path(out_dir, paste0('panel_', LETTERS[i], '_', order_own[i], '.png')),
         panels_o[[i]], width = 8, height = 9, units = 'cm', dpi = 300,
         bg = 'white')
}
cat('\nFigure saved in', out_dir, '\n')
