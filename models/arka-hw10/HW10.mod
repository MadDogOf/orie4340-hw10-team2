# HW10.mod - Doug's week of 3-8 December 2025, built to the team spec S1-S84 (notes/team_model_spec.md).
# One period a day. x made, y shipped, u stock, z batches bought, w cash; a usage, b supply, c price,
# d demand, o batch size, p batch cost. Machines are left out: 24 hours never binds a 10-hour worker (S24).

## Items and people
set T ordered;                                  # December dates; t-1 is the day before
set LOC;                                        # Garage, Studio
set RAW;                                        # bought: rods, legs, fabric, boxes, quilt tops; fleece piece
set PROD;                                       # made: tops, pillow, assembled beds
set ITEM := RAW union PROD;                     # anything stocked
set FRAME;                                      # four rods and four legs; no time, so never stocked
set MAKEAT within {PROD, LOC};                  # Doug serges and assembles at the garage, Janey sews (S25)
param a {PROD, ITEM union FRAME} default 0;     # used per unit made; -1 is a by-product (S73, S84)
param fa {FRAME, ITEM} default 0;               # what one frame is made of
param aflat {n in PROD, i in ITEM} := a[n,i] + sum {f in FRAME} a[n,f] * fa[f,i];   # frames opened up
param makemins {MAKEAT};                        # serging, sewing or assembly (S28, S29)
param dougmins;                                 # Doug's day, trips and packing included (S16, S17)
param packmins;                                 # per online box (S55)
param wage;                                     # Janey, per hour, paid when she arrives (S14)
param hmin;  param hmax {T};                    # her fewest and most hours on a day she comes (S15, S22)

## Orders
set CHAN;                                       # Store, Online, DogShow
set VIA;                                        # Pickup and Delivery (trips of ours), Grandpa
set SHIPBY within {CHAN, VIA};                  # how each channel may go (S19, S63)
set LATE within CHAN;                           # may be filled late, through 8 Dec (S70)
param paylag {CHAN};                            # mornings from drop to cash (S8, S9, S11)
set ORDER dimen 2;                              # (sheet item, channel)
param c {ORDER};  param d {ORDER, T} default 0; # sheet price; units ordered each day
param kit {ORDER, ITEM union FRAME} default 0;  # parts boxed instead of an assembled bed (S30, S31, S76)
param draw {(j,k) in ORDER, i in ITEM} :=       # what one unit sold takes from stock
  if exists {m in ITEM union FRAME} kit[j,k,m] > 0
  then kit[j,k,i] + sum {f in FRAME} kit[j,k,f] * fa[f,i] else if i = j then 1;
set UPTO {k in CHAN, t in T} := {s in T: s <= t and (k in LATE or s = t)};   # orders a fill on t answers
param due {(j,k) in ORDER, t in T} := sum {s in UPTO[k,t]} d[j,k,s];         # most filled by t (S70)
set BOX within RAW;  param big {BOX} binary;    # the large box fits anything (S54)
set ROD36 within RAW;                           # a 36-inch rod needs the large box (S53)
set ONLINE := setof {(j,'Online') in ORDER} j;  # sold online, one unit a box
set FIT := {j in ONLINE, bx in BOX: big[bx] or sum {i in ROD36} draw[j,'Online',i] = 0};   # S75
param boxuse {(j,bx) in FIT, i in ITEM} := draw[j,'Online',i] + (if i = bx then 1);     # one packed box

