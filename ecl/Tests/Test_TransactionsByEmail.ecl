/**
 * Tests.Test_TransactionsByEmail
 *
 * Row selection for Transforms.Join_TransactionsByEmail, the feed behind
 * key::txns_by_email.
 */
IMPORT $.^.Common;
IMPORT $.^.Transforms;

EXPORT Test_TransactionsByEmail := MODULE

  SHARED Layouts := Common.Layouts;

  // 4001 and 4002 are the same person under a re-issued id (same email).
  // 4003 arrives twice. 9999 has no customer row.
  SHARED customers := DATASET([
    {4001, 'ADA', 'LOVELACE', 19851210, 38, 'ada@example.com',
     '1 St', 'BOSTON', 'MA', '02108', 'US', 20190314, TRUE, ''},
    {4002, 'ADA', 'LOVELACE', 19851210, 38, 'ada@example.com',
     '1 St', 'BOSTON', 'MA', '02108', 'US', 20200101, TRUE, ''},
    {4003, 'BOB', 'BARKER',   19700101, 53, 'bob@example.com',
     '2 St', 'DALLAS', 'TX', '75201', 'US', 20190401, TRUE, ''},
    {4003, 'BOB', 'BARKER',   19700101, 53, 'bob@example.com',
     '2 St', 'DALLAS', 'TX', '75201', 'US', 20190401, TRUE, ''}
  ], Layouts.Customer);

  //          txn  cust  date      amount  ccy    merchant      mcc   channel  valid
  SHARED txns := DATASET([
    {1, 4001, 20230101, 100.00, 'USD', 'MERCHANT A', 5814, 'CARD',   TRUE},
    {2, 4002, 20230102,  50.00, 'USD', 'MERCHANT B', 5411, 'CARD',   TRUE},
    {3, 4002, 20230103,  75.00, 'JPY', 'MERCHANT B', 5411, 'CARD',   FALSE},
    {4, 4003, 20230104,  20.00, 'USD', 'MERCHANT C', 5411, 'CARD',   TRUE},
    {5, 9999, 20230105,  10.00, 'USD', 'MERCHANT D', 5411, 'CARD',   TRUE}
  ], Layouts.Transaction);

  SHARED byEmail := Transforms.Join_TransactionsByEmail(customers, txns);

  SHARED forEmail(STRING e) := byEmail(email = e);
  SHARED forTxn(UNSIGNED4 id) := byEmail(txn_id = id);

  EXPORT Run := SEQUENTIAL(

    ASSERT(COUNT(forEmail('ada@example.com')) = 2,
           'Both ids sharing an email should have their transactions indexed', FAIL),
    ASSERT(COUNT(forTxn(2)) = 1,
           'A transaction under a re-issued id should be indexed', FAIL),
    ASSERT(COUNT(forTxn(3)) = 0,
           'An invalid transaction should not be indexed', FAIL),
    ASSERT(COUNT(forTxn(5)) = 0,
           'A transaction with no customer should not be indexed', FAIL),
    ASSERT(COUNT(forEmail('bob@example.com')) = 1,
           'A repeated customer row should not duplicate its transactions', FAIL),
    ASSERT(forTxn(1)[1].email = 'ada@example.com',
           'The email should come from the customer', FAIL),
    ASSERT(COUNT(byEmail) = 3,
           'Only valid transactions of known customers should be indexed', FAIL),

    OUTPUT('Test_TransactionsByEmail: PASS')
  );

END;
