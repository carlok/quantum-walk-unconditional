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

## What was checked

### The full build from source, on 26 December 2026

A fresh clone of this repository at commit `1ea9347`, on a rented machine with 32 virtual CPUs and 256 GB of memory.
Mathlib came precompiled from its own cache. Everything else was compiled there.

| Step | Outcome | Time | Peak memory |
|---|---|---|---|
| Balani's library | no errors | 38 s | |
| Ye's library | no errors | 75 s | |
| The port up to `Deep/Absolute/PPProjective` | no errors | 49 min | 114 GB |
| `Deep/Absolute/PPOmegaAction` | no errors | 76 min | 168 GB |
| `lake build`: the rest of the port and the two files here | `Build completed successfully (30261 jobs)` | 72 min | 89 GB |
| `scripts/Check.lean`, `scripts/CheckYe.lean` | the statements are Balani's and Ye's with the hypothesis removed; every theorem uses `[propext, Classical.choice, Quot.sound]` | 40 s | |
| `scripts/scan.py`: `sorry`, `native_decide`, `axiom` and similar | none in 6,004 files | under 1 min | |

Memory was read every 30 seconds, all processes together. There was no compiled file of the port on the machine at the
start. The logs show each of its 5,984 modules compiled once. They are in
[`logs/full-build-2026-12-26`](logs/full-build-2026-12-26), and the script that ran the steps is
[`scripts/full_build.sh`](scripts/full_build.sh).

`run.log` ends with `RUN_FAILED at scan`. That script scanned the whole of Ye's repository and found nine `sorry` in
`Challenge.lean`, a file that only lists statements to be proved. Nothing imports it and this build does not compile it.
The scan in the table is the command given below, on the files that the build uses.

### On a laptop, on 23 December 2026

With 36 GB of memory, against `.olean` files of the port compiled between 13 and 16 December, so without building the
port again:

| Check | Outcome |
|---|---|
| The two files here, `scripts/Check.lean`, `scripts/CheckYe.lean` | same outcome as above |
| `leanchecker` (Lean's own kernel replay) on `QuantumWalkUnconditional.lean`, on each of Balani's eight modules, and on the port's `Schanuel/Proof` and `Schanuel/Statement` | no errors |
| `leanchecker` on the port's `Schanuel` | no verdict: it crashes (segmentation fault) while loading imports, before it checks a proof |

The output is in [`logs/check.log`](logs/check.log), [`logs/scan.log`](logs/scan.log),
[`logs/balani-build.log`](logs/balani-build.log) and [`logs/ye-build.log`](logs/ye-build.log). The port has also been
checked on its own: the kernel checker con-leche accepted the 995,468 declarations behind its Schanuel bridge, as its
README records. That does not cover the files added here.

The two forms of Schanuel's conjecture print the same. As terms they differ in the path Lean chose to the normed ring
structure on `ℂ`, and in one proof that a field has characteristic zero. Lean accepts them as equal by unfolding
reducible definitions only.

## How to reproduce

From source, on a machine with 256 GB of memory. The two large modules are built one at a time, because together they
could need more than that. This is the sequence of the full build above. It took 3 hours and 22 minutes and cost about
6 US dollars.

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