## Purchases and trips
set BUY;                                        # including the fabric and metal bundles (S40, S77)
set BUYAT within {BUY, LOC};                    # only the fabric bundle may go to the studio (S36)
set PICKED within BUY;                          # no shipping charge, so Doug picks it up (S36)
param o {BUY, ITEM} default 0;  param p {BUY};  # one batch: what it brings, its cost with shipping
param lag {BUY} default 0;                      # quilt tops arrive two days after paying (S46)
param zmin {BUY} default 0;                     # fewest batches on a day it is bought (S38, S46)
param zcap {BUY} default Infinity;              # and most, where the letter gives a cap (S46)
set LIMITED := {q in BUY: zmin[q] > 0 or zcap[q] < Infinity};
param w0;                                       # cash on the first morning (S6)
param b {ITEM, T} default 0;                    # sheet supply at the garage
set TRIP;                                       # pickup, delivery, courier each way, Doug's drives
param tripmins {TRIP} default 0;  param fee {TRIP} default 0;   # Doug's minutes (S18, S66); paid that morning
set DIR;  param orig {DIR} symbolic in LOC;  param dest {DIR} symbolic in LOC;   # G2S, S2G: from, to
set ROUTE dimen 3;                              # (direction, ride, trip); the ride only names it
param overnight {ROUTE} binary;                 # 1 arrives at night, usable tomorrow (S59, S60, S79, S80)
set MOVES within {ITEM, DIR};                   # materials go out; tops, pillows, leftovers come back
set LANE := setof {(e,r,g) in ROUTE} (e,g);    # (direction, trip) pairs that carry goods
param night {(e,g) in LANE} := max {(e,r,g) in ROUTE} overnight[e,r,g];   # 1 at night
set LOAD := {i in ITEM, (e,g) in LANE: (i,e) in MOVES};   # what a van or drive may carry
set AMLOAD := setof {(i,e,g) in LOAD: night[e,g] = 0} (i, orig[e]);   # what a morning ride can take

## Big-Ms from the data. zcash is the spec's cash cap; zmax also caps a day by what all orders could use
param work {l in LOC, t in T} := if l = 'Garage' then dougmins else 60 * hmax[t];   # most minutes a day
param zcash {q in BUY} := floor((w0 + sum {(j,k) in ORDER, t in T} c[j,k] * d[j,k,t]) / p[q]);
param M {i in ITEM} := sum {t in T} b[i,t] + sum {q in BUY} o[q,i] * zcash[q]   # most of i the week holds
  + sum {(n,l) in MAKEAT, t in T} (if n = i then 1 else max(0, -aflat[n,i]))
      * floor(work[l,t] / makemins[n,l]);
param rawper {n in PROD, i in RAW} :=           # raw i in one n, counting its top's
  max(0, aflat[n,i] + sum {m in PROD} aflat[n,m] * aflat[m,i]);
param use {i in RAW} := sum {(j,k) in ORDER, t in T} d[j,k,t]   # raw i all orders take, a box per online unit
  * (draw[j,k,i] + sum {n in PROD} draw[j,k,n] * rawper[n,i] + (if k = 'Online' and i in BOX then 1));
param need {i in RAW} := use[i]                                  # plus small tops for pillow pieces (S84)
  + sum {n in PROD, r in RAW: aflat[n,r] < 0} use[r] / -aflat[n,r] * rawper[n,i];
param zmax {q in BUY} := if zcap[q] < Infinity then zcap[q]
  else max(zmin[q], min(zcash[q], max {i in RAW: o[q,i] > 0} ceil(need[i] / o[q,i])));

## Tie-break. Not cash, and not part of reported profit (S82). Same weights as the operations model,
## except a yard of fabric is one supply unit: stock is kept in inches, so the charge is divided by unit.
param decay;                 param stock_pen;             # later cash; overnight hold, per supply unit
param scrap_pen;             param account_unit;          # thrown out, per supply unit; alpha divisor
param alpha_frac;                                         # alpha is this share of the smallest price gap
param unit {ITEM} default 1;                              # 36 when an inch-stocked item is bought by the yard
param steer {t in T} := 1 - (1 - decay) ^ (ord(t, T) - 1);   # 0 on the first morning
set GAP dimen 4 := {(j,k) in ORDER, (n,m) in ORDER:
  c[j,k] > 0 and c[n,m] > 0 and c[j,k] >= c[n,m] + 1};
param alpha := if card(GAP) = 0 then 0
  else alpha_frac * min {(j,k,n,m) in GAP} (c[j,k] - c[n,m]);

