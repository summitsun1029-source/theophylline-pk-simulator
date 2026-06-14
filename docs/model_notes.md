# Model Notes

## Project

Data-Anchored Theophylline Extended-Release PK Simulator

## Purpose of This Document

This document explains the pharmacokinetic modelling logic used in the project.

The aim is to make the model transparent, reproducible and scientifically cautious. The simulator is designed for educational and portfolio purposes only. It is not intended for clinical dosing decisions.

---

# 1. Base Pharmacokinetic Model

## Model Type

The first version of this project uses a one-compartment pharmacokinetic model with first-order absorption and first-order elimination.

The model assumes that, after oral administration, the drug enters the systemic circulation through an absorption or input process and is eliminated from the body according to first-order kinetics.

## Concentration-Time Equation

The simplified oral one-compartment model is:

C(t) = [F × Dose × ka / Vd × (ka - ke)] × [e^(-ke × t) - e^(-ka × t)]

Where:

- C(t) = plasma concentration at time t
- F = bioavailability
- Dose = administered dose
- ka = apparent absorption or input rate constant
- ke = elimination rate constant
- Vd = apparent volume of distribution
- t = time after dose

## Elimination Rate Constant

The elimination rate constant is calculated from half-life:

ke = ln(2) / half-life

This means that a longer half-life gives a smaller ke and slower elimination.

---

# 2. Immediate-Release vs Extended-Release Simulation

## Script

R/pk_model_test.R

## Purpose

This script compares immediate-release and extended-release theophylline profiles using different apparent absorption/input rate constants.

## Assumption

Immediate-release and extended-release formulations are represented by different ka values.

In the first prototype:

- Immediate-release ka = 1.2 h^-1
- Extended-release ka = 0.25 h^-1

## Interpretation

A higher ka represents faster drug input into systemic circulation.

A lower apparent ka represents slower drug input, which approximates the behaviour of an extended-release formulation.

In the simulation, immediate-release formulation is expected to show:

- earlier Tmax
- higher Cmax
- faster rise in concentration

Extended-release formulation is expected to show:

- delayed Tmax
- lower Cmax
- smoother concentration-time profile
- more prolonged exposure

## Important Limitation

The lower ka used for extended-release formulation is an approximation.

Real modified-release behaviour depends on dissolution, gastrointestinal transit, food effects, formulation technology and patient physiology. Therefore, ka should be interpreted as an apparent input parameter rather than a true mechanistic release constant.

---

# 3. Patient Variability Simulation

## Script

R/patient_variability_test.R

## Purpose

This script explores how different half-life assumptions affect theophylline exposure after the same dose and formulation.

## Patient Profiles

Three virtual patient profiles are used:

- Fast clearance: half-life = 5.2 h
- Typical clearance: half-life = 8.3 h
- Slow clearance: half-life = 12.2 h

These values are used as approximate educational scenarios based on label-reported variability.

## Interpretation

The same dose can produce different concentration-time profiles depending on the patient’s elimination half-life.

A shorter half-life produces:

- faster decline in concentration
- lower overall exposure
- potentially shorter duration within the therapeutic range

A longer half-life produces:

- slower decline in concentration
- higher AUC
- greater risk of accumulation during repeated dosing

## Why This Matters

Theophylline has clinically important inter-patient variability. Age, smoking status, fever, heart failure, liver impairment and drug interactions can alter theophylline clearance.

Therefore, the project should not treat half-life as a fixed universal constant.

---

# 4. Multiple Dosing Simulation

## Script

R/multiple_dosing_test.R

## Purpose

This script simulates repeated extended-release theophylline dosing and compares:

- 300 mg every 12 hours
- 600 mg every 24 hours

## Modelling Logic

The concentration contribution from each dose is calculated separately and then added together.

Total concentration at each time point is the sum of concentration remaining from all previous doses.

## Interpretation

Multiple dosing can lead to accumulation if the next dose is administered before the previous dose has been sufficiently eliminated.

The q12h and q24h simulations help visualise:

- peak concentration
- trough concentration
- fluctuation between peak and trough
- accumulation pattern
- time spent within or outside the therapeutic window

## Trough Concentration

Trough concentration is estimated at the time immediately before the next dose.

Trough concentration is important because:

- if it is too low, therapeutic effect may not be maintained
- if it is too high, accumulation and toxicity risk may increase

---

# 5. Therapeutic Window

The model includes three reference concentration lines:

- 5 mcg/mL
- 10 mcg/mL
- 20 mcg/mL

These are used as educational reference thresholds.

In this project:

- 5 mcg/mL represents a lower reference threshold for possible pharmacological effect
- 10 mcg/mL represents a commonly discussed lower bound of the traditional therapeutic range
- 20 mcg/mL represents a threshold above which toxicity risk becomes more clinically concerning

These thresholds are used for visual interpretation only.

---

# 6. Model Boundaries

This project uses simplified modelling assumptions.

The current model does not include:

- real patient-level concentration data
- nonlinear clearance
- multi-compartment distribution
- active metabolites
- food-dependent absorption dynamics
- smoking effects
- liver disease effects
- heart failure effects
- drug-drug interactions
- individualised therapeutic drug monitoring
- Bayesian dose adjustment

The simulator is therefore an educational tool, not a clinical dosing tool.

---

# 7. Scientific Positioning

The value of this project is not that it creates a new clinical model.

The value is that it integrates:

- public drug-label data
- pharmacokinetic equations
- formulation science
- patient variability
- therapeutic window interpretation
- R-based modelling
- interactive scientific communication

The project demonstrates how a mature drug such as theophylline can be used as a case study for formulation-dependent pharmacokinetics and model-informed pharmaceutical thinking.