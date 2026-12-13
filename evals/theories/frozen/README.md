# Registrations with external runners

These registrations used frozen engine copies selected by their runner. They
stay outside the stock runner's top-level JSON discovery because selecting
these variant IDs alone would silently run identical code in some comparisons.
See the corresponding decisions in `research/decisions/` for runner locations,
activation checks and results. Preserve each registration unchanged.
