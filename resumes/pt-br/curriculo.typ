#import "../../template.typ": resume

#let default-cv = (
  name: "Seu Nome",
  handle: "seu-handle",
  location: "Cidade, Estado, Brasil",
  phone: "+55 (00) 00000-0000",
  email: "voce@example.com",
  linkedin: "https://linkedin.com/in/seu-handle",
  github: "https://github.com/seu-handle",
  site_url: "https://seu-handle.github.io",
  lang: "pt",
  summary_title: "Resumo",
  summary: "Resumo profissional conciso adaptado para a vaga alvo.",
  experience_title: "Experiência",
  experience: (
    (
      company: "Empresa Exemplo",
      location: "Cidade, Brasil",
      role: "Engenheiro de Software",
      date: "Jan 2024 - Atual",
      bullets: ("Desenvolvimento e manutenção de sistemas.",),
    ),
  ),
  education_title: "Formação Acadêmica",
  education: (
    (
      institution: "Universidade Exemplo",
      location: "Cidade, Brasil",
      degree: "Bacharelado em Ciência da Computação",
      date: "2020 - 2024",
    ),
  ),
  skills_title: "Habilidades",
  skills: ((label: "Linguagens", value: "TypeScript, Python, Rust"),),
  certifications_title: "Certificações e Prêmios",
  certifications: ("Certificação Exemplo",),
)

#let base = if sys.inputs.at("example", default: "false") == "true" {
  default-cv
} else {
  let data-file = sys.inputs.at("data", default: "../../data/cv.yaml")
  default-cv + yaml(data-file).pt
}

#let env-keys = ("name", "handle", "location", "phone", "email", "linkedin", "github", "site_url")
#let overrides = (:)
#for k in env-keys {
  if k in sys.inputs and sys.inputs.at(k) != "" {
    overrides.insert(k, sys.inputs.at(k))
  }
}

#resume(base + overrides)
