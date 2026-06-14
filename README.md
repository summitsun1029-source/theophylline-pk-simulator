# Data-Anchored Theophylline Extended-Release PK Simulator

## Overview

This project is an educational pharmacokinetic modelling and visualisation project based on theophylline extended-release formulations.

The aim is to demonstrate how formulation-related input rate, dosing interval and half-life variability can influence theophylline plasma concentration-time profiles.

The project uses publicly available drug-label data as a reference anchor and implements simplified pharmacokinetic simulations in R.

This project is for educational and portfolio purposes only. It is not intended for clinical dosing decisions.

---

## Why Theophylline?

Theophylline is a long-established methylxanthine bronchodilator historically used in asthma and chronic obstructive pulmonary disease.

Although its role has declined in modern Western clinical practice because of safety concerns, drug interactions and the availability of safer inhaled therapies, it remains a valuable pharmacokinetic case drug because it has:

- a narrow therapeutic index
- therapeutic drug monitoring relevance
- formulation-dependent absorption
- substantial inter-patient variability
- publicly available label-reported pharmacokinetic data

---

## Project Features

The current R prototype includes three modelling modules:

### 1. Immediate-Release vs Extended-Release Simulation

Script:

```text
R/pk_model_test.R