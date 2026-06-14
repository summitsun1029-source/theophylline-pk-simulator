# Source Notes

This file records the sources used for the theophylline PK simulator project.

The purpose is to make sure that the pharmacokinetic data, clinical context and safety interpretation can be traced back to reliable public sources.

---

## Source 1: DailyMed Theophylline Extended-Release Label

Region: United States

Source type: Drug label / prescribing information

Use in project:
- Extract label-reported pharmacokinetic data
- Anchor the immediate-release and extended-release PK simulation
- Support therapeutic window interpretation
- Support discussion of half-life variability and toxicity risk

Useful information to extract:
- Immediate-release reference Cmax and Tmax
- Extended-release Cmax and Tmax
- Fed versus fasted PK data
- Multiple-dose q12h and q24h data
- Cmin / trough concentration
- Mean half-life and half-life range
- Therapeutic concentration range
- Toxicity threshold
- Factors affecting theophylline clearance

Data currently entered in CSV:
- Immediate-release single-dose reference
- Extended-release 450 mg single-dose data
- Extended-release 300 mg fasted and fed data
- Extended-release 300 mg q12h steady-state data
- Extended-release 600 mg q24h steady-state data

How this source supports the project:
This source provides aggregate pharmacokinetic data that can be used to anchor the educational PK model. The simulator will not be used for clinical dosing decisions.

To verify later:
- Exact label URL
- Exact product name
- Exact wording of the PK section
- Exact therapeutic concentration range
- Exact toxicity warning language

---

## Source 2: UK SmPC for Theophylline Prolonged-Release Tablets

Region: United Kingdom / Europe

Source type: Summary of Product Characteristics

Use in project:
- Describe European/UK clinical use
- Check dose forms and prolonged-release administration instructions
- Support the explanation that modified-release formulations should not be crushed or chewed
- Support the need for monitoring plasma theophylline concentrations

Useful information to extract:
- Indications
- Adult dosing
- Therapeutic concentration range
- Administration instructions
- Monitoring requirements
- Warnings and adverse effects

To verify later:
- Product name
- Manufacturer / marketing authorisation holder
- Exact dose instructions
- Exact monitoring recommendations

---

## Source 3: GINA Asthma Guideline

Region: International / Western clinical context

Source type: Clinical guideline

Use in project:
- Explain why theophylline is no longer a preferred therapy in modern asthma management
- Provide clinical background for the decline of oral theophylline

Useful information to extract:
- Current recommendation status of oral theophylline
- Safety concerns
- Comparison with inhaled therapies

To verify later:
- Guideline year
- Exact wording
- Whether oral theophylline is not recommended or only rarely used

---

## Source 4: GOLD COPD Guideline

Region: International / Western clinical context

Source type: Clinical guideline

Use in project:
- Explain theophylline's limited role in modern COPD management
- Provide context for why inhaled bronchodilators are preferred

Useful information to extract:
- Role of methylxanthines in COPD
- Adverse effect concerns
- Current treatment hierarchy

To verify later:
- Guideline year
- Exact wording on theophylline or methylxanthines

---

## Source 5: NICE / UK Clinical Knowledge Summary

Region: United Kingdom

Source type: Clinical guidance

Use in project:
- Support monitoring discussion
- Identify patients who need extra caution
- Discuss drug interactions and conditions affecting theophylline levels

Useful information to extract:
- Monitoring recommendations
- Caution in elderly patients
- Caution in heart failure, liver impairment, fever or interacting medicines

To verify later:
- Exact page title
- Exact clinical warning language

---

## Source 6: China Comparative Context

Region: China

Source type:
- National medical insurance catalogue
- NMPA safety notice
- Chinese asthma / COPD guideline if used

Use in project:
- Provide a short comparative note only
- Explain why theophylline and aminophylline may remain more visible in China
- Discuss reimbursement, primary-care accessibility and safety warning context

Important boundary:
China is not the main focus of this project. It will be used only as a comparative note against the Western clinical context.

Useful information to extract:
- Whether theophylline / aminophylline are included in national reimbursement lists
- NMPA warning or label revision for aminophylline injection
- Chinese guideline position if needed

To verify later:
- Exact document name
- Year
- Drug category
- Relevant warning language