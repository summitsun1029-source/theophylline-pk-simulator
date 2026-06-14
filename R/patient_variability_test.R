# ============================================================
# Theophylline patient variability test
# Simulating fast, typical and slow clearance profiles
# ============================================================

library(ggplot2)
library(dplyr)
library(pracma)
library(readr)

# ------------------------------------------------------------
# 1. Define PK functions
# ------------------------------------------------------------

calculate_ke <- function(half_life) {
  log(2) / half_life
}

calculate_concentration <- function(time, dose, bioavailability, ka, ke, Vd) {
  if (abs(ka - ke) < 1e-6) {
    return(rep(NA_real_, length(time)))
  }
  
  concentration <- (bioavailability * dose * ka / (Vd * (ka - ke))) *
    (exp(-ke * time) - exp(-ka * time))
  
  return(concentration)
}

calculate_pk_parameters <- function(time, concentration) {
  valid_data <- data.frame(
    time = time,
    concentration = concentration
  ) %>%
    filter(!is.na(concentration))
  
  cmax <- max(valid_data$concentration)
  tmax <- valid_data$time[which.max(valid_data$concentration)]
  auc <- pracma::trapz(valid_data$time, valid_data$concentration)
  
  data.frame(
    Cmax = cmax,
    Tmax = tmax,
    AUC = auc
  )
}

# ------------------------------------------------------------
# 2. Set base parameters
# ------------------------------------------------------------

dose <- 300
bioavailability <- 1
Vd <- 35
ka_er <- 0.25

time <- seq(0, 48, by = 0.1)

patient_profiles <- data.frame(
  patient_type = c(
    "Fast clearance",
    "Typical clearance",
    "Slow clearance"
  ),
  half_life = c(5.2, 8.3, 12.2)
)

# ------------------------------------------------------------
# 3. Simulate each patient profile
# ------------------------------------------------------------

simulation_list <- list()
summary_list <- list()

for (i in seq_len(nrow(patient_profiles))) {
  
  current_patient <- patient_profiles$patient_type[i]
  current_half_life <- patient_profiles$half_life[i]
  current_ke <- calculate_ke(current_half_life)
  
  current_conc <- calculate_concentration(
    time = time,
    dose = dose,
    bioavailability = bioavailability,
    ka = ka_er,
    ke = current_ke,
    Vd = Vd
  )
  
  simulation_list[[i]] <- data.frame(
    time = time,
    concentration = current_conc,
    patient_type = current_patient,
    half_life = current_half_life
  )
  
  current_pk <- calculate_pk_parameters(time, current_conc) %>%
    mutate(
      patient_type = current_patient,
      half_life = current_half_life
    )
  
  summary_list[[i]] <- current_pk
}

variability_data <- bind_rows(simulation_list)

variability_summary <- bind_rows(summary_list) %>%
  select(patient_type, half_life, Cmax, Tmax, AUC)

print(variability_summary)

# ------------------------------------------------------------
# 4. Plot patient variability
# ------------------------------------------------------------

variability_plot <- ggplot(
  variability_data,
  aes(x = time, y = concentration, linetype = patient_type)
) +
  geom_line(linewidth = 1) +
  geom_hline(yintercept = 5, linetype = "dashed") +
  geom_hline(yintercept = 10, linetype = "dashed") +
  geom_hline(yintercept = 20, linetype = "dashed") +
  labs(
    title = "Theophylline PK Variability Simulation",
    subtitle = "Same dose and formulation, different half-life assumptions",
    x = "Time after dose (hours)",
    y = "Plasma concentration (mcg/mL)",
    linetype = "Patient profile"
  ) +
  theme_minimal()

print(variability_plot)

# ------------------------------------------------------------
# 5. Save output figure
# ------------------------------------------------------------

ggsave(
  filename = "figures/theophylline_patient_variability.png",
  plot = variability_plot,
  width = 8,
  height = 5,
  dpi = 300
)