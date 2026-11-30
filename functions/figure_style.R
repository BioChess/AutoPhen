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

# Save a figure as PNG (300 dpi), PDF and, optionally, TIFF (300 dpi, LZW
# compression). Sizes in cm.
#   paper_name  name of the figure in the manuscript (e.g. 'Figure2'). If
#               given, the figure is also saved in the folder 'figures' of the
#               repository (PNG and PDF are kept in GitHub; TIFF only on the
#               computer, because the files are large), with the TIFF.
save_fig <- function(p, dir, name, width = 17, height = 12, paper_name = NULL,
                     tiff = FALSE) {
  save_one <- function(path, ext) {
    if (ext == 'tif') {
      ggsave(path, p, width = width, height = height, units = 'cm', dpi = 300,
             device = 'tiff', compression = 'lzw', bg = 'white')
    } else if (ext == 'png') {
      ggsave(path, p, width = width, height = height, units = 'cm', dpi = 300,
             bg = 'white')
    } else {
      ggsave(path, p, width = width, height = height, units = 'cm')
    }
  }
  exts <- c('png', 'pdf', if (tiff) 'tif')
  for (e in exts) save_one(file.path(dir, paste0(name, '.', e)), e)
  if (!is.null(paper_name)) {
    dir.create('figures', showWarnings = FALSE)
    for (e in c('png', 'pdf', 'tif')) {
      save_one(file.path('figures', paste0(paper_name, '.', e)), e)
    }
  }
  invisible(p)
}
