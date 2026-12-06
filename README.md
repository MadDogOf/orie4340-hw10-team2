# ORIE 4340 HW 10, Team 2

Arka, Jiahua, Lawrence, Skylar, Sulenur. Due **Wednesday, December 9**.

The job: take the five HW 9 models, find out why their optimal plans differ, trace each difference to the model or the
data, and fix them until they all give the same answer. The modeling for the individual part (airline rebooking) is done
on our own and does not go here.

## What we hand in

- **Canvas:** one folder, and nothing else. `models/Instruction_to_run.md`, plus these files from
  `models/lawrence-revised/`: `business.mod`, `HW10.mod`, `HW10.dat`, `load.run`, `HW10.run`, `HW10report.run`,
  `solve_tiny.run`.
  Run `ampl HW10.run` in that folder.
- **Gradescope:** a client-ready PDF with the purchase plan, worker schedule, shipment and delivery plan, production
  plan, and revenue, cost and profit. Final run with tight gap settings and up to 15 minutes of solve time.
- **Gradescope:** a short note on the differences we found and the changes we made. The Q&A is included in that PDF.

## Folders

```
models/<name>/    each person's HW 9 model and data, as handed in, untouched
notes/            Doug's questions and answers, assumptions, the list of differences and fixes
tests/            tiny shared test cases, with the same set and parameter names in every model
final/            the converged model, data and run file
```

## Steps (Brenda's suggested order)

1. Turn equitability off in every model (epsilon very large, Betaweight 0, Slices 1, or remove it).
2. Pool every question asked of Doug and his answers in `notes/`, and update each data set to match.
3. Write down each model's assumptions for the questions nobody asked.
4. Rename sets and parameters in the tiny tests to match each model, run every model on every test, and track down
   each difference in any variable, not only profit.
5. When the tiny tests agree, run the full data. If the models still disagree, make skinny versions (2 products sharing
   a resource, about 4 days, less worker time).
6. Final run at tight tolerances.

## Open points to settle first

- Courier fee: Q39, Q83 and Q99 recorded three different answers. Two of three say studio to garage $30 and garage to
  studio $50. Check Doug's original answer.
- Large box: "large frame" (Q73) or "any 36 inch rod" (Q88)?
- Q28, Q29, Q30, Q36, Q41 and Q44 have no answer.
