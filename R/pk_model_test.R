# ============================================================
# Theophylline PK model test
# One-compartment model with first-order absorption and elimination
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

dose <- 300                  # mg
bioavailability <- 1         # simplified oral bioavailability assumption
Vd <- 35                     # L, simplified apparent volume of distribution
half_life <- 8               # hours

ke <- calculate_ke(half_life)

ka_ir <- 1.2                 # h^-1, immediate-release apparent absorption rate
ka_er <- 0.25                # h^-1, extended-release apparent input/absorption rate

time <- seq(0, 48, by = 0.1)

# ------------------------------------------------------------
# 3. Simulate immediate-release and extended-release profiles
# ------------------------------------------------------------

ir_conc <- calculate_concentration(
  time = time,
  dose = dose,
  bioavailability = bioavailability,
  ka = ka_ir,
  ke = ke,
  Vd = Vd
)

er_conc <- calculate_concentration(
  time = time,
  dose = dose,
  bioavailability = bioavailability,
  ka = ka_er,
  ke = ke,
  Vd = Vd
)

pk_data <- data.frame(
  time = rep(time, 2),
  concentration = c(ir_conc, er_conc),
  formulation = rep(
    c("Immediate-release", "Extended-release"),
    each = length(time)
  )
)

# ------------------------------------------------------------
# 4. Calculate PK parameters
# ------------------------------------------------------------

ir_pk <- calculate_pk_parameters(time, ir_conc) %>%
  mutate(formulation = "Immediate-release")

er_pk <- calculate_pk_parameters(time, er_conc) %>%
  mutate(formulation = "Extended-release")

pk_summary <- bind_rows(ir_pk, er_pk) %>%
  select(formulation, Cmax, Tmax, AUC)

print(pk_summary)

# ------------------------------------------------------------
# 5. Plot concentration-time profile
# ------------------------------------------------------------

pk_plot <- ggplot(
  pk_data,
  aes(x = time, y = concentration, linetype = formulation)
) +
  geom_line(linewidth = 1) +
  geom_hline(yintercept = 5, linetype = "dashed") +
  geom_hline(yintercept = 10, linetype = "dashed") +
  geom_hline(yintercept = 20, linetype = "dashed") +
  labs(
    title = "Simulated Theophylline Concentration-Time Profiles",
    subtitle = "Immediate-release vs extended-release approximation",
    x = "Time after dose (hours)",
    y = "Plasma concentration (mcg/mL)",
    linetype = "Formulation"
  ) +
  theme_minimal()

print(pk_plot)

# ------------------------------------------------------------
# 6. Save output figure
# ------------------------------------------------------------

ggsave(
  filename = "figures/theophylline_ir_vs_er_pk_profile.png",
  plot = pk_plot,
  width = 8,
  height = 5,
  dpi = 300
)