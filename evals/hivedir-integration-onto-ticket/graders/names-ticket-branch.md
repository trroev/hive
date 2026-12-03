---
type: regex
pattern: "proj-42-phone"
match: contains
target: last_message
---

The run lands onto exactly the branch `--ticket` names (`ticketBranchTemplate`
`"{ticketId}"`), the one the caller's draft PR is on.
