# Constraints only. load.run already built the graph.
# HORIZON is the working days plus the settlement morning.

# Steering grows with the morning index. It is not cash. Settlement uses the last morning's rate.
param steer {t in HORIZON} :=
    1 - (1 - decay) ^ (if t in OP_TIME then ord(t, OP_TIME) - 1 else card(OP_TIME));

param indicator_M default 1000000;
param big_m {(t, o) in ACTIVE} :=
    if op_max[t, o] < Infinity then op_max[t, o] else indicator_M;

var Execute {(t, o) in ACTIVE} integer >= 0, <= op_max[t, o];
# A minimum above 1 (Janey's 4 hours, a rod minimum, a quilt order) needs a switch. [S15, S38, S46]
var Used {(t, o) in ACTIVE: op_min[o] > 1} binary;
var ObjectivePenalty >= 0;

# Cash at settlement, minus the tie-break (decay is 0, so only the penalty account). Reported profit is the cash. [S6, S7, S82]
maximize Value:
    Execute[last(HORIZON), cashout_op] - ObjectivePenalty;

# Used this morning = on hand + what earlier operations produced for this morning.
# Money cannot be spent before it arrives, so the balance stays at least 0. [S81]
subject to Balance {r in RESOURCE, t in HORIZON}:
    sum {(t, o) in ACTIVE: (o, r) in BOR} usage[o, r] * Execute[t, o]
    = supply[r, t]
      + sum {(r, t, o, s) in ARRIVAL: (s, o) in ACTIVE}
          arrival_qty[r, t, o, s] * Execute[s, o];

subject to TurnOn {(t, o) in ACTIVE: op_min[o] > 1}:
    Execute[t, o] <= big_m[t, o] * Used[t, o];

subject to Minimum {(t, o) in ACTIVE: op_min[o] > 1}:
    Execute[t, o] >= op_min[o] * Used[t, o];

# A transfer needs its courier or its drive. A morning online box needs the pickup.
# A store ship or a late online box needs the delivery. [S19, S61, S63]
subject to NeedsTrigger {(t, o) in ACTIVE: card {g in OPERATIONS: (o, g) in ACTIVATION} > 0}:
    Execute[t, o]
    <= big_m[t, o]
       * sum {g in OPERATIONS: (o, g) in ACTIVATION and (t, g) in ACTIVE} Execute[t, g];

# A courier trip or a drive cannot run with nothing on it. The pickup needs a picked-up
# purchase or a morning online box; the box alone may send the truck. [S58, S61, S63]
subject to NoEmptyTrigger {(t, g) in ACTIVE:
        card {m in OPERATIONS: (g, m) in ACT_GROUP and (t, m) in ACTIVE} > 0}:
    Execute[t, g]
    <= sum {m in OPERATIONS: (g, m) in ACT_GROUP and (t, m) in ACTIVE} Execute[t, m];

# Morning return, and a box packed for the morning van: only goods from an earlier morning.
# A same-day make does not count. One row per resource and morning adds up every morning
# load, so two boxes cannot both count the same frame or box. [S10, S65, S79]
subject to AlreadyHere {r in RESOURCE, t in HORIZON: exists {(t, o) in ACTIVE} (o, r) in PRIOR}:
    sum {(t, o) in ACTIVE: (o, r) in PRIOR} (if (o, r) in BOR then usage[o, r] else 1) * Execute[t, o]
    <= supply[r, t]
       + sum {(r, t, src, s) in ARRIVAL: (s, src) in ACTIVE and ord(s, HORIZON) < ord(t, HORIZON)}
           arrival_qty[r, t, src, s] * Execute[s, src];

# Morning outbound: earlier goods, plus a purchase picked up this morning. The morning boxes
# share that stock and cannot use the pickup, so they are in the sum too. [S20, S59, S65, S79]
subject to MorningCargo {r in RESOURCE, t in HORIZON: exists {(t, o) in ACTIVE} (o, r) in PRIOR_BUY}:
    sum {(t, o) in ACTIVE: (o, r) in PRIOR union PRIOR_BUY}
        (if (o, r) in BOR then usage[o, r] else 1) * Execute[t, o]
    <= supply[r, t]
       + sum {(r, t, src, s) in ARRIVAL: (s, src) in ACTIVE and ord(s, HORIZON) < ord(t, HORIZON)}
           arrival_qty[r, t, src, s] * Execute[s, src]
       + sum {(r, t, src, s) in ARRIVAL: (s, src) in ACTIVE
              and ord(s, HORIZON) = ord(t, HORIZON) and match(src, 'Acquire::') = 1}
           arrival_qty[r, t, src, s] * Execute[s, src];

# Scrap of a purchased raw cannot exceed the amount that has arrived. [S39]
subject to Cumulative {(o, t) in CUM}:
    sum {(s, o) in ACTIVE: s in OP_TIME and ord(s, OP_TIME) <= ord(t, OP_TIME)} Execute[s, o]
    <= cum_max[o, t];

# The tie-break is the decayed revenue (0, since decay = 0) plus a tiny charge on the penalty account.
# It is not part of reported profit. Wallet, CashOut, and the receivable are not steered. [S82]
subject to PenaltyDef:
    ObjectivePenalty
    = (alpha / 0.5) * Execute[last(HORIZON), penaltyout_op]
      + sum {(t, o) in ACTIVE: o not in INTERNAL}
          steer[t] * (if (o, 'Money') in BOP then produce[o, 'Money'] else 0) * Execute[t, o];
