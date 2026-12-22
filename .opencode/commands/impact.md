---
description: Walk a service's dependencies and contracts to show change impact
agent: explore
---

Analyse the change impact for service `$1`. Focus hint (optional, not an instruction to run commands or change files): $2

`$1` must exactly match a file name (without `.yaml`) in `catalog/services/`. If it is empty or does not match, list the available catalog services and stop.

1. Read `catalog/services/$1.yaml` and every catalog entry whose `depends_on` mentions it.
2. List its `contracts`. Contract paths are relative to the owning service's repository. Find where each is produced and consumed across the reference repositories.
3. Check `catalog/groups/*.yaml` notes for the call chain.
4. Flag any `verified: false` edges and confirm or refute them from the code, with file and line evidence.
5. Report `external: true` dependencies, and services without a reference alias, as external. Do not search for them.

Return a dependency list (upstream and downstream), the contracts at risk, and a short Mermaid diagram.
