# =============================================================================
# PREPARE THE DATASET FOR ZENODO
# =============================================================================
#
# Builds the files of the dataset that is deposited in Zenodo with the paper.
# It only reads the prepared full dataset (data/) and writes three CSV files
# and a README in output/zenodo/:
#
#   1. AutoPhen_seabird_positions.csv
#      GLS positions of the 166 seabird tracks analyzed in the paper
#      (Species, ID, DateTime_UTC, Latitude, Longitude).
#
#   2. AutoPhen_Calonectris_reference_dates.csv
#      Four main phenological dates of the 45 Calonectris tracks with dates of
#      the independent analysts: dates of the supervised reference (author)
#      and of the analysts (visual inspection, without this workflow).
#
#   3. AutoPhen_Calonectris_reference_positions.csv
#      Positions of the same 45 tracks with the class of the supervised
#      reference (B = breeding, mig1 / mig2 = post- and pre-breeding
#      migration, W = wintering).
#
# Inputs:  data/All_positions.csv, data/All_metadata.csv,
#          data/reference/CAL_tracks_supervised.csv,
#          data/reference/CAL_phen_supervised.csv,
#          data/reference/Phen_other_analysts.csv
# Outputs: output/zenodo/ (not shared in GitHub; upload it to Zenodo)
#
# Run from the root of the repository (AutoPhen.Rproj).
# =============================================================================

library(dplyr)
library(readr)

out_dir <- file.path('output', 'zenodo')
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Same functions as the sensitivity analysis, so the dates are the ones used
# in the paper (W_arr = arrival at the first wintering area,
# W_dep = departure from the last wintering area)
source(file.path('analyses', 'sensitivity', 'sensitivity_functions.R'))


# =============================================================================
# 1. POSITIONS OF THE 166 TRACKS ----
# =============================================================================

metadata <- read_csv(file.path('data', 'All_metadata.csv'),
                     show_col_types = FALSE, col_types = cols(geo_trip = 'c')) %>%
  select(ID = geo_trip, Species)

positions <- read_csv(file.path('data', 'All_positions.csv'),
                      show_col_types = FALSE,
                      col_types = cols(geo_trip = 'c', Date_Time = 'c')) %>%
  rename(ID = geo_trip, DateTime_UTC = Date_Time,
         Latitude = lat, Longitude = lon) %>%
  left_join(metadata, by = 'ID') %>%
  select(Species, ID, DateTime_UTC, Latitude, Longitude) %>%
  arrange(Species, ID, DateTime_UTC)

if (any(is.na(positions$Species))) stop('Some tracks are not in All_metadata.csv')

write_csv(positions, file.path(out_dir, 'AutoPhen_seabird_positions.csv'))
cat('Positions:', nrow(positions), 'positions of',
    n_distinct(positions$ID), 'tracks\n')
print(positions %>% distinct(Species, ID) %>% count(Species))


# =============================================================================
# 2. REFERENCE DATES OF THE 45 CALONECTRIS TRACKS ----
# =============================================================================

analysts_raw <- read_csv(file.path('data', 'reference', 'Phen_other_analysts.csv'),
                         show_col_types = FALSE,
                         col_types = cols(geo_trip = 'c')) %>%
  mutate(ID = geo_trip)

# Arrival at the colony estimated from the positions (code 0); the other
# arrivals were deduced from activity data or other birds, and were not used
analysts_info <- analysts_raw %>%
  transmute(ID, Analyst,
            B2_arr_from_positions = !is.na(Uncertain_BA_arr) & Uncertain_BA_arr == 0)

analyst_dates <- main_dates(analysts_raw) %>%
  rename_with(~ paste0(.x, '_analyst'), -ID)

author_dates <- read_csv(file.path('data', 'reference', 'CAL_phen_supervised.csv'),
                         show_col_types = FALSE, col_types = cols(ID = 'c')) %>%
  main_dates() %>%
  rename_with(~ paste0(.x, '_author'), -ID)

ref_dates <- analysts_info %>%
  left_join(metadata, by = 'ID') %>%
  left_join(author_dates, by = 'ID') %>%
  left_join(analyst_dates, by = 'ID') %>%
  select(Species, ID, Analyst,
         B1_dep_author, W_arr_author, W_dep_author, B2_arr_author,
         B1_dep_analyst, W_arr_analyst, W_dep_analyst, B2_arr_analyst,
         B2_arr_analyst_from_positions = B2_arr_from_positions) %>%
  arrange(Species, ID)

