# Review of model-spec.md

A skeptical read of S1-S80 and O8 against Doug's answers (`questions-and-answers.md`), the
week 9 sheet, and the earlier letters where the spec itself cites them. Most important first. "Plan" means whether a
model that changes this would give a different plan. Nothing here was solved. Where a profit effect is uncertain,
it says so.

## 1. O8 and S58: the courier pair is the minority reading

- **Statement.** S58 and O8 assume $30 garage to studio and $50 studio to garage (A39), "because Lawrence and Skylar
  both use it".
- **Problem.** That reason is about which code uses the pair, not what Doug said. Two of the three recorded answers
  give the other direction. A83 (Sulenur): $30 Janey to Doug, $59 Doug to Janey. A99 (Jiahui): $30 studio to garage,
  $50 garage to studio. The code count is also 2 to 2. Jiahui uses 50 out and 30 back, and Sulenur uses 59 and 30.
  Each of them used the answer to their own question. The spec then lists Jiahui's S58 as broken for following A99.
  The handout says Doug's answers were consistent, so the three disagree only through copying errors. The fewest
  errors that explain all three are A39 written backwards and $59 a typo for $50.
- **Better reading.** $50 garage to studio, $30 studio to garage. Make the two fees parameters and sweep the A39 pair
  and $59 outbound as what-ifs.
- **Answers.** A83, A99 against A39. Arka's notes reached the same view on 3 December.
- **Plan.** Maybe. If the plan stays the same, profit moves by $20 for each outbound trip more than returns. The plan
  can also change, because each outbound trip that is avoided now saves $50. That makes the fabric bundle sent
  straight to the studio, larger and fewer outbound loads, and Doug's morning drive worth more. This needs a run.

## 2. S73 and S68: the pillow has no recipe

- **Statement.** S73 gives fabric, casing and frames. S68 says fleece scrap may ride back "because the pillow uses it".
- **Problem.** No statement says what a pillow uses or where the scrap comes from. A model built only from the spec
  has no pillow bill. The HW5 letter is the only source. The 6 x 18 piece left from a small fleece top makes one small
  pillow. Medium and large tops leave no piece, because they use the full 30-inch width. The HW7 data (`doug7.dat`
  lines 53 and 79) has `SmallFleeceTop, FleecePiece -1` and `SmallPillow, FleecePiece 1`. The sheet has no opening
  scrap.
- **Better reading.** Add a statement. Each small fleece top makes one fleece piece where it is sewn. A pillow uses
  one piece and nothing else. Pieces start at zero. A piece made at the studio is used there by Janey, or rides back
  (S68).
- **Answers.** HW5 letter (earlier layer, the final layer is silent), A66, A77 ("help him get rid of fleece scraps").
- **Plan.** Yes. Pillow orders are 76 at stores, 20 at the show, 12 online and 5 in the spoiled bundles. The number
  of small fleece tops caps all of them. A model without the rule can make pillows from nothing.

## 3. S5: show goods made on 7 December reach the show

- **Statement.** S5: "Show goods do not have to be finished on 6 December." In a model with one period per day, this
  lets Doug's 7 December assembly and a seamstress delivery on 7 December be sold at the show.
- **Problem.** A57 only drops the 6 December deadline. It says "whatever works to get them to the show on the show
  day". It does not say that work done on 7 December gets there. A56 says Grandpa always takes the products, so they
  leave the garage on the show day. A same-period rule assumes he leaves after Doug's full 10-hour day, and no answer
  supports that. S5 also does not say which 7 December sources count. S60 already rules out Janey's 7 December tops.
  Doug's assembly that day and the seamstress's delivery that day are not mentioned.
- **Better reading.** The show takes the garage stock on the morning of 7 December. That covers everything finished
  through 6 December, the 6 December night return (usable the next morning, S60), and an early delivery from the
  seamstress on 7 December (she lives next door, A71). Doug's 7 December assembly does not reach the show. Make it a
  0/1 parameter, `show_same_day`, and report both.
