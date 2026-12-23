/-
Written by Claude (Anthropic), directed by Carlo Perassi, 2026.
Released under Apache 2.0 license as described in the file LICENSE.
The theorem statements are those of the CycleUniformMixing library, Copyright (c) 2026 Zhaoting Ye, MIT license.
-/
module

public import CycleUniformMixing
public import OAI.NumberTheory.Transcendence.Schanuel

/-!
# The cycles with uniform mixing, from Ye's development

Z. Ye's Lean development was the first to prove the conditional theorem. It takes Schanuel's conjecture as the
hypothesis `CycleUniformMixing.SchanuelConjecture`, and it also proves that the cycles with three and four vertices do
have uniform mixing. Each theorem below is a theorem of `CycleUniformMixing` with the hypothesis removed and the rest of
the statement unchanged; `scripts/CheckYe.lean` compares the statements.
-/

public section

namespace QuantumWalkUnconditional.Ye

open CycleUniformMixing

/-- Schanuel's conjecture, in the form Ye's development assumes it, from OpenAI's theorem. -/
theorem schanuelConjecture : SchanuelConjecture :=
  OAI.NumberTheory.Transcendence.schanuel

/-- No cycle `C_n` with `n ≥ 5` odd admits instantaneous uniform mixing.
`CycleUniformMixing.no_uniform_mixing_odd_cycle_of_schanuel` without its hypothesis. -/
theorem no_uniform_mixing_odd_cycle {n : ℕ} (hn : 5 ≤ n) (hodd : Odd n) : ¬ HasUniformMixing n :=
  no_uniform_mixing_odd_cycle_of_schanuel schanuelConjecture hn hodd

/-- No cycle `C_n` with `n ≥ 5` admits instantaneous uniform mixing.
`CycleUniformMixing.no_uniform_mixing_cycle_of_schanuel` without its hypothesis. -/
theorem no_uniform_mixing_cycle {n : ℕ} (hn : 5 ≤ n) : ¬ HasUniformMixing n :=
  no_uniform_mixing_cycle_of_schanuel schanuelConjecture hn

/-- **Characterization.** For `n ≥ 3`, the cycle `C_n` admits instantaneous uniform mixing if and only if `n = 3` or
`n = 4`. `CycleUniformMixing.uniform_mixing_cycle_iff` without its hypothesis. -/
theorem uniform_mixing_cycle_iff {n : ℕ} (hn : 3 ≤ n) : HasUniformMixing n ↔ n = 3 ∨ n = 4 :=
  CycleUniformMixing.uniform_mixing_cycle_iff schanuelConjecture hn

end QuantumWalkUnconditional.Ye
