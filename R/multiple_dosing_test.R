# ============================================================
# Theophylline multiple dosing test
# Simulating q12h and q24h extended-release dosing profiles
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

calculate_single_dose_concentration <- function(time_after_dose, dose, bioavailability, ka, ke, Vd) {
  if (abs(ka - ke) < 1e-6) {
    return(rep(NA_real_, length(time_after_dose)))
  }
  
  concentration <- (bioavailability * dose * ka / (Vd * (ka - ke))) *
    (exp(-ke * time_after_dose) - exp(-ka * time_after_dose))
  
  concentration[time_after_dose < 0] <- 0
  
  return(concentration)
}

simulate_multiple_dosing <- function(time, dose, bioavailability, ka, ke, Vd, dosing_interval, number_of_doses) {
  total_concentration <- rep(0, length(time))
  dose_times <- seq(0, by = dosing_interval, length.out = number_of_doses)
  
  for (dose_time in dose_times) {
    time_after_dose <- time - dose_time
    
    dose_concentration <- calculate_single_dose_concentration(
      time_after_dose = time_after_dose,
      dose = dose,
      bioavailability = bioavailability,
      ka = ka,
      ke = ke,
      Vd = Vd
    )
    
    total_concentration <- total_concentration + dose_concentration
  }
  
  return(total_concentration)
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

calculate_trough <- function(time, concentration, dosing_interval, number_of_doses) {
  trough_times <- seq(
    from = dosing_interval,
    by = dosing_interval,
    length.out = number_of_doses - 1
  )
  
  trough_values <- sapply(trough_times, function(t_dose) {
    closest_index <- which.min(abs(time - t_dose))
    concentration[closest_index]
  })
  
  data.frame(
    trough_time = trough_times,
    trough_concentration = trough_values
  )
}

# ------------------------------------------------------------
# 2. Set base parameters
# ------------------------------------------------------------

dose <- 300
bioavailability <- 1
Vd <- 35
half_life <- 8.3
ke <- calculate_ke(half_life)

ka_er <- 0.25

time <- seq(0, 120, by = 0.1)

# ------------------------------------------------------------
# 3. Simulate q12h and q24h multiple dosing
# ------------------------------------------------------------

q12h_conc <- simulate_multiple_dosing(
  time = time,
  dose = dose,
  bioavailability = bioavailability,
  ka = ka_er,
  ke = ke,
  Vd = Vd,
  dosing_interval = 12,
  number_of_doses = 8
)

q24h_conc <- simulate_multiple_dosing(
  time = time,
  dose = 600,
  bioavailability = bioavailability,
  ka = ka_er,
  ke = ke,
  Vd = Vd,
  dosing_interval = 24,
  number_of_doses = 5
)

multiple_dosing_data <- data.frame(
  time = rep(time, 2),
  concentration = c(q12h_conc, q24h_conc),
  regimen = rep(
    c("300 mg q12h", "600 mg q24h"),
    each = length(time)
  )
)

# ------------------------------------------------------------
# 4. Calculate PK summaries
# ------------------------------------------------------------

q12h_pk <- calculate_pk_parameters(time, q12h_conc) %>%
  mutate(regimen = "300 mg q12h")

q24h_pk <- calculate_pk_parameters(time, q24h_conc) %>%
  mutate(regimen = "600 mg q24h")

pk_summary <- bind_rows(q12h_pk, q24h_pk) %>%
  select(regimen, Cmax, Tmax, AUC)

print(pk_summary)

q12h_trough <- calculate_trough(
  time = time,
  concentration = q12h_conc,
  dosing_interval = 12,
  number_of_doses = 8
) %>%
  mutate(regimen = "300 mg q12h")

q24h_trough <- calculate_trough(
  time = time,
  concentration = q24h_conc,
  dosing_interval = 24,
  number_of_doses = 5
) %>%
  mutate(regimen = "600 mg q24h")

trough_summary <- bind_rows(q12h_trough, q24h_trough)

print(trough_summary)

# ------------------------------------------------------------
# 5. Plot multiple dosing profiles
# ------------------------------------------------------------

multiple_dosing_plot <- ggplot(
  multiple_dosing_data,
  aes(x = time, y = concentration, linetype = regimen)
) +
  geom_line(linewidth = 1) +
  geom_hline(yintercept = 5, linetype = "dashed") +
  geom_hline(yintercept = 10, linetype = "dashed") +
  geom_hline(yintercept = 20, linetype = "dashed") +
  labs(
    title = "Theophylline Extended-Release Multiple Dosing Simulation",
    subtitle = "Comparison of 300 mg q12h and 600 mg q24h regimens",
    x = "Time (hours)",
    y = "Plasma concentration (mcg/mL)",
    linetype = "Dosing regimen"
  ) +
  theme_minimal()

print(multiple_dosing_plot)

# ------------------------------------------------------------
# 6. Save output figure
# ------------------------------------------------------------

ggsave(
  filename = "figures/theophylline_multiple_dosing.png",
  plot = multiple_dosing_plot,
  width = 8,
  height = 5,
  dpi = 300
)