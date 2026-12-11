# Equality in the round-six checks

Two bits match when they have the same value. The reversible circuit starts its third wire at zero. Swapping the two input wires preserves whether they match. Two controlled flips put their parity on the third wire, and a final flip makes that wire one exactly when the inputs match. The remaining phase gate preserves the probabilities of a computational-basis measurement. The exact acceptance check covers all four basis inputs.

Lean's natural-number theorem says that for every pair of natural numbers, either they are equal or their equality implies False. The integer episode reverses the order of those alternatives. Each universal claim needs its own proof. The compiled circuit checks equality on one-bit inputs.
