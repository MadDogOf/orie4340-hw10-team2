# ORIE 4340 HW 10, Team 2: rules for anyone (or any AI agent) working in this repo

The goal is one model that every teammate agrees on, built from the same rules and giving the same optimal plan.

## What is the standard

1. `notes/model-spec.md` (statements S1-S80) is the definition of a correct model. Cite the S number when you encode a
   rule. If the spec is silent or wrong, do not quietly pick a reading: add it to `notes/spec_review.md` and raise it
   with the team. Change the spec only after the team agrees.
2. `notes/questions-and-answers.md` holds Doug's numbered answers. The HW 9 sheet and letter come next. An earlier
   week's letter counts only where those are silent.
3. Open questions stay open until someone checks with Doug or Brenda (now: the courier pair, O8).

## Code

- AMPL. Solver HiGHS by default (`option solver highs; option highs_options 'mip:gap=0 mip:gapabs=0';`). Gurobi or
  CPLEX may be swapped in with one line. Final run: tight gap, up to 15 minutes.
- Minimal and readable: the most correct model in the fewest clear lines. One balance row per item and place, course
  notation (x made, y shipped, u stock, z batches bought, w cash). Short comments that say why. No defensive bloat.
- Every `.dat` starts with a comment naming it and its purpose, then `# expected: ...`.
- Units: fabric and casing in inches (yards x 36), people time in minutes, money in dollars.
- An assumption the spec leaves open becomes a parameter with a comment, so a what-if is one line.

## Folders

```
models/<name>/   each person's HW 9 model as handed in; do not edit someone else's folder
notes/           spec, Doug's answers, spec_review.md, adjustments.md (what changed and why, newest at the bottom)
tests/           tiny cases with the hand answer written first, same set and parameter names for every model
final/           the converged model, data, run file and results
```

## Comparing models

Every model writes its plan as `plan_<name>.csv` with the header `kind,item,where,day,via,qty`, so plans can be diffed
row by row. `kind` is BUY, MAKE, SHIP, PACK, MOVE, TRIP, JANEY, CASH or PROFIT; `day` is the December date (3-8);
`where` is Garage/Studio (MAKE, BUY), Store/Online/DogShow (SHIP), G2S/S2G (MOVE). Only nonzero rows.

Order of work: equitability off, same data, tiny tests agree, then full data, then skinny versions where the full data
still disagrees. Record every fix in `notes/adjustments.md`.

## Do not

- Do not commit solver logs, large outputs, personal details or chat screenshots.
- Do not force-push or rewrite history.

## Log

One line per change that matters to the team, newest at the bottom, with the time (Ithaca) and who. Agents add a line
whenever they push.

- 2026-12-04 14:08 Arka: repo, README (deliverables, folders, steps).
- 2026-12-04 14:22 Lawrence: compiled Q&A and the model spec (S1-S80).
- 2026-12-04 14:33 Skylar: README update.
- 2026-12-04 14:46 Arka: this CLAUDE.md and `notes/spec_review.md` (11 suggested spec fixes).
- 2026-12-04 14:53 Lawrence: `hw10.tex` and PDF draft.
- 2026-12-04 15:13 Lawrence: spec v2 with review items: S81 cash >= 0, S82 profit definition, S83 whole numbers,
  S84 pillow recipe, no early fill, show beds assembled, per-size quilt limits, drive optional.
- 2026-12-04 15:29 Lawrence: client letters and sheets for HW1-HW9, `.gitignore`.
- 2026-12-04 15:33 Lawrence: revised model `models/lawrence-revised/` (AMPL), warm start, results JSON.
- 2026-12-04 15:38 Lawrence: tiny scenarios for the revised model.
- 2026-12-05 13:55 Arka: `models/arka-hw10/` (AMPL, Gurobi, spec v2; HW10.mod 149 lines). Profit $7,809, best bound
  $7,818; a blind second AMPL model also finds $7,809 and bounds the optimum at $7,812. 21 tiny tests pass (6 are
  Lawrence's scenarios), and a day-by-day plan checker finds 0 broken statements. Lawrence's plan, rerun 900 s, is
  feasible in our model at $7,710: same revenue, purchases and Janey hours; his steering objective sends Janey in on
  Wednesday and two more courier returns ($260 vs $160). `HW10.run` warm-starts from `HW10_start.run` and also saves
  `HW10_solution.json`. What changed and why: `models/arka-hw10/adjustments.md`.
- 2026-12-05 17:10 Arka (branch `arka/ops-fixes`, for Lawrence to merge): three fixes to `models/lawrence-revised/`
  (see its `CHANGES.md`): objective is S82 profit (decay 0, tie-break at most $0.373); AlreadyHere and MorningCargo
  sum every morning use of a resource (S65); a morning online box alone may send the pickup (S63). Solves to $7,809,
  bound $7,816, same money as `models/arka-hw10/`; 0 violations in our checker and the blind model; our plan is
  feasible in it. His $7,710 was a time-limit stop, not the steering. Two new tinies (F, G) catch the two row bugs.
- 2026-12-05 19:05 Arka (branch `arka/ops-fixes`): `notes/lawrence_review.md`, a review of `models/lawrence-revised/`
  on main (f394229). The plan is right ($7,809, replays with 0 violations). Must fix: decay 0.02 and the penalty weight
  change the plan (tinies show it trading away profit; change 1 on this branch fixes both), mipgap 0, the JSON labels
  Value as objective/bound, and the report's end-of-week cash counts checks that land after Monday.
