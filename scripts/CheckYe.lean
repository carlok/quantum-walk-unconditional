import QuantumWalkUnconditional.Ye

/-! Statement and axiom checks. This file is not a `module`, so `#print axioms` sees every proof.

* For each pair below, the conditional theorem has type `SchanuelConjecture → T`; the check fails unless the
  unconditional theorem has type `T`. The two are compared as terms, with no unfolding. The one difference allowed is
  the name of an auxiliary theorem: `⟨0, by omega⟩` in the statement makes Lean name the proof of `0 < n` after the
  theorem it occurs in (`cycle_mixing._proof_2`, say), and the check then requires the two proofs to prove the same thing.
* It fails if a final theorem uses an axiom other than `propext`, `Classical.choice` and `Quot.sound`. -/

open Lean Meta Elab Command

/-- Equal terms, up to replacing a theorem constant by another theorem constant of the same type. -/
partial def sameTerm (env : Environment) : Expr → Expr → Bool
  | .app f x, .app g y => sameTerm env f g && sameTerm env x y
  | .lam _ t x i, .lam _ s y j | .forallE _ t x i, .forallE _ s y j => i == j && sameTerm env t s && sameTerm env x y
  | .const a us, .const b vs => us == vs && (a == b ||
      match env.find? a, env.find? b with
      | some (.thmInfo p), some (.thmInfo q) => p.levelParams == q.levelParams && p.type == q.type
      | _, _ => false)
  | a, b => a == b

run_cmd liftTermElabM do
  let pairs : List (Name × Name) :=
    [(``CycleUniformMixing.no_uniform_mixing_odd_cycle_of_schanuel, ``QuantumWalkUnconditional.Ye.no_uniform_mixing_odd_cycle),
     (``CycleUniformMixing.no_uniform_mixing_cycle_of_schanuel, ``QuantumWalkUnconditional.Ye.no_uniform_mixing_cycle),
     (``CycleUniformMixing.uniform_mixing_cycle_iff, ``QuantumWalkUnconditional.Ye.uniform_mixing_cycle_iff)]
  for (c, u) in pairs do
    let .forallE _ h b _ := (← getConstInfo c).type | throwError "{c}: no hypothesis"
    unless h.isConstOf ``CycleUniformMixing.SchanuelConjecture do throwError "{c}: first hypothesis is {h}"
    if b.hasLooseBVars then throwError "{c}: the statement mentions the hypothesis"
    unless sameTerm (← getEnv) b (← getConstInfo u).type do throwError "{u}: statement differs from {c}"
    logInfo m!"{u}: same statement as {c}, without the hypothesis"
  let some d := (← getConstInfo ``CycleUniformMixing.SchanuelConjecture).value? | throwError "no definition"
  let o := (← getConstInfo ``OAI.NumberTheory.Transcendence.schanuel).type
  logInfo m!"SchanuelConjecture and OpenAI's statement: identical terms: {d == o}, definitionally equal: {← isDefEq d o}"
  for u in ``QuantumWalkUnconditional.Ye.schanuelConjecture :: pairs.map (·.2) do
    let ax ← collectAxioms u
    unless ax.all (· ∈ [``propext, ``Classical.choice, ``Quot.sound]) do throwError "{u}: axioms {ax}"

#print CycleUniformMixing.SchanuelConjecture
#print CycleUniformMixing.HasUniformMixing
#print axioms OAI.NumberTheory.Transcendence.schanuel
#print axioms CycleUniformMixing.uniform_mixing_cycle_iff
#print axioms QuantumWalkUnconditional.Ye.schanuelConjecture
#print axioms QuantumWalkUnconditional.Ye.no_uniform_mixing_odd_cycle
#print axioms QuantumWalkUnconditional.Ye.no_uniform_mixing_cycle
#print axioms QuantumWalkUnconditional.Ye.uniform_mixing_cycle_iff
