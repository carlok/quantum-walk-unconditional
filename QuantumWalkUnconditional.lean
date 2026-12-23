/-
Written by Claude (Anthropic), directed by Carlo Perassi, 2026.
Released under Apache 2.0 license as described in the file LICENSE.
The theorem statements are those of the QuantumWalkMixing library, Copyright (c) 2026 Rohan Balani, Apache 2.0.
-/
module

public import QuantumWalkMixing
public import OAI.NumberTheory.Transcendence.Schanuel

/-!
# No cycle with five or more vertices has uniform mixing

R. Balani's Lean development (arXiv:2612.33602) proves this from Schanuel's conjecture, which it takes as the
hypothesis `AllCycles.SchanuelConjecture`. OpenAI's Lean development (openai/math) proves Schanuel's conjecture as
`OAI.NumberTheory.Transcendence.schanuel`. This file applies the first to the second. Each theorem below is a theorem
of `AllCycles` with the hypothesis removed and the rest of the statement unchanged; `scripts/Check.lean` compares the
statements.
-/

public section

namespace QuantumWalkUnconditional

open AllCycles EvenCycleMixing

/-- Schanuel's conjecture, in the form Balani's development assumes it, from OpenAI's theorem. -/
theorem schanuelConjecture : SchanuelConjecture :=
  OAI.NumberTheory.Transcendence.schanuel

/-- **Main theorem.** No cycle `C_n` with `n ≥ 5` admits instantaneous uniform mixing.
`AllCycles.cycle_mixing_of_schanuel` without its hypothesis. -/
theorem cycle_mixing (n : ℕ) (hn : 5 ≤ n) :
    ¬ ∃ t : ℝ, 0 < t ∧ IsUniform (fun j => transition n t j ⟨0, by omega⟩) :=
  cycle_mixing_of_schanuel schanuelConjecture n hn

/-- The case `n ≥ 26`. `AllCycles.cycle_no_uniform_mixing_of_schanuel` without its hypothesis. -/
theorem cycle_no_uniform_mixing (n : ℕ) (hn : 26 ≤ n) :
    ¬ ∃ t : ℝ, 0 < t ∧ IsUniform (fun j => transition n t j ⟨0, by omega⟩) :=
  cycle_no_uniform_mixing_of_schanuel schanuelConjecture n hn

/-- `C_21`. `AllCycles.no_uniform_mixing_21` without its hypothesis. -/
theorem no_uniform_mixing_21 :
    ¬ ∃ t : ℝ, 0 < t ∧ IsUniform (fun j => transition 21 t j ⟨0, by omega⟩) :=
  AllCycles.no_uniform_mixing_21 schanuelConjecture

/-- `C_25`. `AllCycles.no_uniform_mixing_25` without its hypothesis. -/
theorem no_uniform_mixing_25 :
    ¬ ∃ t : ℝ, 0 < t ∧ IsUniform (fun j => transition 25 t j ⟨0, by omega⟩) :=
  AllCycles.no_uniform_mixing_25 schanuelConjecture

end QuantumWalkUnconditional
