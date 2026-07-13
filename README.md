# 🏥 Medical Patient Engagement Platform

Salesforce Marketing Cloud | Journey Builder | Automation Studio | AMPscript | SQL | CloudPages

# Medical Patient Engagement Platform

> **⚠️ FICTIONAL PORTFOLIO PROJECT**
> This repository is a **fictional, non-production portfolio project** created solely to demonstrate Salesforce Marketing Cloud (SFMC) architecture and development skills. It does **not** represent any real healthcare organization, real patients, real clinical data, or a real deployed system. All data, names, identifiers, and business logic are synthetic and for demonstration purposes only. Nothing in this repository should be used for actual patient communication, clinical decision-making, or regulatory compliance purposes.

---

## Project Overview

The **Medical Patient Engagement Platform** is a Salesforce Marketing Cloud solution architected for a fictional multi-location healthcare provider, **Meridian Health Partners**. The platform demonstrates how SFMC can be used to orchestrate secure, personalized, and compliant patient communications across the full patient lifecycle — from onboarding through ongoing preventive care.

This repository showcases an end-to-end SFMC implementation including data model design, SQL-based audience segmentation, AMPscript personalization, server-side scripting, transactional CloudPages, and a reusable Content Builder component library — all built to enterprise coding standards.

## Business Problem

Meridian Health Partners (fictional) struggles with:

- **Fragmented communication** — appointment reminders, prescription alerts, and wellness content are sent from disconnected systems, leading to inconsistent patient experiences.
- **High no-show rates** — patients miss appointments due to inadequate, non-personalized reminders sent too far in advance (or not at all).
- **Low preventive care adherence** — patients fall behind on annual checkups and vaccinations because there is no automated, data-driven reminder cadence.
- **Prescription non-adherence** — refill reminders are manual and inconsistent, contributing to gaps in medication adherence.
- **Poor preference management** — patients have no self-service way to manage communication channels or opt out of specific message types, creating compliance risk.
- **Generic, unpersonalized content** — newsletters and reminders are static and do not reflect the individual patient's care history or preferences.
- **Manual, error-prone profile updates** — patients cannot securely update their own contact/profile information, creating data quality issues in downstream systems.

## Solution Overview

The platform uses **Salesforce Marketing Cloud** as the central patient communication hub, integrated conceptually with a fictional Electronic Health Record (EHR) system that feeds Data Extensions via automated imports. SFMC orchestrates:

1. **Data Extensions** model patients, appointments, preferences, prescriptions, vaccinations, and newsletter subscriptions in a normalized, relational structure.
2. **SQL Query Activities** segment audiences (e.g., "patients with appointments in 48 hours", "patients overdue for annual checkup") on an automated schedule.
3. **AMPscript** personalizes every message using live Data Extension lookups (name, next appointment, medication status, vaccination due dates).
4. **Emails** built in Content Builder use a shared template/block library for consistent branding, accessibility, and dark-mode support.
5. **CloudPages** provide secure, self-service patient registration, profile updates, appointment confirmation, and newsletter signup — backed by SSJS server-side logic and form validation.
6. **SSJS** handles secure REST callouts (OAuth), Data Extension CRUD operations, WSProxy SOAP calls, and reusable utility/logging functions.
7. **Send Logging** (`Send_Log` Data Extension) captures every send for auditability and reporting.

## Features

- ✅ Automated **appointment reminders** (72-hour, 24-hour, and 2-hour cadences)
- ✅ **Welcome email** journey triggered on new patient registration
- ✅ **Annual health check reminders** based on last visit date
- ✅ **Vaccination reminders** driven by immunization schedules
- ✅ **Prescription refill reminders** based on days-supply-remaining calculations
- ✅ **Health tips newsletter** with dynamic, personalized content blocks
- ✅ **Patient preference center** (channel opt-in/out, topic subscriptions, frequency)
- ✅ **Personalized email content** using AMPscript + Data Extension lookups
- ✅ **Secure patient profile updates** via authenticated CloudPages + SSJS
- ✅ **Birthday engagement** email
- ✅ **Send logging & monthly engagement reporting**
- ✅ Fully **responsive, accessible, dark-mode-aware** email templates

## Salesforce Marketing Cloud Components Used

| Component | Usage in this Project |
|---|---|
| **Data Extensions** | Core relational data model (patients, appointments, prescriptions, vaccinations, preferences, subscribers, send log) |
| **SQL Query Activities** | Scheduled audience segmentation and reporting queries |
| **Automation Studio** (conceptual) | Documented automation cadence for each query/send (described in SQL headers) |
| **AMPscript** | Dynamic personalization, conditional content, data lookups/updates, redirects |
| **Content Builder** | Reusable templates, content blocks, and email assets |
| **Guide Template Language (GTL)** patterns | Modular slot-based email templates |
| **CloudPages** | Patient registration, profile update, appointment confirmation, newsletter signup, thank-you page |
| **Server-Side JavaScript (SSJS)** | OAuth authentication, REST callouts, DE CRUD, WSProxy, JSON handling, logging, error handling |
| **Journey Builder** (conceptual) | Referenced as the orchestration layer for welcome series and reminder cadences |
| **Data Extension Retention Policies** | Applied per compliance/PHI-minimization best practices |

## Folder Structure

```
medical-patient-engagement/
├── README.md                     # This file
├── ampscript/                    # Reusable AMPscript snippets (.ampscript)
├── cloudpages/                   # CloudPages (HTML/CSS/Bootstrap/AMPscript/SSJS)
├── content-builder/              # Templates, content blocks, reusable components
├── data-extensions/              # DE schemas (JSON) + data model documentation
├── emails/                       # Responsive HTML email templates
├── sql/                          # Commented SQL Query Activities
└── ssjs/                         # Server-side JavaScript examples
```

### Folder Details

- **`data-extensions/`** — One JSON schema file per Data Extension plus a `README.md` documenting fields, datatypes, primary keys, relationships, and retention policy for the full data model.
- **`sql/`** — Ten production-quality, fully commented SQL Query Activities used for segmentation and reporting.
- **`emails/`** — Eight fully responsive, accessible, dark-mode-compatible HTML emails with inline CSS and AMPscript personalization, designed for Content Builder's HTML paste/import workflow.
- **`ampscript/`** — Ten reusable, heavily commented AMPscript snippets covering personalization, data operations, and utility patterns.
- **`ssjs/`** — Production-quality Server-Side JavaScript examples: OAuth, REST callouts, DE CRUD, WSProxy, JSON parsing, logging, and error handling.
- **`cloudpages/`** — Five secure, validated CloudPages built with Bootstrap, AMPscript, and SSJS.
- **`content-builder/`** — Reusable templates and modular content blocks that power the email library.

## Coding Standards Applied

- **Naming convention**: `[Domain]_[Entity]_[Purpose]` (e.g., `Patient_Master`, `Appointment_Reminder_72HR.html`)
- **Modular design**: Content blocks and AMPscript snippets are built once and reused across all sends
- **Defensive scripting**: Every AMPscript/SSJS block includes null-checks and error handling
- **Comments**: Every SQL, AMPscript, and SSJS file is commented line-by-line for maintainability
- **Accessibility**: All emails use semantic HTML, alt text, sufficient color contrast, and scalable fonts
- **Data minimization**: Retention policies defined per Data Extension in line with PHI-handling best practices

---

*Fictional project by a Salesforce Marketing Cloud Solution Architect portfolio. No real patient data, real organization, or production system is represented.*
