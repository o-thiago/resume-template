---
name: role-cv
description: >-
  Creates a dedicated, ATS- and HR-optimized CV YAML for a specific job description,
  target role, or academic/research application based on the local master data/cv.yaml.
  Saves output to the git-ignored data/roles/<slug>.yaml directory and compiles
  PDFs into output/<slug>/. Use when the user asks to tailor, adapt, or create a
  CV/resume for a specific job, role, company, or research position.
---

# Role-Specific CV Generator Skill

Creates a tailored CV in `data/roles/<slug>.yaml` (git-ignored) derived from the local master `data/cv.yaml`, optimized for both automated Applicant Tracking Systems (ATS) and human reviewers (recruiters, hiring managers, or academic committees).

## Directory Layout

- **Master CV (input, local-only):** `data/cv.yaml`
- **Schema:** `data/cv.schema.json`
- **Role CVs (output, git-ignored):** `data/roles/<slug>.yaml`
- **Compiled PDFs (output, git-ignored):** `output/<slug>/{resume,curriculo}.pdf`

## Workflow

### 1. Read Source Material
1. Read `data/cv.yaml` (full master CV) and `data/cv.schema.json`.
2. Analyze the user's target description (job posting, internship, academic research call, scholarship, etc.) to extract:
   - Core technical keywords, tools, frameworks, and exact acronyms.
   - Primary responsibilities and domain focus (e.g., full-stack, backend, systems/infra, academic research).
   - Tone & audience (industry HR/engineering vs. academic/research committee).

### 2. Choose Output Filename
- Pick a clean, lowercase, hyphenated slug: `data/roles/<slug>.yaml` (e.g., `data/roles/backend-engineer.yaml`, `data/roles/academic-research.yaml`, `data/roles/acme-fullstack.yaml`).
- Start the file with the schema modeline pointing to the parent directory:
  ```yaml
  # yaml-language-server: $schema=../cv.schema.json
  ```

### 3. Tailor Content (ATS + HR Optimization)
**Strict truthfulness rule:** Never invent jobs, degrees, dates, projects, or skills not present in `data/cv.yaml`. Only reframe, prioritize, and condense real experience.

- **Summary (`summary`):** Rewrite to directly align with the target role in 3–4 concise sentences, incorporating the role's primary keywords naturally.
- **Experience (`experience`):**
  - Keep all relevant positions; condense or trim unrelated bullets to maintain scannability (aim for single-page density).
  - Lead each bullet with a strong action verb, concrete technology/method, and outcome.
  - Mirror exact terminology from the target description where accurate (e.g., "REST APIs", "CI/CD", "reproducible environments", "scientific dissemination").
  - For **academic/research** applications, emphasize research groups, publications, co-authorship, methodology, and presentations.
  - For **industry/engineering** roles, emphasize architecture, delivery, tooling, automation, and reliability.
- **Skills (`skills`):** Reorder categories and items so the highest-priority skills from the target description appear first.
- **Education & Certifications (`education`, `certifications`):** Keep accurate; prioritize academic honors/olympiads for research/internships and technical credentials for industry roles.
- **Bilingual (`en` and `pt`):** Populate both `en` and `pt` keys conforming to `data/cv.schema.json` so both `resume.pdf` and `curriculo.pdf` compile cleanly.

### 4. Validate & Compile PDFs
1. Verify all required fields from `data/cv.schema.json` are present under both `en` and `pt`.
2. Verify `git status` does **not** show `data/roles/<slug>.yaml` as untracked (it must remain git-ignored).
3. Compile all local CVs:
   ```bash
   nix run
   ```
   This outputs `output/<slug>/resume.pdf` and `output/<slug>/curriculo.pdf` (plus `output/full/`).

### 5. Report Back
Provide a brief summary of:
- Output YAML path (`data/roles/<slug>.yaml`) and PDF paths (`output/<slug>/{resume,curriculo}.pdf`).
- Key ATS keywords emphasized and major adjustments made relative to `data/cv.yaml`.