## Decisions
var x {MAKEAT, T} integer >= 0;                                     # made
var y {(j,k) in ORDER, g in VIA, T: (k,g) in SHIPBY} integer >= 0;  # shipped
var u {ITEM, LOC, T} >= 0;                                          # stock at night
var z {BUYAT, T} integer >= 0;                                      # batches, by the morning paid
var buys {LIMITED, T} binary;                                       # bought that day
var pack {FIT, T} integer >= 0;                                     # online boxes packed
var early {FIT, T} integer >= 0;                                    # of those, packed before the pickup
var held {ONLINE, T} >= 0;                                          # packed boxes kept overnight
var move {LOAD, T} integer >= 0;                                    # carried between garage and studio
var go {TRIP, T} binary;                                            # the trip runs
var h {T} integer >= 0;  var hire {T} binary;                       # Janey's hours (S83); she comes
var w {T} >= 0;                                                     # cash after the morning (S81)
var scrap {RAW, LOC, T} >= 0;                                       # raw thrown out that morning; nothing is paid for it

var Sold {(j,k) in ORDER, t in T} = sum {(k,g) in SHIPBY} y[j,k,g,t];     # filled, any way
var Bought {i in ITEM, l in LOC, t in T} =                          # early in the day (S37, S46)
  sum {(q,l) in BUYAT: t - lag[q] in T} o[q,i] * z[q,l,t-lag[q]];
var Arrive {i in ITEM, l in LOC, t in T, nt in 0..1} =             # nt 1: at night, usable tomorrow
  sum {(i,e,g) in LOAD: dest[e] = l and night[e,g] = nt} move[i,e,g,t];
var Leave {i in ITEM, l in LOC, t in T, nt in 0..1} =              # nt 0: a morning load
  sum {(i,e,g) in LOAD: orig[e] = l and night[e,g] = nt} move[i,e,g,t];
var Ready {i in ITEM, l in LOC, t in T} =                           # at hand when the day starts
  (if l = 'Garage' then b[i,t]) + (if t > first(T) then u[i,l,t-1] + Arrive[i,l,t-1,1]);
var Drawn {i in ITEM, t in T} =                                     # taken at the garage for customers (S62)
  sum {(j,k) in ORDER: k <> 'Online'} draw[j,k,i] * Sold[j,k,t]
  + sum {(j,bx) in FIT} boxuse[j,bx,i] * pack[j,bx,t];
var EarlyUse {i in ITEM, t in T} = sum {(j,bx) in FIT} boxuse[j,bx,i] * early[j,bx,t];   # in pickup boxes
var Minutes {l in LOC, t in T} = sum {(n,l) in MAKEAT} makemins[n,l] * x[n,l,t]
  + (if l = 'Garage' then packmins * sum {(j,bx) in FIT} pack[j,bx,t]
                         + sum {g in TRIP} tripmins[g] * go[g,t]);
var Revenue {k in CHAN, t in T} = sum {(j,k) in ORDER} c[j,k] * Sold[j,k,t];   # sheet price of units filled
var CashOut {t in T} =                                              # buys, Janey, courier
  sum {(q,l) in BUYAT} p[q] * z[q,l,t] + wage * h[t] + sum {g in TRIP} fee[g] * go[g,t];
var StockPen =                                                      # account units, not dollars
  sum {i in ITEM, l in LOC, t in T: t < last(T) or i in RAW} (stock_pen / unit[i]) * u[i,l,t]
  + sum {j in ONLINE, t in T: t < last(T)} stock_pen * held[j,t];   # a made good is not held Monday
var ScrapPen =                                                      # same fee any morning it is thrown out
  sum {i in RAW, l in LOC, t in T} (scrap_pen / unit[i]) * scrap[i,l,t];
var SteerPen =                                                      # store and online only; the show check is not cash
  sum {k in CHAN, t in T: paylag[k] < 2} steer[t] * Revenue[k,t];
var TieBreak = (alpha / account_unit) * (StockPen + ScrapPen) + SteerPen;

## Rules
subject to Balance {i in ITEM, l in LOC, t in T}:
  u[i,l,t] = Ready[i,l,t] + Bought[i,l,t] + Arrive[i,l,t,0] - Leave[i,l,t,0] - Leave[i,l,t,1]
    + (if (i,l) in MAKEAT then x[i,l,t]) - sum {(n,l) in MAKEAT} aflat[n,i] * x[n,l,t]
    - (if l = 'Garage' then Drawn[i,t]) - (if i in RAW then scrap[i,l,t]);
subject to Morning {(i,l) in AMLOAD, t in T}:       # leaves before work: dawn stock, today's buys (S59, S79)
  Leave[i,l,t,0] + (if l = 'Garage' then EarlyUse[i,t]) <= Ready[i,l,t] + Bought[i,l,t];
