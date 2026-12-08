# Stroke Screening Programme: Identifying Who to Screen First

*Project report | December 2026 | Prepared by: Benard Nku Besong*

*Data: healthcare-dataset-stroke-data (5,110 patients) | Tools: SQL Server for cleaning and analysis, Power BI for the dashboard*

## 1. Executive summary

- A hospital network wants to know which patient characteristics are most associated with stroke, so it can decide who to screen first.
- Stroke is rare in this dataset (249 of 5,110 patients, 4.87%), so groups were compared by stroke rate and not by counts. Only 3 strokes occurred below age 35, so the main analysis covers the 3,265 patients aged 35 and over (246 strokes, 7.53%).
- **Age is the clearest pattern:** 2.29% for ages 35 to 54, 7.62% for 55 to 69 and 17.75% for 70 and over.
- **Hypertension, heart disease and high glucose (126 mg/dL and above)** are linked to higher rates, although part of each gap reflects age. BMI, smoking status, work type, gender, residence and marital status showed no consistent pattern once age was considered.
- **Recommendation:** screen seniors (70+) first, using hypertension and high glucose to order the queue; then older adults (55 to 69) with heart disease or glucose of 200+; middle-aged adults last.
- These results show association in hospital records, not proof of cause.

## 2. Problem and approach

The hospital network is designing a stroke screening programme and needs to know who to screen first.

- **Outcome:** the stroke flag (1 = the patient had a stroke). Every comparison uses the **stroke rate**: strokes ÷ patients in the group.
- **Population:** each row is one patient (5,110 patients, 12 fields). Hospital records are not a random sample of the public, so the rates describe this dataset only.
- **Why rates, not counts:** stroke is rare, and a large group will always have more strokes. For example, Private workers had 149 strokes against 65 for the self-employed, yet the self-employed rate was higher (7.94% vs 5.09%).

## 3. Data preparation

| Issue | What was found | Treatment |
| --- | --- | --- |
| Duplicates | None, checked by patient id | No rows removed |
| Text spacing | Possible extra spaces in text fields | Trimmed |
| Missing BMI | 181 of 4,254 adults had no BMI | Kept as its own group and not filled in, because their stroke rate was very different (21.55% vs about 5.8% for adults) |
| 'Unknown' smoking status | 1,544 patients, including about 80% of under-18s (682 of 856) | Kept as its own group, not merged with non-smokers; also analysed for adults only |
| Very small groups | 'Never\_worked', the 'children' work type, Underweight adults (38 patients, 1 stroke) and middle-aged patients with heart disease (35 patients, 0 strokes) | Excluded from comparisons or flagged as unreliable |
| BMI entry error | The BMI column was overwritten with glucose values during cleaning | Restored from the original import by patient id and checked against realistic BMI values |

**Bands created**

- **Age groups:** Infant (under 1), Child (1 to 12), Teen (13 to 17), Young Adult (18 to 34), Middle-Aged Adult (35 to 54), Older Adult (55 to 69) and Senior (70+). Decimal ages such as 0.08 are babies and were kept.
- **Glucose (mg/dL):** Under 100, 100 to 125.99, 126 to 199.99 and 200+. The data does not say whether glucose was measured fasting or after a meal, so the bands are descriptive and the 126 to 199.99 band is ambiguous.
- **BMI:** Underweight (below 18.5), Healthy Weight (18.5 to 24.9), Overweight (25 to 29.9), Obese (30+) and BMI not recorded. These are adult cut-offs.

**Populations used:** all patients (5,110 patients, 249 strokes, 4.87%); adults 18+ (4,254 patients, 247 strokes, about 5.8%), used where BMI cut-offs apply; and patients 35+ (3,265 patients, 246 strokes, 7.53%), the main population.

## 4. Findings (patients aged 35 and over)

### 4.1 One factor at a time

| Factor | Group | Patients | Strokes | Stroke rate |
| --- | --- | --- | --- | --- |
| Age | Middle-Aged (35 to 54) | 1,486 | 34 | 2.29% |
| Age | Older Adult (55 to 69) | 1,024 | 78 | 7.62% |
| Age | Senior (70+) | 755 | 134 | 17.75% |
| Hypertension | No | 2,786 | 180 | 6.46% |
| Hypertension | Yes | 479 | 66 | 13.78% |
| Heart disease | No | 2,992 | 199 | 6.65% |
| Heart disease | Yes | 273 | 47 | 17.22% |
| Glucose | Under 100 | 1,879 | 109 | 5.80% |
| Glucose | 100 to 125.99 | 589 | 37 | 6.28% |
| Glucose | 126 to 199.99 | 385 | 44 | 11.43% |
| Glucose | 200+ | 412 | 56 | 13.59% |
| BMI | Underweight | 26 | 1 | 3.85% |
| BMI | Healthy Weight | 533 | 35 | 6.57% |
| BMI | Overweight | 1,032 | 74 | 7.17% |
| BMI | Obese | 1,520 | 97 | 6.38% |
| BMI | Not recorded | 154 | 39 | 25.32% |
| Smoking | Never smoked | 1,316 | 90 | 6.84% |
| Smoking | Formerly smoked | 746 | 70 | 9.38% |
| Smoking | Smokes | 574 | 41 | 7.14% |
| Smoking | Unknown | 629 | 45 | 7.15% |
| Work type | Government job | 554 | 33 | 5.96% |
| Work type | Private | 1,967 | 148 | 7.52% |
| Work type | Self-employed | 744 | 65 | 8.74% |

