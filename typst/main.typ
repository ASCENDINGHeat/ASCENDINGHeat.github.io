// Main Entry Point — 5-Page Full-Stack SWE Internship Portfolio
#import "template.typ": portfolio-doc

#show: portfolio-doc.with(
  author: "Alfino Jauhar",
  role: "Full-Stack Software Engineering Intern",
)

// Page 1: Profile, Education, Technical Stack & Index
#include "content/profile.typ"
#pagebreak()

// Page 2: Case Study 01 — Ascending PC
#include "content/project-1.typ"
#pagebreak()

// Page 3: Case Study 02 — Project ASCENDANCE
#include "content/project-2.typ"
#pagebreak()

// Page 4: Case Study 03 — W.A.S.T.E.
#include "content/project-3.typ"
#pagebreak()

// Page 5: Additional Projects, Experience & Contact
#include "content/extras.typ"
