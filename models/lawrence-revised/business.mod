# Business tables. The loader turns these into operations. Amounts stay in the
# unit on the row; the loader converts yards to inches and hours to minutes. [S42]

set TIME ordered;                                          # the six dates, Wednesday through Monday [S1, S2]
param opening_cash >= 0;                                   # [S6]
param decay >= 0, < 1;                                     # steering only, not cash
param tie_share >= 0 default 0.05;                         # tie-break per unit made, as a share of the smallest price gap [S82]
param pickup_hours >= 0;                                   # [S18]
param dropoff_hours >= 0;                                  # [S18]
param default_location symbolic;                           # the garage [S62]
param online_shared_trips binary default 0;                # an online box may ride either trip [S63]
param package_minutes >= 0 default 0;                      # [S55]
param package_worker symbolic default '';
param studio_drive_hours >= 0 default 0;                   # 2.5 hours a ride; 0 leaves the drive out [S66]
param studio_drive_worker symbolic default '';
param tiny_label symbolic default '';                      # set by a tiny data file; blank on the week

set CUSTOMERS;
set NO_LATE within CUSTOMERS default {};                   # the dog show [S4]
set DELIVERED within CUSTOMERS default {};                 # store ships need the delivery
set SHARED_POOL default {};                                # Doug does both trips [S21]
set SMALL_BOX default {};                                  # online items with no 36-inch rod [S53]
param payment_offset {CUSTOMERS} integer >= 0 default 1;   # store 1, online 0, show 3 [S8, S9, S11]

set WORKERS;
param worker_unit {WORKERS} symbolic;
param worker_hours {WORKERS, TIME} >= 0;
param worker_pay {WORKERS} default 0;
param worker_minimum {WORKERS} >= 0 default 0;
set WORKER_PLACE within WORKERS default {};
param worker_place {WORKER_PLACE} symbolic;

set ITEMS;
param supply_unit {ITEMS} symbolic;
param supply_location {ITEMS} symbolic default '';
param on_hand {ITEMS, TIME} >= 0 default 0;
set BOUGHT within ITEMS default {};
param batch {BOUGHT} >= 0;
param supply_price {BOUGHT} >= 0;
param supply_minimum {BOUGHT} >= 0 default 0;
param scrap_value {ITEMS} >= 0 default 0;
param shipping {BOUGHT} >= 0 default 0;

set ORDERS dimen 2 default {};
param orders {ORDERS, TIME} >= 0 default 0;
param sell_price {ORDERS} default 0;
set PACK dimen 2 default {};

set BILL dimen 2 default {};
param bill_amount {BILL};
param bill_unit {BILL} symbolic;
param bill_place {item in setof {(it, uses) in BILL} it} symbolic default '';
param bill_machine {BILL} symbolic default '';

set SUBS dimen 3 default {};
param sub_amount {SUBS};
param sub_unit {SUBS} symbolic;
param sub_penalty {SUBS} default 0;
param sub_mix {SUBS} binary default 1;
param sub_machine {SUBS} symbolic default '';

set TRANSFERS default {};
param origin {TRANSFERS} symbolic;
param destination {TRANSFERS} symbolic;
param transfer_cost {TRANSFERS} >= 0;
param transfer_offset {TRANSFERS} integer >= 0;
set HAUL dimen 2 default {};

set RECIPES default {};
param recipe_cost {RECIPES} >= 0;
param recipe_lead {RECIPES} integer >= 0 default 0;
param recipe_minimum {RECIPES} >= 0 default 1;
param recipe_pickup {RECIPES} binary default 1;
param recipe_place {RECIPES} symbolic default '';
param recipe_alternate {RECIPES} symbolic default '';
param recipe_cap {RECIPES, TIME} default Infinity;
set RECIPE_OUT dimen 2 default {};
param recipe_amount {RECIPE_OUT};
param recipe_unit {RECIPE_OUT} symbolic;