- **Answers.** A56, A57, A60, A71, A104.
- **Plan.** Yes for the daily schedule. The 30 show beds (10 small fleece, 10 small mesh, 10 small quilt) take 150 of
  Doug's minutes, and those must move to 6 December or earlier. Quilt timing is tight. The first order on 3 December
  arrives 5 December. With 5 a day, deliveries on 5, 6 and 7 December give 15 small tops, exactly the 10 beds plus 5
  tops the show orders. Under this reading the 7 December delivery can only be sold as loose tops. The profit effect
  needs a run.

## 4. Missing: cash may not go negative

- **Statement.** S6 ($400 to start) and S7 (no end-of-week minimum). No statement says the balance stays at or above
  zero during the week.
- **Problem.** Without that rule, the $400 start limits nothing. The HW5 letter is explicit: no bank surcharge from
  letting the balance go negative. Every earlier model kept cash at zero or more at each payment time.
- **Better reading.** Cash is at least 0 after each morning's payments: shipped and picked-up purchases, the seamstress,
  Janey on arrival, and both courier trips (S61 says both are paid that morning).
- **Answers.** A59, A75, HW5 letter, A78/A102.
- **Plan.** Yes for any model that leaves it out.

## 5. Missing: the objective

- **Statement.** None. S13 says Doug is not paid in cash and that "a non-cash tie-break is not ruled out". S11 moves
  show cash past the week. S70 allows late filling.
- **Problem.** The handout asks the team to converge on the same plan, not only the same profit. The spec never says
  what is maximized. These are open: whether show revenue counts even though its cash comes after 8 December; whether
  a late store or online sale earns the full sheet price; whether Doug's $5 an hour (A74) is in the objective;
  whether equitability is off (the HW10 handout says turn it off).
