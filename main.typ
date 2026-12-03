#import "./lib.typ": ams-article, theorem, proof, appendix

#show: ams-article.with(
  title: [Sesame-peanuts benchmark],
  authors: (
    (
      name: "Luu Nam Dat",
      department: [SpatialX and AI],
      organization: [Bioturing],
      location: [Ho Chi Minh City, Vietnam],
      email: "dat.ln@bioturing.com",
    ),
  ),
  abstract: [],
  bibliography: bibliography("./biblio.bib"),
)

#show outline.entry.where(
  level: 1
): it => {
  v(12pt, weak: true)
  strong(it)
}
#outline(
  title: none,
  indent: auto,
  depth: 2,
)
#v(3em)

#include "./secs/01.typ"
#include "./secs/02.typ"
#include "./secs/03.typ"
#show: appendix
#include "./secs/04.typ"

