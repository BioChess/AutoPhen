# =============================================================================
# COMMON STYLE OF THE FIGURES
# =============================================================================
# Author: Diego Vicente-Sastre
# Description: Theme, colours and saving function used by the figures of the
#   simulations, the sensitivity tests and the comparison with other methods,
#   so that all figures have the same style.
#   Size of the figures: width 17 cm (full page width of the journal) or less;
#   text size 9 pt at the final size; PNG (300 dpi) and PDF.
# =============================================================================

library(ggplot2)

# Colours
col_main  <- '#2a6f97'   # this workflow / main analysis
col_other <- 'grey55'    # other methods / other values of a parameter
col_dark  <- 'grey25'    # additional sensitivity tests, reference lines

# Theme: white background, black border, light major grid, white strips with
# bold text, legend at the bottom
theme_paper <- function(base_size = 9) {
  theme_bw(base_size = base_size) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = 'grey92', linewidth = 0.3),
          panel.border = element_rect(colour = 'black', fill = NA, linewidth = 0.4),
          strip.background = element_rect(fill = 'white', colour = 'black',
                                          linewidth = 0.4),
          strip.text = element_text(face = 'bold', size = rel(1),
                                    margin = margin(3, 3, 3, 3)),
          axis.title = element_text(size = rel(1)),
          axis.text = element_text(size = rel(0.9), colour = 'grey20'),
          legend.position = 'bottom',
          legend.title = element_text(face = 'bold', size = rel(1)),
          legend.text = element_text(size = rel(0.9)),
          legend.margin = margin(0, 0, 0, 0),
          plot.title = element_text(face = 'bold', size = rel(1.1)),
          plot.caption = element_text(size = rel(0.85), colour = 'grey30',
                                      hjust = 0),
          plot.caption.position = 'plot')
}

# Save a figure as PNG (300 dpi) and PDF. Sizes in cm.
save_fig <- function(p, dir, name, width = 17, height = 12) {
  ggsave(file.path(dir, paste0(name, '.png')), p, width = width,
         height = height, units = 'cm', dpi = 300, bg = 'white')
  ggsave(file.path(dir, paste0(name, '.pdf')), p, width = width,
         height = height, units = 'cm')
  invisible(p)
}
