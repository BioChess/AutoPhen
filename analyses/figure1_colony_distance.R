# =============================================================================
# FIGURE 1: PANEL OF THE DISTANCE TO THE COLONY
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Distance to the colony along the example track of Figure 1
#   (BX592001001, Cory's shearwater, Veneguera), used in the panel of the
#   double hierarchical clustering. The second clustering uses the NSCD
#   (squared distance to the colony); the panel shows the distance, which
#   is easier to read. Colour from orange (near the colony) to blue (far).
#   The rest of Figure 1 is assembled in PowerPoint.
#   The panel is saved at its final size in Figure 1 (about 4 x 4 cm when the
#   figure is 17 cm wide), so the text keeps a readable size (7 pt). Insert it
#   in PowerPoint without scaling it (or scale all the figure together).
# Input:  output/full/Phenology_tracks.csv
# Output: output/full/plots/figure1/Figure1_colony_distance (PNG 300 dpi, PDF)
#         figures/Figure1_panel_colony_distance (PNG, PDF, TIFF)
# =============================================================================

pacman::p_load('tidyverse', 'lubridate')
source(file.path('functions', 'figure_style.R'))   # theme_paper(), save_fig()

id      <- 'BX592001001'
in_file <- file.path('output', 'full', 'Phenology_tracks.csv')
out_dir <- file.path('output', 'full', 'plots', 'figure1')
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Size of the panel in Figure 1 (cm)
panel_width  <- 4.2
panel_height <- 4.2

track <- read_csv(in_file, show_col_types = FALSE, lazy = TRUE) %>%
  mutate(ID = as.character(ID)) %>%
  filter(ID == id) %>%
  collect() %>%
  mutate(date = as.Date(date),
         dist_col = sqrt(R2n) / 1000)   # R2n = NSCD (km2); distance in 1000 km

# Month labels in English (first letter only), whatever the language of the
# computer
month_lab <- function(x) substr(month.abb[month(x)], 1, 1)

p <- ggplot(track, aes(date, dist_col, colour = dist_col)) +
  geom_line(linewidth = 0.5) +
  scale_colour_gradient(low = 'orange3', high = 'steelblue', guide = 'none') +
  scale_x_date(date_breaks = '1 month', labels = month_lab,
               expand = expansion(mult = 0.01)) +
  scale_y_continuous(breaks = seq(0, 10, 2),
                     expand = expansion(mult = c(0.03, 0.05))) +
  labs(x = NULL, y = 'Distance to colony (1000 km)') +
  theme_paper(base_size = 7) +
  theme(panel.grid.major.x = element_blank(),
        axis.text = element_text(size = 6.5, colour = 'grey20'),
        axis.ticks = element_line(linewidth = 0.3),
        axis.ticks.length = unit(1.5, 'pt'),
        panel.border = element_rect(colour = 'black', fill = NA,
                                    linewidth = 0.3),
        plot.margin = margin(3, 4, 2, 2))

save_fig(p, out_dir, 'Figure1_colony_distance',
         width = panel_width, height = panel_height,
         paper_name = 'Figure1_panel_colony_distance')

# The panel is small, so a PNG at 600 dpi is also saved to insert it in
# PowerPoint without loss of quality
ggsave(file.path('figures', 'Figure1_panel_colony_distance_600dpi.png'), p,
       width = panel_width, height = panel_height, units = 'cm', dpi = 600,
       bg = 'white')
cat('Figure saved in', out_dir, '\n')
