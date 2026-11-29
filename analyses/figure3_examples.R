# =============================================================================
# FIGURE 3: EXAMPLES OF THE PHENOLOGICAL DATES OF EACH SPECIES
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Map of one example track of each species with the KDE of each
#   stage (90%) and the phenological dates, from the results of the full
#   dataset (output/full, scripts 01 and 03 with dataset <- 'full').
#   Produces the figure with all panels (PNG 300 dpi and PDF) and each panel
#   as a separate PNG (300 dpi), in case the figure is assembled by hand.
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
  'BW118001001', 'Yelkouan shearwater',
  'BT730001',    'Cape Verde storm petrel',
  'CH389001',    'Band-rumped storm petrel')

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

panels <- list()
for (i in seq_len(nrow(examples))) {
  id   <- examples$ID[i]
  info <- metadata %>% filter(geo_trip == id)
  trk  <- tracks %>% filter(ID == id)   # x = longitude, y = latitude
  res  <- suppressMessages(
    phenology_track(track.ph = trk, info = info,
                    min_stage_length = lmin, kde_level = kde_level, adv = adv,
                    use_equinox = use_equinox, world = world, make_plot = TRUE,
                    map_args = list(point_size = 1.8, colony_size = 2.4,
                                    path_width = 0.25, margin_deg = 4,
                                    land_col = grey(0.85))))
  years <- paste0(year(min(trk$date)), '-', year(max(trk$date)))
  panels[[id]] <- suppressMessages(res$map +
    labs(title = paste0(LETTERS[i], '. ', examples$species[i]),
         subtitle = paste0(colony_names[info$Colony] %|% info$Colony, ', ', years),
         x = NULL, y = NULL) +
    # about 3-4 axis labels in each panel (replaces the 15-degree breaks)
    scale_x_continuous(breaks = pretty(trk$x, n = 3)) +
    scale_y_continuous(breaks = pretty(trk$y, n = 4)) +
    theme_paper(base_size = 8) +
    theme(legend.position = 'none',
          panel.grid.major = element_blank(),
          plot.title = element_text(face = 'bold', size = rel(1)),
          plot.subtitle = element_text(size = rel(0.9), colour = 'grey30'),
          plot.margin = margin(2, 4, 2, 2)))
  # Each panel alone (to assemble the figure by hand)
  ggsave(file.path(out_dir, paste0('panel_', LETTERS[i], '_', id, '.png')),
         panels[[id]], width = 8, height = 9, units = 'cm', dpi = 300,
         bg = 'white')
  cat(LETTERS[i], id, ': n_WA =', res$dates$n_WA, ', Check =', res$dates$Check, '\n')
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

# Layout: three columns; panel G (a wide map) takes two columns of the last
# row, next to the legend
fig <- wrap_plots(c(panels, list(legend_panel)),
                  design = 'ABC\nDEF\nGGH', heights = c(1, 1.15, 0.75))
save_fig(fig, out_dir, 'Figure3_examples', fig_width, fig_height)
cat('\nFigure saved in', out_dir, '\n')