write_csv(ref_dates, file.path(out_dir, 'AutoPhen_Calonectris_reference_dates.csv'))
cat('\nReference dates:', nrow(ref_dates), 'tracks;',
    sum(!is.na(ref_dates$B1_dep_author)), 'with dates of the author;',
    n_distinct(ref_dates$Analyst), 'analyst codes\n')


# =============================================================================
# 3. SUPERVISED CLASSES OF THE POSITIONS OF THE 45 TRACKS ----
# =============================================================================

ref_positions <- read_csv(file.path('data', 'reference', 'CAL_tracks_supervised.csv'),
                          show_col_types = FALSE,
                          col_types = cols(ID = 'c', date = 'c')) %>%
  filter(ID %in% ref_dates$ID) %>%
  select(ID, DateTime_UTC = date, Class_author = Breed2) %>%
  inner_join(positions, by = c('ID', 'DateTime_UTC')) %>%
  select(Species, ID, DateTime_UTC, Latitude, Longitude, Class_author) %>%
  arrange(Species, ID, DateTime_UTC)

write_csv(ref_positions, file.path(out_dir, 'AutoPhen_Calonectris_reference_positions.csv'))
cat('Reference positions:', nrow(ref_positions), 'positions of',
    n_distinct(ref_positions$ID), 'tracks\n')
print(count(ref_positions, Class_author))


# =============================================================================
# 4. README OF THE DATASET ----
# =============================================================================

readme <- c(
  '# Dataset of "Automated detection of migration phenology: a segmentation and clustering method for tracking data"',
  '',
  'Positions of light-level geolocator (GLS) tracks of seabirds and reference',
  'phenological dates used to develop and test the AutoPhen workflow',
  '(code: https://github.com/BioChess/AutoPhen).',
  '',
  '## Files',
  '',
  '### AutoPhen_seabird_positions.csv',
  paste0('GLS positions of the ', n_distinct(positions$ID), ' seabird tracks analyzed in the paper (',
         nrow(positions), ' positions), after the pre-processing described in the paper',
         ' (calibration, twilight cleaning, SGAT threshold model with optimized tol,',
         ' and correction of the positions on colony days).'),
  '',
  '| Column | Description |',
  '|---|---|',
  '| Species | Scientific name |',
  '| ID | Track identifier (one annual migration cycle of one bird) |',
  '| DateTime_UTC | Date and time of the position (UTC, ISO 8601) |',
  '| Latitude | Latitude (decimal degrees, WGS84) |',
  '| Longitude | Longitude (decimal degrees, WGS84) |',
  '',
  '### AutoPhen_Calonectris_reference_dates.csv',
  paste0('Four main phenological dates of ', nrow(ref_dates), ' Calonectris tracks,',
         ' estimated by one of the authors with the supervised reclassification tool',
         ' (supervised reference) and by independent analysts by visual inspection',
         ' of the positions, without this workflow (TransEdit and Locator, BASTrak',
         ' software suite, British Antarctic Survey). Each track was analyzed by one',
         ' analyst; analysts are coded to keep them anonymous.'),
  '',
  '| Column | Description |',
  '|---|---|',
  '| Species | Scientific name |',
  '| ID | Track identifier (as in AutoPhen_seabird_positions.csv) |',
  '| Analyst | Code of the independent analyst (Unknown = not recorded) |',
  '| B1_dep_author, B1_dep_analyst | Departure from the breeding area |',
  '| W_arr_author, W_arr_analyst | Arrival at the first wintering area |',
  '| W_dep_author, W_dep_analyst | Departure from the last wintering area |',
  '| B2_arr_author, B2_arr_analyst | Arrival at the breeding area |',
  '| B2_arr_analyst_from_positions | TRUE if the analyst estimated the arrival at the breeding area from the positions; FALSE if it was deduced from other information (these arrivals were not used in the paper) |',
  '',
  'Dates are in YYYY-MM-DD format. NA = date not available.',
  '',
  '### AutoPhen_Calonectris_reference_positions.csv',
  'Positions of the same tracks with the class of the supervised reference.',
  '',
  '| Column | Description |',
  '|---|---|',
  '| Species, ID, DateTime_UTC, Latitude, Longitude | As in AutoPhen_seabird_positions.csv |',
  '| Class_author | B = breeding; mig1 = post-breeding migration; W = wintering; mig2 = pre-breeding migration |',
  '',
  '## Licence',
  'CC BY 4.0. Please cite the paper and this dataset.'
)
writeLines(readme, file.path(out_dir, 'README.md'))

cat('\nFiles written in', out_dir, ':\n')
print(list.files(out_dir))
