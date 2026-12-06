# HW10 instructions to run the model

Use an AMPL installation that can call Gurobi. Put these files in one folder:

- `business.mod`
- `HW10.mod`
- `HW10.dat`
- `load.run`
- `HW10.run`
- `HW10report.run`
- `solve_tiny.run`

From that folder, run:

```sh
ampl HW10.run
```

The script prints the solver status, `Value`, the best bound, and the daily plan. `Value` is the cash at settlement minus the tie-break. The report's `Actual profit` is sales minus materials, Janey, and the courier. The solve has a 900-second limit and can return a feasible plan with status `limit` and a remaining gap.

## Edit the business data

Make scenario edits in `HW10.dat`. Use `business.mod` to check which rows and indices each table expects.

| To change                                                 | Edit in `HW10.dat`                                                                                                            |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Working dates or starting budget                          | `TIME`, `opening_cash`                                                                                                        |
| Demand, prices, payment timing, and delivery requirements | `ORDERS`, `orders`, `sell_price`, `payment_offset`, `NO_LATE`, `DELIVERED`                                                    |
| Worker availability or hiring costs                       | `WORKERS`, `worker_hours`, `worker_pay`, `worker_minimum`, `worker_place`                                                     |
| Starting stock and purchasing                             | `ITEMS`, `supply_location`, `on_hand`, `BOUGHT`, `batch`, `supply_price`, `supply_minimum`, `shipping`                        |
| Assembly, substitutions, and online packaging             | `BILL`, `bill_amount`, `bill_unit`, `bill_machine`, `SUBS`, `PACK`, `SMALL_BOX`, `package_minutes`                            |
| Trips and transfers                                       | `SHARED_POOL`, `pickup_hours`, `dropoff_hours`, `studio_drive_hours`, `TRANSFERS`, `transfer_cost`, `transfer_offset`, `HAUL` |
| Bundles and prepaid quilt tops                            | `RECIPES`, `recipe_cost`, `recipe_lead`, `recipe_minimum`, `recipe_cap`, `RECIPE_OUT`, `recipe_amount`                        |

For example, to raise the Wednesday order for `LargeMetalFleece` from 4 to 5, edit the existing `'Store' 'LargeMetalFleece' 'Wed 3 Dec' 4` row under `param orders`. Keep names consistent across related tables and use the units specified on each row. The loader converts hours to minutes and yards to inches.

## Write and run a tiny dataset

Copy the sample closest to the rule you want to test. Keep the horizon and quantities small enough to calculate the expected plan by hand. Set a unique `tiny_label` and write the expected result in a `#` comment. List the working days in `TIME`. The loader adds `Settlement` automatically. For each worker, supply a `worker_unit` and fill in `worker_hours` for every working day, including days with zero hours.

Save this payment-timing example in the same folder as `TINY_STORE_READY_data.dat`.

```ampl
# Expect one Day1 shipment, $10 in the Day2 Wallet, and $10 CashOut.
param tiny_label := 'STORE_READY';
set TIME := 'Day1' 'Day2';
param opening_cash := 0;
param decay := 0.02;
param pickup_hours := 0;
param dropoff_hours := 0;
param default_location := 'Garage';
set WORKERS := ;
set ITEMS := 'Coin';
param supply_unit := 'Coin' 'ea';
param on_hand := 'Coin' 'Day1' 1;
set BOUGHT := ;
set CUSTOMERS := 'Store';
set NO_LATE := 'Store';
param payment_offset := 'Store' 1;
set ORDERS := ('Store', 'Coin');
param orders := 'Store' 'Coin' 'Day1' 1;
param sell_price := 'Store' 'Coin' 10;
```

Run it at the AMPL prompt from that folder.

```ampl
reset;
option solver gurobi;
model business.mod;
data TINY_STORE_READY_data.dat;
include load.run;
include solve_tiny.run;
```

Compare the printed status, `Value`, and daily operations with the expected result. The tiny report prints operation quantities above `0.5`.
