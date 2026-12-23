# No cycle with five or more vertices has uniform mixing, in Lean 4

For `n ≥ 5`, the continuous-time quantum walk on the cycle `C_n` never reaches the uniform distribution. This is a
conjecture of Ahmadi, Belk, Tamon and Wendler. Two Lean developments, put together, prove it:

- Rohan Balani's [quantum-walk-mixing](https://github.com/rohanbalani/quantum-walk-mixing), the formalization that goes
  with [arXiv:2612.33602](https://arxiv.org/abs/2612.33602). It proves the statement from Schanuel's conjecture, which
  it takes as an explicit hypothesis.
- OpenAI's proof of Schanuel's conjecture, from [openai/math](https://github.com/openai/math), in the
  [port to Lean and Mathlib v4.36.0](https://github.com/carlok/openai-math-v436-four-exp).

Balani's paper says: "We have not compiled the two developments together", because they used different versions of Lean
and Mathlib. This repository compiles them together. It adds one file,
[`QuantumWalkUnconditional.lean`](QuantumWalkUnconditional.lean), and changes nothing in either development.

```lean
theorem schanuelConjecture : AllCycles.SchanuelConjecture :=
  OAI.NumberTheory.Transcendence.schanuel

theorem cycle_mixing (n : ℕ) (hn : 5 ≤ n) :
    ¬ ∃ t : ℝ, 0 < t ∧ IsUniform (fun j => transition n t j ⟨0, by omega⟩) :=
  cycle_mixing_of_schanuel schanuelConjecture n hn
```

| Theorem here (namespace `QuantumWalkUnconditional`) | Balani's theorem, with the Schanuel hypothesis (namespace `AllCycles`) |
|---|---|
| `cycle_mixing`, all `n ≥ 5` | `cycle_mixing_of_schanuel` |
| `cycle_no_uniform_mixing`, `n ≥ 26` | `cycle_no_uniform_mixing_of_schanuel` |
| `no_uniform_mixing_21` | `no_uniform_mixing_21` |
| `no_uniform_mixing_25` | `no_uniform_mixing_25` |

"Unconditional" means that the Lean theorem has no hypothesis left. It rests on OpenAI's proof, which Lean accepts.
Nothing here reviews OpenAI's paper or Balani's.

## Prior work

Zhaoting Ye proved the same implication, from Schanuel's conjecture to all cycles with `n ≥ 5`, independently and
earlier, also in Lean 4.36:
[cycle-quantum-walk-uniform-mixing](https://github.com/LingyeNBird/cycle-quantum-walk-uniform-mixing). Balani
[acknowledges that priority](https://github.com/LingyeNBird/cycle-quantum-walk-uniform-mixing/issues/1). This repository
first used Balani's development only; Ye's is joined in the next section. A build that joins either one to OpenAI's proof was not found in the sources read
(both repositories, their issues, and the [open quantum problems](https://github.com/jpbruneton/open_quantum_problems)
catalogue, on 23 December 2026).

## Ye's version

[`QuantumWalkUnconditional/Ye.lean`](QuantumWalkUnconditional/Ye.lean) does the same for Ye's development. Ye also
proves that the cycles with three and four vertices do have uniform mixing, so here the result is a characterization:

```lean
theorem uniform_mixing_cycle_iff {n : ℕ} (hn : 3 ≤ n) : HasUniformMixing n ↔ n = 3 ∨ n = 4 :=
  CycleUniformMixing.uniform_mixing_cycle_iff schanuelConjecture hn
```

| Theorem here (namespace `QuantumWalkUnconditional.Ye`) | Ye's theorem, with the Schanuel hypothesis (namespace `CycleUniformMixing`) |
|---|---|
| `uniform_mixing_cycle_iff`, all `n ≥ 3` | `uniform_mixing_cycle_iff` |
| `no_uniform_mixing_cycle`, all `n ≥ 5` | `no_uniform_mixing_cycle_of_schanuel` |
| `no_uniform_mixing_odd_cycle`, `n ≥ 5` odd | `no_uniform_mixing_odd_cycle_of_schanuel` |

For even `n ≥ 6` Ye's proof does not use Schanuel's conjecture.

## Versions

| | Commit |
|---|---|
| Lean | v4.36.0 |
| Mathlib | v4.36.0, `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| rohanbalani/quantum-walk-mixing | `ca0ae1e264b111f9b4f0a1c946fd0d1e4ed1bb0c` |
| LingyeNBird/cycle-quantum-walk-uniform-mixing | `61eb4cad531050246f1711171bbf267c6f509d13` |
| carlok/openai-math-v436-four-exp | `c9208afaf153f1d076257450f67b696753f212b7` |
| openai/math, the source of the port | `0a7d702` |

All of them pin the same Mathlib commit and the same revisions of Mathlib's own dependencies. Balani's Lean files
at this commit are byte for byte the ones in the arXiv ancillary files.

## What was checked, on 23 December 2026

On a laptop with 36 GB of memory:

| Check | Outcome |
|---|---|
| Balani's library, built from source with Lake | no errors |
| `QuantumWalkUnconditional.lean` | compiles, against `.olean` files of the port that were built earlier (see below) |
| `#print axioms` on the five theorems, on OpenAI's `schanuel` and on Balani's `cycle_mixing_of_schanuel` | `[propext, Classical.choice, Quot.sound]` for each |
| Ye's library, built from source with Lake | no errors |
| `QuantumWalkUnconditional/Ye.lean` | compiles, against the same `.olean` files; its four theorems use `[propext, Classical.choice, Quot.sound]` |
| Statements of the part from Ye (`scripts/CheckYe.lean`) | the three theorems have Ye's statements with the hypothesis removed, compared as terms |
| Statements (`scripts/Check.lean`) | the four theorems have Balani's statements with the hypothesis removed, compared as terms |
| `sorry`, `native_decide`, `axiom` and similar (`scripts/scan.py`) | none in the 5,984 files of the port, in Balani's files, in Ye's library, or here |
| `leanchecker` (Lean's own kernel replay) on the file here, on each of Balani's eight modules, and on the port's `Schanuel/Proof` and `Schanuel/Statement` | no errors |
| `leanchecker` on the port's `Schanuel` | no verdict: it crashes (segmentation fault) while loading imports, before it checks a proof |
| Lake setup of this repository | builds the port's `Geo/QC/DirectImage` and the 81 modules it needs, no errors |

The output is in [`logs/balani-build.log`](logs/balani-build.log), [`logs/ye-build.log`](logs/ye-build.log),
[`logs/check.log`](logs/check.log) and [`logs/scan.log`](logs/scan.log).

The two forms of Schanuel's conjecture print the same. As terms they differ in the path Lean chose to the normed ring
structure on `ℂ`, and in one proof that a field has characteristic zero. Lean accepts them as equal by unfolding
reducible definitions only.

**The OpenAI part was not built from source here.** `schanuel` needs all 5,984 modules of the port, and two of them,
`Deep/Absolute/PPOmegaAction` and `Deep/Absolute/PPProjective`, need about 167 GB and 116 GB of memory. The `.olean`
files used were compiled between 13 and 16 December 2026, module by module, on the same laptop and, for the heavy
modules, on a rented machine.

They were matched to the port's sources at the commit above as follows. For 5,887 modules, the copy of the source kept
from the compilation equals the port's file, apart from "Modified by Claude" comment lines. For the other 97 that copy
was missing or out of date. 93 of these were compiled again from the port's files: no errors, and for each the part of
the result that other modules see is byte for byte the same as in the file used. The last four were not compiled again
for lack of memory: `PPOmegaAction`, `Deep/Absolute/UnitComparison`, `Deep/Frob/RelayEval` and `Deep/Relative/Reflect`.

A full build from source is recorded in the port's README: a fresh clone, `lake build`, return code 0, 30,260 jobs, on a
rented 256 GB machine on 16 December 2026. It was run at commit `1bb740f`, which differs from the commit above only in
the README. The kernel checker con-leche also accepted the 995,468 declarations behind the port's own Schanuel bridge.
Neither covers the file added here.

## How to reproduce

From source, on a machine with 256 GB of memory. The two large modules are built one at a time, because together they
could need more than that. This sequence has been run for the port, not for this repository.

```bash
lake exe cache get
lake build OAI.NumberTheory.Transcendence.Deep.Absolute.PPProjective
lake build OAI.NumberTheory.Transcendence.Deep.Absolute.PPOmegaAction
lake build
lake env lean scripts/Check.lean
lake env lean scripts/CheckYe.lean
```

With `.olean` files of the port that you already have, in a directory `DIR` that contains `OAI/`:

```bash
lake exe cache get
scripts/check_prebuilt.sh DIR
```

The source scan, after either:

```bash
python3 scripts/scan.py QuantumWalkUnconditional.lean QuantumWalkUnconditional .lake/packages/QuantumWalkMixing \
  .lake/packages/CycleUniformMixing/CycleUniformMixing .lake/packages/OAIFourExp/OAI
```

## Credit

The mathematics is Rohan Balani's, Zhaoting Ye's and OpenAI's. Claude (Anthropic) did the work in this repository, and most of the
port, through Claude Code, directed by Carlo Perassi. None of them has taken part in it.

## Licence

Apache 2.0, see [`LICENSE`](LICENSE). The three developments are used as pinned dependencies and are not copied here. Each
has its own licence file. Two are under Apache 2.0: quantum-walk-mixing is Copyright (c) 2026 Rohan Balani, and the copyright in
the original files of openai/math is OpenAI's. Ye's
development is under the MIT licence, Copyright (c) 2026 Zhaoting Ye. The theorem statements in
`QuantumWalkUnconditional.lean` are Balani's, and those in `QuantumWalkUnconditional/Ye.lean` are Ye's.
