/**
 * Transform.Rollup_CustomerSpend
 *
 * One row per customer summarising their transaction history.
 */
IMPORT $.^.Common;

Layouts := Common.Layouts;

EXPORT Rollup_CustomerSpend(DATASET(Layouts.Transaction) inTxns) := FUNCTION

  valid := inTxns(is_valid);

  spend := TABLE(
    valid,
    {
      customer_id,
      UNSIGNED4   txn_count          := COUNT(GROUP),
      DECIMAL12_2 total_amount       := SUM(GROUP, valid.amount),
      DECIMAL12_2 avg_amount         := AVE(GROUP, valid.amount),
      DECIMAL12_2 max_amount         := MAX(GROUP, valid.amount),
      UNSIGNED4   first_txn_date     := MIN(GROUP, valid.txn_date),
      UNSIGNED4   last_txn_date      := MAX(GROUP, valid.txn_date)
    },
    customer_id,
    MERGE
  );

  // COUNT(GROUP) counts transactions, so distinct merchants take two passes:
  // one row per (customer, merchant), then one count per customer. A blank
  // merchant is unknown, not a merchant, so it is left out of the count.
  pairs := TABLE(valid(merchant != ''), {customer_id, merchant},
                 customer_id, merchant, MERGE);
  merchantCounts := TABLE(
    pairs,
    {customer_id, UNSIGNED4 n := COUNT(GROUP)},
    customer_id,
    MERGE
  );

  RETURN JOIN(spend, merchantCounts, LEFT.customer_id = RIGHT.customer_id,
    TRANSFORM(Layouts.CustomerSpend,
      SELF.distinct_merchants := RIGHT.n,
      SELF                    := LEFT),
    LEFT OUTER,  // keeps a customer whose merchants are all blank, with 0
    LOOKUP
  );
END;
