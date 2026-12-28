{
  name,
  displayName,
  version,
  description,
  logo: "assets/logo.svg",
  author,
  homepage,
  repository,
  license,
  keywords
}
| with_entries(select(.value != null))
