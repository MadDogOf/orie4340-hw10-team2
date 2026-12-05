# Changes to Lawrence's model

This folder is a copy of `models/lawrence-revised`. The untouched copy is `../verify/lawrence-pristine/`.
Three model changes, plus solver options and two new tinies (F, G). Each is as small as we could make it.
Every edited line has a comment that cites the S statement.
`diff -ru ../verify/lawrence-pristine .` shows all of them.

## 1. The objective is S82 profit

Why. S82: reported profit is revenue minus purchases, shipping, the seamstress, Janey and courier. A tie-break is named once and is
not part of reported profit. His objective took off a steering charge, `steer[t] = 1 - (1 - decay)^(k-1)`, on every
store and online sale, up to 9.6% on Monday. In his plan that charge was $667.62. That is a large weight, not a
tie-break. A weight that large can trade real dollars for earlier sales, so it is not a tie-break.

Lines.

- `HW10.dat` line 3: `param decay := 0;` (was 0.02). This makes `steer` 0 on every morning, so no code changes.
- `HW10.dat` line 4: `param tie_share := 0.000003;` (new).
- `business.mod` line 7: `param tie_share >= 0 default 0.05;` (new). The default keeps every tiny as it was.
- `load.run` line 283: `else tie_share * min {...} (...)` (was `0.05 * min {...}`).

The penalty stays as a tie-break against needless making, carrying and scrapping. The smallest price gap is $1, so
`alpha` = $0.000003 and each penalty unit costs `alpha / 0.5` = $0.000006. We maximized the penalty account over
the LP relaxation of the whole model: no plan can have more than 62,018.77 penalty units. So the tie-break on any
plan is at most 62,018.77 x $0.000006 = $0.373. Money is in whole dollars, so a plan that earns $1 more always wins.

Reported profit is `CashOut[Settlement] - 400`. `HW10report.run` prints it as "Actual profit".

Effect. With the steering gone, the objective is the cash at settlement less at most $0.373.

## 2. Morning loads add up per resource (AlreadyHere, MorningCargo)

Why. S10 and S65: a box on the morning pickup may hold only goods finished before that morning, and nothing that
arrives on that pickup. S20, S59 and S79: the morning van may also take that morning's pickup. His rows compared
each morning operation with the earlier stock on its own. Two boxes that need the same frame could each count the
same frame, and a frame made that morning filled the gap through `Balance`. His pushed solution does this on
5 December: `AlreadyHere` as rewritten here is short by 2 large plastic frames and 1 medium frame on that day.

Lines, `HW10.mod`.

- `AlreadyHere` (line 52) is now indexed `{r in RESOURCE, t in HORIZON: exists {(t, o) in ACTIVE} (o, r) in PRIOR}`
  and its left side is `sum {(t, o) in ACTIVE: (o, r) in PRIOR} usage * Execute[t, o]`. The right side is unchanged:
  opening stock plus what arrived from earlier mornings (carry, a night return, a box packed on an earlier day).
- `MorningCargo` (line 60) is indexed the same way over `PRIOR_BUY`, and its sum runs over
  `PRIOR union PRIOR_BUY`. The right side is unchanged: earlier stock plus purchases that arrive this morning.
  A morning box on the same resource is in the sum, so a box still cannot use the pickup while the van shares it.
  On this week no resource is in both sets (the van carries fleece, mesh and casing; boxes hold frames, tops,
  packed kits and boxes), so for the week this row is the same as his.

What the rows allow, statement by statement.

- S10: opening stock, a carry from last night, a night return from the studio, and a box packed on an earlier day all
  arrive from an earlier morning, so they count. Every morning box draws on that one pool.
- S65: a purchase that arrives on this pickup and anything made today are not on the right side, so no box holds
  them. That includes the cardboard boxes.
- S20, S59, S79: the morning van may take earlier stock and this morning's pickup.
- Nothing else changed. A late box, a store ship and the night van still use `Balance` only, so they may take today's
  work (S64, S60).