- **Clear gaps:** age, hypertension, heart disease and glucose of 126 and above.
- **No steady pattern:** BMI, smoking and work type. The rate does not rise with BMI, and current smokers are close to never smokers.
- **BMI not recorded (25.32%)** is a small group and a data-quality flag, not a risk factor. A missing BMI cannot cause a stroke; it more likely reflects how records were kept.

### 4.2 Factors combined with age

Rates are shown with patient counts in brackets.

| Age group | No hypertension | Hypertension | No heart disease | Heart disease |
| --- | --- | --- | --- | --- |
| Middle-Aged (35 to 54) | 1.92% (1,354) | 6.06% (132) | 2.34% (1,451) | 0% (35) |
| Older Adult (55 to 69) | 7.06% (864) | 10.63% (160) | 6.32% (934) | 21.11% (90) |
| Senior (70+) | 16.37% (568) | 21.93% (187) | 17.46% (607) | 18.92% (148) |

- **Hypertension** is linked to a higher rate in every age group, by about 4 to 6 percentage points.
- **Heart disease** shows a large gap in older adults (21.11% vs 6.32%) but not clearly in seniors (18.92% vs 17.46%). The 35 middle-aged patients with heart disease had no strokes, which is too few to judge.

| Age group | Under 100 | 100 to 125.99 | 126 to 199.99 | 200+ |
| --- | --- | --- | --- | --- |
| Middle-Aged (35 to 54) | 2.22% (899) | 1.86% (322) | 3.68% (163) | 1.96% (102) |
| Older Adult (55 to 69) | 4.95% (586) | 9.03% (155) | 9.52% (126) | 14.65% (157) |
| Senior (70+) | 15.23% (394) | 15.18% (112) | 27.08% (96) | 20.26% (153) |

- **Glucose:** among older adults the rate rises steadily with glucose. Among seniors it is highest at 126 to 199.99 (27.08%) and 200+ (20.26%), against about 15% below 126. Middle-aged patients show no clear pattern and have only 2 to 20 strokes per band.
- **Gaps that shrink with age:** former smokers' higher crude rate (9.38%) largely reflects their older age mix, and the self-employed higher rate does too (41% of self-employed patients are seniors, against 18% of Private and 16% of Government workers).

### 4.3 Other factors checked

- **Gender:** male and female rates are similar and neither is higher in every age group (Middle-Aged 1.76% vs 2.61%, Older Adult 9.37% vs 6.19%, Senior 17.97% vs 17.59%).
- **Residence:** Urban 8.06% and Rural 6.99%, a gap of about 1 percentage point that is small enough to be chance.
- **Marital status:** ever married 7.41% (2,954 patients) and never married 8.68% (311 patients), also a small gap.

## 5. Dashboard

A Power BI dashboard, *Healthcare Stroke Insights*, presents the results for patients aged 35 and over. It has cards for Total Patients (3,265), Stroke Cases (246) and Stroke Rate (7.53%), bar charts of stroke rate by glucose band, by hypertension and heart disease, by age group and by work type, and slicers for age group, smoking status, heart disease and hypertension.

&#91;![alt text](Dashboard-screenshot.png)

## 6. Screening recommendations

| Group (patients 35+) | Patients | Share of patients | Share of strokes | Stroke rate |
| --- | --- | --- | --- | --- |
| Seniors (70+) | 755 | 23% | 54% | 17.75% |
| Hypertension | 479 | 15% | 27% | 13.78% |
| Heart disease | 273 | 8% | 19% | 17.22% |
| Glucose 126 and above | 797 | 24% | 41% | 12.55% |

1. **Seniors (70+) first.** They are 23% of patients but 54% of strokes (134 of 246). Within seniors, the highest rates are glucose 126 to 199.99 (27.08%), hypertension (21.93%) and glucose 200+ (20.26%), so these checks can order the queue.
2. **Older adults (55 to 69) with heart disease** (21.11%, 90 patients) **or glucose of 200+** (14.65%, 157 patients).
3. **Middle-aged adults (35 to 54) last.** Their rate is 2.29%, and even with hypertension (6.06%, 132 patients) it stays below the 35+ average of 7.53%.

These factors should set the order of screening and should not exclude anyone: most strokes occurred in patients without hypertension (about 73%) or without heart disease (about 81%).

**Data improvements:** record whether glucose was measured fasting or after a meal, complete BMI and smoking status, and record when each measurement was taken relative to any stroke.

## 7. Why these findings show association, not cause

A higher rate in a group means its patients were more likely to have had a stroke. That helps decide who to screen, but it does not show that the factor causes stroke or that treating it would prevent strokes.

- **Observational records.** The stroke flag has no date, so we cannot tell whether a factor came before the stroke or after it.
- **Age mixes with other factors.** Hypertension, heart disease, smoking history and work type are linked to age, and several gaps shrank or disappeared within age groups. Age may explain part of the remaining gaps too.
- **Unmeasured factors** such as diet, medication, family history and exercise are not in the data.
- **Measurement limits.** Glucose test type is unknown, and BMI is missing for some patients.
- **Small groups** give unstable rates, and the data comes from hospital patients, who may not represent the wider population.

## 8. Conclusion

Age is the strongest guide to who to screen first, with hypertension, heart disease and high glucose helping to rank patients within each age group. A programme that starts with seniors and uses these three checks would reach more than half of the strokes in this data from under a quarter of the 35+ patients. These findings are associations, and should be confirmed with further data before they are treated as causes.
