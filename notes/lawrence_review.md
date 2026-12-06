# Review of models/lawrence-revised (team repo main, f394229, 5 Dec)

Five reviewers each read one part of the model: the objective, the spec S1-S84, the operations structure, the tinies,
and the outputs. A separate skeptic then tried to refute each finding by rereading the lines and rerunning the test.
26 findings were reported and none was refuted. Merged, they come to the 15 below.

**This week's answer stands.** The saved plan replays at $7,809.00 in our day-by-day checker, with no violations
apart from a 1e-6 inch casing rounding. Arka's model and the blind model reach the same $7,809, and the blind bound is
$7,812. None of the defects below changes this week's plan. Defects 1 and 2 can give a lower profit on other data, or
after a longer solve.

## Must fix before submitting

1. **The 2% steering is not a tie-break.** `HW10.dat:3` sets `decay := 0.02`. Every store or online sale then costs
   2% of its price on Thursday, rising to 9.61% on Monday, and that charge sits inside the solver's objective.
   - On the saved plan the charge is $753.90 of steering plus $46.00 of penalty, $799.90 in all. That is why the JSON
     says $7,409.10 while the plan earns $7,809.
   - Two tinies prove it changes the plan, each with a hand answer that the solver matched.
     - TINY_STEER_DROP: a $50 Saturday store order and a $46 blank. Max Value ships nothing ($0 profit). Max profit
       ships it ($4).
     - TINY_STEER_SHOW: one blank, with a $50 Saturday store order competing against a $47 show order. Max Value
       sells to the show ($37). Max profit sells to the store ($40).
   - S82 says a tie-break stays out of profit, and that a late sale earns the full sheet price.
   - Fix: change 1 on `arka/ops-fixes`.
     - `decay := 0`, `param tie_share := 0.000003`.
     - In load.run:282, `tie_share` replaces the 0.05.
     - The whole tie-break is then at most $0.373. Cash is in whole dollars, so the plan with the best Value is also
       a plan with the best profit.
2. **The stock and scrap penalty grows with the price gap.** `load.run:280-282` sets alpha to 0.05 times the
   smallest price gap, so one penalty unit costs $0.10 this week and nothing caps the total.
   - TINY_PENALTY_DROP sets decay to 0 and adds one price row $49 away. The carry charge alone then drops a sale
     worth $4.
   - The fix is the same `tie_share` change. Setting decay to 0 alone is not enough.
3. **The solver stops at a 0.1% gap.** `HW10.run:4` and `HW10_warm.run:5` use `mipgap=0.001 mipgapabs=0.49`. At
   about $7,400 that lets a run stop $7 short and still report "optimal". Use `mipgap=0 mipgapabs=0`.
4. **The JSON calls Value "objective" and "best_bound".**
   - The "1.73% gap" in the chat is a gap on Value, not on profit.
   - The JSON has no profit field.
   - Its "best_bound" of $7,530.64 is below the $7,809 the plan earns, which would confuse whoever builds the PDF.
   - Fix in write_sol.run:
     - add `"profit"` and `"tie_break"`;
     - rename the two keys to `value` and `value_bound`;
     - quote a profit bound only from a solve whose objective is profit.
5. **The report prints the wrong end-of-week cash.**
   - `HW10report.run:27,35` prints "Cash at end of week" as $8,209. That is the Settlement morning, after Monday's
     store checks and the show check have come in.
   - Doug has $664 on Monday night.
   - Print "Cash on Monday night" separately from "Cash once every check is in".

## Correct this week, wrong on other data

6. **A check paid 2 or more days late that lands inside the week blocks the sale.**
   - `load.run:613` books any sale with payment offset 2 or more into 'Receivable'. Receivable has no carry, and
     CollectReceivable runs only at Settlement, so an in-week landing has nowhere to go.
   - This week the show is on 7 Dec with offset 2, so its check lands 9 Dec, after the week. No effect.
   - A tiny with a midweek show gives $0 where the hand answer is $10.
   - Fix: at line 613, always produce 'Money'. The arrival loop at line 876 already turns money that lands after
     Monday into a Receivable.
7. **Frames and bundles count as a same-day make.**
   - Zero-labour recipes still become same-day Make operations (`load.run:320-365`), and the morning rule
     (AlreadyHere) does not count same-day output.
   - So a frame or bundle built from parts already on hand cannot go in a morning box, against S10 and S30.
   - Fix: let a morning box draw the raw parts of a zero-labour recipe.
8. **Box items are found by name.** `load.run:241-248` picks the first item whose name starts with Small or Large. This
   week that happens to be SmallBox and LargeBox. A future item named, say, SmallQuiltTop could win instead. Name the two
   box items in the .dat.
9. **Worker hours are whole hours.**
   - Acquire is integer at 60 minutes a unit (`load.run:117, 291-298`), so a worker with a cap like 2.5 h gets 2 h.
   - Doug's 10 h and Janey's caps are whole this week, so there is no effect.
   - S83 asks only that Janey's hours be whole.

## Process and outputs

10. **The two team-repo models are no longer independent.** Commit d21a0c1 put the same steering into
    `models/arka-hw10`. Their agreement can no longer catch defect 1. The independent checks are Arka's local copy, which maximizes S82 profit, and the blind model.
11. **`models/arka-hw10` on main is stale.** Its HW10_results.txt, HW10_solution.json and plan_HW10.csv come from
    4f6af74. Its model and warm start were changed after them. Rerun it, or restore its profit objective.
12. **Saved solutions get overwritten.** write_sol.run and our HW10.run overwrite the saved solution even when the new
    solve is worse, for example after a short HiGHS run. Write to a new file, and keep it only if it is better.
13. **No run file rebuilds the report from the saved JSON.** Every route re-solves first. Add a report.run that loads
    the JSON and prints the client tables, and a short README.
14. **Risky features no tiny tests.** Every tiny turns the drive off and has no box sizes, no pillow pieces, one price
    (so the penalty is 0), and no binding quilt minimum. Also, TINY_BOX_SENDS_PICKUP from `arka/ops-fixes` was not
    carried into main. Arka can add the review tinies (with hand answers) on request.
15. **Nits.**
    - `business.mod:22` still says the show offset is 3; the data has 2.
    - `HW10.dat:494,577,660` make a MeshScrap that nothing uses.
    - The scrap cap counts opening stock only, against its comment (`load.run:825-833`).
    - Integer status depends on `let` lines in every run file rather than on the model itself.

## Checked and correct

- The resource balance, courier fees and direction, cash of at least $0 each morning, Janey's 0 or 4-10 hours
  (exactly 0 or 4 on Wednesday), show sales only on 7 Dec, no early filling, and kits online with assembled store and
  show beds.
- Arka's fixes 2 (summed morning rows) and 3 (the pickup may run for an online box) are in main.
- Every order row, price, opening stock, purchase price, batch size and sewing time matches Arka's HW10.dat: 664 units
  and $22,537 of sheet revenue in both.
- The seven shipped tinies have correct hand answers, and the model hits them. The one changed answer
  (ONLINE_EARLY_LATE, $9 to $10) is justified by S63.
- New review tinies all hit their hand answers:
  - the studio drive (three tinies);
  - a pillow made from a studio fleece piece;
  - a large box filling a small-box order;
  - a binding quilt minimum;
  - cash held at $0.