Check. His 900 s plan (`../verify/lawrence/results/HW10.sol.json`, $7,710) breaks none of the new rows. His pushed
plan breaks the two rows above. All six tinies give the same answer as before this change.

## 3. An online box alone may send the pickup out (S63)

Why. S63: an online box may be dropped on the pickup or on the delivery. The spec's optimization list says not to
put the empty-trip rule on the pickup or the delivery. His `NoEmptyTrigger` let the pickup run only if a picked-up
purchase ran, while a late box alone could already send the delivery out.

Lines, `load.run` line 656, next to where the late box joins the delivery's group:

    let GRP := GRP union {('PickupTrip', morning), ('DeliveryTrip', late)};

(was `{('DeliveryTrip', late)}`). The comment above the pickup block (lines 409 to 413) and the comment on
`NoEmptyTrigger` in `HW10.mod` now say the same. The rule still holds for the courier trips; the drive is off.
The rule stays on the pickup and the delivery, but every load that can ride them is now in the group, so it only
forbids a trip with nothing on it, which never pays.

Effect. `TINY_ONLINE_EARLY_LATE` no longer buys a $1 Blank to send the truck: cash $10, objective $9.80 (was $9,
$8.80). Its header now says so. The coin still cannot be packed on the morning it is made, which is what the tiny
tests.

## Solver options

`HW10.run` and `HW10_warm.run` now ask Gurobi for gap 0 (`mipgap=0 mipgapabs=0`) and 900 s. They were 0.1% and
$0.49, with 180 s for the warm run.

## Solve

- Plan: Gurobi, gap 0, warm-started. `results/HW10.sol.json` has S82 profit **$7,809.00** (cash $8,209.00 - $400),
  the same money as ours, and a tie-break of $0.0036. His pushed solve is kept as `results/HW10.sol.pushed.json`.
- Bound: the 900 s runs stopped at the time limit with best bound $8,216.365, so S82 profit is at most
  $8,216.365 + $0.373 - $400 = $7,816.74, that is **$7,816**. Not proven optimal.
- Checks: `../verify/plan_teamops.csv` has 0 violations in `check_plan.py` and 0 broken rows in the blind model's
  readback, both at $7,809.00. Our plan fits this model with frame days left free. The solve table and the money are in
  `../notes/adjustments.md` item 11.

Why his $7,710 was lower. Not the steering. This plan breaks no row of his untouched model, and his own steered
objective scores it $7,393.997 against $7,391.724 for his 900 s plan. His run stopped at the time limit (best bound
$7,458.98) before finding it. His plan ran 2 extra Wednesday courier trips: $100 more courier for $1 more revenue.
Change 1 stands on S82 alone. Changes 2 and 3 cost nothing on this week.

## Tinies after the changes

HiGHS, gap 0. S82 profit = CashOut - opening cash.

| tiny | his model | this model | our model's port |
|---|---|---|---|
| A TWO_LOC_DELAY | $40 | $40 | $40 |
| B ONLINE_EARLY_LATE | $9 | **$10** | $10 |
| C ONLINE_PREPAY | $9 | $9 | $9 |
| C STORE_CASH_LAG | $0 | $0 | $0 |
| D QUILT_PREPAY | $45 | $45 | $45 |
| E BUNDLE_RETURN | $250 | $250 | $250 |
| F MORNING_SHARE (new) | $19 | **$10** = hand | |
| G BOX_SENDS_PICKUP (new) | $0 | **$10** = hand | |

B moves by change 3 only: the $1 Blank was bought just to send the truck. Every other plan is the same line for line.
F catches change 2: his rows let both morning boxes count the one old large box, and a $1 box bought on the pickup
closes `Balance`. With change 3 alone it still gives $19; with change 2 alone it gives $9 (the box is bought to send
the truck). G catches change 3: the only purchase is a $12 box, so his model ships nothing. With change 2 alone it
gives $0; with change 3 alone it gives $10.
