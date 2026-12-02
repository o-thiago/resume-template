---
name: linkedin-sync
description: >-
  Syncs resume changes from data/cv.yaml to the user's LinkedIn profile (https://linkedin.com/in/thiagomacedomendes).
  Atomically detects changes using git diff, and applies updates section-by-section via manual UI interaction
  on the profile page (never navigating directly to form URLs) to conserve tokens and prevent LinkedIn rejections.
  Use when the user asks to sync, update, or push resume data to LinkedIn.
---

# LinkedIn Profile Sync Skill

This skill synchronizes resume updates from `data/cv.yaml` (the single source of truth in this repository) to the user's LinkedIn profile:
- **Profile URL:** `https://www.linkedin.com/in/thiagomacedomendes/`
- **Supported Languages:** Brazilian Portuguese (`pt`) and English (`en`)

---

## 1. Core Principles

### A. Atomic Updates via `git diff` (Token & Execution Efficiency)
- **Do not sync the whole profile unconditionally.**
- Determine what changed by inspecting the git diff on `data/cv.yaml`:
  ```bash
  # Check uncommitted changes:
  git diff data/cv.yaml

  # Or check changes between commits (e.g., HEAD~1..HEAD):
  git diff HEAD~1..HEAD data/cv.yaml
  ```
- Map the diff to specific LinkedIn sections:
  - `summary` / `summary_title` $\rightarrow$ **About (Sobre)**
  - `experience` (specific entry) $\rightarrow$ **Experience (Experiência)**
  - `education` (specific entry) $\rightarrow$ **Education (Formação acadêmica)**
  - `skills` $\rightarrow$ **Skills (Competências)**
  - `certifications` $\rightarrow$ **Licenses & Certifications (Licenças e certificados)**
  - `headline` or intro details $\rightarrow$ **Intro / Headline (Título)**
- **Only touch sections that actually changed.** Unchanged sections must be skipped completely.

### B. Manual UI Interaction Only (No Direct Form URLs)
- **LinkedIn rejects or ignores direct navigation to internal modal form URLs** (e.g. `/edit/intro/` or `/details/experience/edit/forms/<id>/`).
- **Always interact via the profile UI**:
  1. Navigate to the base profile: `https://www.linkedin.com/in/thiagomacedomendes/`.
  2. Scroll to the target section.
  3. Click the section or item's edit button (pencil icon).
  4. Fill or replace the relevant form fields.
  5. Click **Save** (`Salvar`).
  6. Confirm the modal closes before proceeding to the next change.

---

## 2. Synchronization Workflow

### Step 1: Detect Diff Atomically
Run `git diff` on `data/cv.yaml` to extract the delta. For each modified section:
- Note the affected language (`pt` or `en`).
- Extract the exact text, title, date range, and bullet points.

### Step 2: Invoke the `browser` Subagent
Delegate the manual browser interactions to the `browser` subagent with a concise, targeted prompt containing **only** the delta:
- Target profile URL: `https://www.linkedin.com/in/thiagomacedomendes/`
- Specific sections to modify.
- Explicit instruction: **"Do not use direct form URLs. Click the edit pencil icons on the profile page, edit the text, and click Save."**

### Step 3: Handle Multi-Language Profiles
If the profile has multiple languages (e.g., Primary PT-BR, Secondary EN-US):
- Apply the `pt:` changes while on the primary profile view.
- Switch to or open the secondary profile view in LinkedIn and apply the `en:` changes.

### Step 4: Verification & Feedback
- Verify that the updated section reflects the changes on the profile.
- Report back to the user with an atomic summary of updated sections.
