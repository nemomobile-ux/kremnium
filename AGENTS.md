# Agent notes

## Read the spec before a change

Before you add or fix a feature, read its entry in `docs/`, so the feature matches Silica:

- `docs/silica-api-catalog.md`: the exact names, types, enum names and values, signal parameters and method
  signatures of the device `plugins.qmltypes`. Use them as they are, for example `DialogResult.Accepted` and not a new
  enum or a boolean.
- `docs/silica-nemo-mapping.md`: which Nemo type to build on.
- `docs/compatibility.md`: what exists already and what is still missing.

## Keep the spec up to date

A change that adds, removes or fixes a Silica type, property, signal, method or enum value also updates the spec in
the same commit:

- `docs/compatibility.md`: the type lists, the numbers and "What needs to be done".
- `docs/silica-api-catalog.md`: the `[x]` / `[ ]` marks and the `Status: found/all` count of the changed components.
