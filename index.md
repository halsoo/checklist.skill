# Checklist index

A loose map from checklist files/directories to the code repos they relate to.
The `/checklist` skill consults this **first** when resolving the "relevant" checklist for
the current session, before falling back to folder/remote/fuzzy matching. Mappings need not
be 1:1 — a checklist may cover several repos (and vice-versa). Edit directly on `main` as
repos and groupings change.

## `acme-webapp/`
- **Code repo:** `~/Documents/acme-webapp` and its git worktrees
  (e.g. `~/Documents/acme-webapp-hotfix`).
- **Match hints:** any path under `~/Documents/acme-webapp*`; keywords `acme`, `webapp`.
