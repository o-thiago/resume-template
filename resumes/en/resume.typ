#import "../../template.typ": resume

#let default-cv = (
  name: "Your Name",
  handle: "your-handle",
  location: "City, State, Country",
  phone: "+00 (00) 00000-0000",
  email: "you@example.com",
  linkedin: "https://linkedin.com/in/your-handle",
  github: "https://github.com/your-handle",
  site_url: "https://your-handle.github.io",
  lang: "en",
  summary_title: "Summary",
  summary: "Concise professional summary tailored to the target role.",
  experience_title: "Experience",
  experience: (
    (
      company: "Example Corp",
      location: "City, Country",
      role: "Software Engineer",
      date: "Jan 2024 - Present",
      bullets: ("Built and maintained core systems and services.",),
    ),
  ),
  education_title: "Education",
  education: (
    (
      institution: "Example University",
      location: "City, Country",
      degree: "B.S. in Computer Science",
      date: "2020 - 2024",
    ),
  ),
  skills_title: "Skills",
  skills: ((label: "Languages", value: "TypeScript, Python, Rust"),),
  certifications_title: "Certifications & Awards",
  certifications: ("Example Certification",),
)

#let base = if sys.inputs.at("example", default: "false") == "true" {
  default-cv
} else {
  let data-file = sys.inputs.at("data", default: "../../data/cv.yaml")
  default-cv + yaml(data-file).en
}

#let env-keys = ("name", "handle", "location", "phone", "email", "linkedin", "github", "site_url")
#let overrides = (:)
#for k in env-keys {
  if k in sys.inputs and sys.inputs.at(k) != "" {
    overrides.insert(k, sys.inputs.at(k))
  }
}

#resume(base + overrides)
