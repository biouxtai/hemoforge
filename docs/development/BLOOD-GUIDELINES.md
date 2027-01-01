# Blood coding standards

Use the official skill. Start with blood guide language, ownership, effects or
testing as needed. Check blood pkg search, blood map --sig and blood show
before adding helpers. Write explicit visibility, four spaces and one statement
per line. Keep public contracts close to definitions. Use borrowed parameters
for reads, mut for scoped writes and move for ownership. Avoid implicit bulk
copies, unvalidated indexing and panicking conversions. Use checked refinements,
Option for absence, fails for domain failures and needs for host effects.
Use derive for structural work. Prefer explicit schemas over custom generators
until repetition warrants them. Keep test-only services out of production.
Use blood --json check for diagnostics and address the first source error before
cascades. No concurrent world mutation. Record tradeoffs in numbered ADRs.
