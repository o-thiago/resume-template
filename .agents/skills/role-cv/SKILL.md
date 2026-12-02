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

- **Master CV (input, local-only):** `data/cv.yaml` — complete generalist archive (may span 2 pages; condense items into grouped categories instead of deleting history).
- **Sub-Master CVs (base templates, git-ignored):**
  - `data/roles/pibic.yaml` — Academic research / Iniciação Científica (PIBIC).
  - `data/roles/internacional.yaml` — International remote software engineering roles (US/EU, 1-page).
  - `data/roles/estagio-nacional.yaml` — Brazilian dev/tech internships (1-page).
- **Schema:** `data/cv.schema.json`
- **Role CVs (output, git-ignored):** `data/roles/<slug>.yaml` — specific branches derived from the closest sub-master (or `data/cv.yaml` if none applies).
- **Compiled PDFs (output, git-ignored):** `output/<slug>/{resume,curriculo}.pdf`

## Page-Length & Condensing Policy (Early-Career Stage)

While the candidate is an early-career Computer Science undergraduate, an overly long resume dilutes impact:
- **Industry / Internship CVs (`internacional`, `estagio-nacional`, and their branches):** Strictly target **1 page**. Condense bullets and group related awards/certifications rather than letting the PDF spill onto a second page.
- **Academic / PIBIC CVs (`pibic` and its branches):** Keep concise and scannable (1–2 pages max), prioritizing research groups, co-authorship, olympiads, and academic events.
- **Master CV (`data/cv.yaml`):** Preserve full history; when it grows too long, **condense and group** related entries instead of deleting facts.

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

### 3. Tailor Content (ATS + HR Optimization — Natural, Human Tone)
**Strict truthfulness & zero exaggeration rule (critical):**
- Never invent jobs, degrees, dates, projects, or skills not present in `data/cv.yaml`.
- **Never exaggerate, inflate, or alter the meaning of real activities when shortening bullets** (e.g., do not turn *"conducted technical training for incoming students"* into *"led workshops"* or inflate a support task into *"architected"*). When condensing, stay strictly faithful to what was actually done—never extrapolate or embellish.

**Humanized, non-AI writing style (critical):**
- **Formal, direct, and natural:** Write like a real person describing their own work clearly and objectively. Prefer short, concrete sentences over inflated corporate phrasing.
- **No keyword stuffing or forced alignment:** Never shoe-horn job-posting buzzwords the candidate hasn't actually practiced (e.g., avoid forced lines like *"with strong interest in applying X to Y"* just to match a keyword). Let relevance come naturally from choosing and ordering real experience and skills.
- **Avoid AI clichés:** Do not use overused LLM phrasing in English (*"leveraging"*, *"spearheading"*, *"streamlining"*, *"ensuring parity"*, *"mission-critical"*, *"strict adherence"*) or Portuguese (*"com forte interesse em"*, *"garantindo paridade entre ambientes"*, *"acelerando o onboarding"*, *"garantindo continuidade operacional"*, *"em estrita conformidade com"*, *"soluções tecnológicas aplicadas"*).
- **Keep real job titles:** Preserve original role titles from `data/cv.yaml` without inflating them or adding artificial parenthetical subtitles.

- **Summary (`summary`):** 2–3 direct, natural sentences grounded in real background (education, main stack, and relevant experience). No forced flattery toward the posting.
- **Experience (`experience`):**
  - Keep all relevant positions; condense or trim unrelated bullets to maintain scannability (aim for single-page density).
  - Lead each bullet with a plain, concrete verb describing what was actually built, maintained, or done.
  - For **academic/research** applications, emphasize research groups, publications, co-authorship, methodology, and presentations.
  - For **industry/engineering** roles, emphasize what was developed, databases/tools used, and practical outcomes.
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
