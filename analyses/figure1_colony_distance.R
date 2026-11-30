# =============================================================================
# FIGURE 1: PANEL OF THE DISTANCE TO THE COLONY
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Distance to the colony along the example track of Figure 1
#   (BX592001001, Cory's shearwater, Veneguera), used in the panel of the
#   double hierarchical clustering. The second clustering uses the NSCD
#   (squared distance to the colony); the panel shows the distance (km), which
#   is easier to read. Colour from orange (near the colony) to blue (far).
#   The rest of Figure 1 is assembled in PowerPoint.
# Input:  output/full/Phenology_tracks.csv
# Output: output/full/plots/figure1/Figure1_colony_distance (PNG 300 dpi, PDF)
# =============================================================================

pacman::p_load('tidyverse', 'lubridate')
source(file.path('functions', 'figure_style.R'))   # theme_paper(), save_fig()

id      <- 'BX592001001'
in_file <- file.path('output', 'full', 'Phenology_tracks.csv')
out_dir <- file.path('output', 'full', 'plots', 'figure1')
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

track <- read_csv(in_file, show_col_types = FALSE, lazy = TRUE) %>%
  mutate(ID = as.character(ID)) %>%
  filter(ID == id) %>%
  collect() %>%
  mutate(date = as.Date(date),
         dist_col = sqrt(R2n))   # R2n = NSCD (km2), distance in km

# Month labels in English, whatever the language of the computer
month_lab <- function(x) month.abb[month(x)]

p <- ggplot(track, aes(date, dist_col, colour = dist_col)) +
  geom_line(linewidth = 0.8) +
  scale_colour_gradient(low = 'orange3', high = 'steelblue', guide = 'none') +
  scale_x_date(date_breaks = '1 month', labels = month_lab,
               expand = expansion(mult = 0.01)) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(x = 'Date', y = 'Distance to the colony (km)') +
  theme_paper(base_size = 11) +
  theme(panel.grid.minor = element_blank(),
        axis.text.x = element_text(size = rel(0.85)))

# Same size as the panel in the first version of the figure
save_fig(p, out_dir, 'Figure1_colony_distance', width = 12, height = 12.5,
         paper_name = 'Figure1_panel_colony_distance')
cat('Figure saved in', out_dir, '\n')