subject to PickupBox {i in ITEM, t in T}:           # nor today's buys, which ride that pickup (S10, S65)
  EarlyUse[i,t] <= Ready[i,'Garage',t];
subject to Held {j in ONLINE, t in T}:              # paid the morning dropped, maybe days after packing (S9)
  held[j,t] = (if t > first(T) then held[j,t-1]) + sum {(j,bx) in FIT} pack[j,bx,t] - Sold[j,'Online',t];
subject to PickupDrop {j in ONLINE, t in T}:        # last night's boxes or this morning's (S10)
  y[j,'Online','Pickup',t] <= (if t > first(T) then held[j,t-1]) + sum {(j,bx) in FIT} early[j,bx,t];
subject to Early {(j,bx) in FIT, t in T}: early[j,bx,t] <= pack[j,bx,t];
subject to Demand {(j,k) in ORDER, t in T}: sum {s in UPTO[k,t]} Sold[j,k,s] <= due[j,k,t];   # S70
subject to ShipTrip {(j,k) in ORDER, g in VIA inter TRIP, t in T: (k,g) in SHIPBY}:   # S19, S63
  y[j,k,g,t] <= due[j,k,t] * go[g,t];
subject to BuyTrip {(q,l) in BUYAT, t in T: q in PICKED}: z[q,l,t] <= zmax[q] * go['Pickup',t];
subject to PickupReason {t in T}:                 # a purchase, or an online box that earns its price [S63]
  go['Pickup',t] <= sum {(q,l) in BUYAT: q in PICKED} z[q,l,t]
    + sum {(j,k) in ORDER, (k,g) in SHIPBY: g = 'Pickup'} y[j,k,g,t];
subject to MinBuy {q in LIMITED, t in T}: sum {(q,l) in BUYAT} z[q,l,t] >= zmin[q] * buys[q,t];
subject to MaxBuy {q in LIMITED, t in T}: sum {(q,l) in BUYAT} z[q,l,t] <= zmax[q] * buys[q,t];
subject to MoveTrip {(i,e,g) in LOAD, t in T}: move[i,e,g,t] <= M[i] * go[g,t];   # S58, S66
subject to Doug {t in T}: Minutes['Garage',t] <= dougmins;
subject to Janey {t in T}: Minutes['Studio',t] <= 60 * h[t];
subject to HireMin {t in T}: h[t] >= hmin * hire[t];
subject to HireMax {t in T}: h[t] <= hmax[t] * hire[t];
subject to Cash {t in T}:                           # everything is paid in the morning (S14, S37, S46, S61)
  w[t] = (if t > first(T) then w[t-1] else w0) - CashOut[t]
    + sum {(j,k) in ORDER: t - paylag[k] in T} c[j,k] * Sold[j,k,t-paylag[k]];
set ARRIVED := {i in RAW: sum {t in T} b[i,t] + sum {q in BUY} o[q,i] > 0};
subject to ScrapArrived {i in ARRIVED, t in T}:     # thrown-out purchases cannot exceed what has come in
  sum {l in LOC, s in T: s <= t} scrap[i,l,s]
  <= sum {s in T: s <= t} (b[i,s] + sum {l in LOC} Bought[i,l,s]);
var Profit = sum {k in CHAN, t in T} Revenue[k,t] - sum {t in T} CashOut[t];   # S82, the reported number
maximize Value: Profit - TieBreak;                  # the tie-break is not cash

## Speed-up cuts: each keeps an optimal plan (spec, Optimizations)
set VAN := setof {(e,g) in LANE} g;                 # courier trips and Doug's drives
subject to NoEmpty {g in VAN, t in T}: go[g,t] <= sum {(i,e,g) in LOAD} move[i,e,g,t];
subject to LastVan {g in VAN: forall {(e,g) in LANE} (night[e,g] = 1 or dest[e] = 'Studio')}:
  go[g,last(T)] = 0;                                # nothing it carries can still be sold
subject to EndEmpty {n in PROD, l in LOC: forall {i in ITEM} aflat[n,i] >= 0}:
  u[n,l,last(T)] = 0;                               # no salvage (S39); a small top may stay for its piece
