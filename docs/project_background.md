# Project Background

## Project Title

Data-Anchored Theophylline Extended-Release PK Simulator

## Project Aim

This project aims to build an educational pharmacokinetic simulator for theophylline extended-release formulations using publicly available drug-label data.

The simulator is designed to visualise how formulation-related input rate, dosing interval and half-life variability can affect plasma concentration-time profiles, including Cmax, Tmax, AUC and trough concentration.

This project is not intended to provide clinical dosing recommendations.

## Why Theophylline?

Theophylline is a long-established methylxanthine bronchodilator historically used in asthma and chronic obstructive pulmonary disease.

Although its role has declined in modern Western clinical practice because of safety concerns, drug interactions and the availability of safer inhaled therapies, it remains a useful pharmacokinetic case drug.

Theophylline is suitable for this project because it has:

- a narrow therapeutic index
- clear therapeutic drug monitoring relevance
- formulation-dependent absorption
- significant inter-patient pharmacokinetic variability
- publicly available label-reported pharmacokinetic data
- continued relevance as a teaching example in clinical pharmacokinetics and pharmaceutics

## Main Clinical Context

The main clinical context of this project is Western asthma and COPD management.

In modern Western guidelines, theophylline is no longer a preferred first-line therapy. However, its historical importance, narrow therapeutic window and requirement for plasma concentration monitoring make it a valuable example for pharmacokinetic modelling.

## Comparative China Note

China will be discussed only as a comparative context.

The purpose is not to make this a China-focused market or clinical-use project. Instead, the China section will briefly compare how reimbursement, primary-care accessibility and safety monitoring may influence the continued visibility of theophylline or aminophylline in clinical practice.

## Modelling Approach

The first version of the simulator uses a one-compartment pharmacokinetic model with first-order absorption and first-order elimination.

Immediate-release and extended-release formulations are represented using different apparent absorption or input rate constants.

This is a simplified approximation. Real modified-release formulation behaviour may involve dissolution, gastrointestinal transit, food effects, individual physiology and formulation-specific release mechanisms.

## Educational Use Only

This simulator is for educational and portfolio purposes only.

It should not be used for individual patient dosing decisions, clinical monitoring or treatment planning.

Real theophylline dosing requires clinical judgement, therapeutic drug monitoring and consideration of patient-specific factors such as age, smoking status, liver function, heart failure, fever and drug interactions.

## Expected Final Output

The final project will include:

- a structured dataset extracted from public drug-label sources
- an R-based pharmacokinetic model prototype
- concentration-time curve visualisations
- Cmax, Tmax, AUC and trough concentration calculations
- sensitivity analysis for half-life variability
- comparison of immediate-release and extended-release profiles
- a static interactive website version using HTML, CSS and JavaScript
- a short background report and reference list