/**
 * Transform.Join_TransactionsByEmail
 *
 * One row per (email, transaction): every valid transaction, labelled with
 * the email of the customer it belongs to. Feeds key::txns_by_email.
 *
 * Pass the valid customers from BEFORE Dedup_Customers. The source system
 * re-issues ids, so one person (and one email) can own several customer
 * ids; the dedup keeps only one of them, and an index built after it would
 * lose the transactions filed under the others.
 *
 * The join is INNER on purpose. A transaction with no valid customer is
 * either an orphan (reported by Transforms.Orphan_Transactions) or belongs
 * to a rejected customer (qa::customer_rejects), so it has no trusted email.
 */
IMPORT $.^.Common;

Layouts := Common.Layouts;

EXPORT Join_TransactionsByEmail(DATASET(Layouts.Customer)    inCustomers,
                                DATASET(Layouts.Transaction) inTxns) := FUNCTION

  // One row per (customer_id, email), so a customer row that appears twice
  // does not index its transactions twice.
  idEmails := DEDUP(
    SORT(inCustomers(email != ''), customer_id, email),
    customer_id, email
  );

  RETURN JOIN(
    inTxns(is_valid),
    idEmails,
    LEFT.customer_id = RIGHT.customer_id,
    TRANSFORM(Layouts.TransactionByEmail,
      SELF.email     := RIGHT.email,
      SELF.date_desc := 99999999 - LEFT.txn_date,
      SELF           := LEFT
    ),
    INNER,
    MANY LOOKUP  // plain LOOKUP keeps one RIGHT per key; an id may have two emails
  );
END;