- **Better reading.** Profit = revenue from every order filled in the week (show included, at the sheet price, with
  no late penalty) minus purchases, shipping, the seamstress, Janey's wages and courier fees. No salvage (S72). No
  equitability rows. Any tie-break (Doug's $5 an hour, or a small bonus for filling early) is named once, with its
  weight, and taken out of the reported profit.
- **Answers.** A49, A50, A61, A74, A111, HW10 handout.
- **Plan.** Yes for tie-breaking and for the profit each model reports.

## 6. Missing: no order filled before its date, and show sales only on 7 December

- **Statement.** S4 and S70 say when an order may be filled late. Neither says it may not be filled early.
- **Problem.** If a model lets a 5 December store order be delivered on 4 December, it gets earlier cash, and cash
  binds at $400. If it lets show goods "ship" on 5 December, a lag of 2 or 3 days pays on 7 or 8 December, inside the
  week. That breaks S11's reason.
- **Better reading.** For each order line, cumulative filled is at most cumulative ordered. A show sale happens on
  7 December only.
- **Answers.** A50, A60, S11, HW9 sheet.
- **Plan.** Yes for any model whose shipping logic allows early filling.

## 7. S20 and S64: store-delivery timing is left open, but an earlier letter settles it

- **Statement.** S20 and S64: "No answer states the clock time of a store delivery," and no answer says whether it is
  before or after that day's making.
- **Problem.** A model has to pick one, and models that pick differently will give different plans. Leaving it open
  breaks the claim that the spec defines one correct model. A43's "any deliveries made" could be read as Doug's store
  trip in the morning. S20 rejects that reading, but cites nothing.
- **Better reading.** Store delivery comes after the day's building. The HW7 letter gives Doug's day in that order:
  "2 for pick up of supplies, 8 building, and 2 more for delivering products to stores". The final layer is silent,
  so the earlier letter applies. So a good Doug makes on day t can go to a store on day t, and an online box on that
  trip may hold it (S64). Goods from the studio still wait for the next morning (S60). Read A43's "deliveries" as
  supplier deliveries arriving at the garage, which A10 puts early in the day.
- **Answers.** HW7 letter, A10, A43, A45, A92.
- **Plan.** Yes, between models that read it differently.

## 8. Missing: show beds are assembled

- **Statement.** S76 says online beds ship as kits and "a store bed is still assembled". Nothing covers show beds.
- **Problem.** A model could treat the show's small fleece, small mesh and small quilt beds as kits and save 150
  minutes of Doug's time.
- **Better reading.** Show beds are assembled, at 5 minutes each, as in every earlier show week. A kit is only for
  shipping (A86 is an online question). The spoiled bundle stays without assembly (A2, S31).
- **Answers.** A47, A86, A87, A110.
- **Plan.** Yes for any model that treats them as kits.

## 9. Missing: what is a whole number

- **Statement.** S14 and S15 pay Janey "per hour for the hours she is hired". No statement says which quantities are
  whole numbers.
- **Problem.** The HW7 letter says she is paid "for the scheduled hours when she arrives", and every earlier model
  hired her in whole hours. Products, batches, trips and boxes are also whole. A model with fractional hours finds a
  different optimum.
- **Better reading.** Janey's hours are whole hours each day, 0 or 4 to 10 (exactly 0 or 4 on Wednesday). Units
  made, filled and bought, batches, boxes and trips are whole numbers. Fabric in inches may stay continuous.
- **Answers.** HW7 letter, A51.
- **Plan.** Possibly. Fractional hours save part of an hour's wage.

## 10. Optimizations, "Move only goods the other place can use": this rule conflicts with S25, S27 and S33

- **Statement.** The return van carries "the tops, the pillow inputs, fleece scrap, fleece, mesh, and casing". The
  morning van carries "loops". "Mesh scrap rides back only while a bag can still be made."
- **Problem.** Janey sews pillows at the studio (S25), and every finished good passes through the garage (S62). The
  finished pillow is not on the return list, so a model that follows this list strands her pillows. Loops and bags
  are gone (S27, S33).
- **Better reading.** The return list is the six tops, the pillow, fleece pieces, fleece, mesh and casing. The
  outbound list is fleece, mesh and casing. Delete the loops and bag clauses.
- **Answers.** A62, A63, A67, A76.
- **Plan.** Only for a model that copies the list literally. In that model, Janey's pillows never sell.

## 11. S46: misreads the per-size limit (no plan change)

- **Statement.** "No answer says whether one shared limit covers the sizes."
- **Problem.** A25 says "max production of 5 per size per day", and A109 says "5 of each size". Both say the limit is
  per size.
- **Better reading.** 5 a day for each size separately, a minimum of 3 per size when ordered, and no substitution
  between sizes (A109).
- **Answers.** A25, A109.
- **Plan.** No. Only small tops are worth buying this week.

## Checked and holding

- **S19, one pickup and one delivery a day.** This holds. Purchases arrive early (A10), and one pickup can visit
  several suppliers (A97). Online money arrives the morning of the drop, and either trip can carry boxes (A92). A
  second trip of either kind costs 2 hours and buys nothing the first one cannot. A53 ("whenever it makes economic
  sense") is about which days, not how many trips.
- **S32, the large bundle uses the plastic frame.** This holds. A1 says only "a frame of the appropriate size". The
  HW6 letter stopped online metal beds because they are heavy to ship, and the sheet's online rows are all plastic.
  A metal large frame costs about $40 from the metal bundle, against under $15 for plastic, so the choice would
  rarely matter.
- **S9, online cash on the drop morning, not the pack morning.** This holds. It is the later of A60 and A81, so it is
  never optimistic. Packing a day early only moves 5 minutes of Doug's time.
- **S2, the 2025 weekdays.** This holds. The sheet's date serials (45629-45634) are 3-8 December 2024, a
  Tuesday-to-Sunday week, which explains Lawrence's labels. A55 and A82 say to use 2025.
