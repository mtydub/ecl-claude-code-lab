/**
 * Roxie.GetTransactionsByEmail
 *
 * Published query: every valid transaction of every customer id that
 * shares an email address, newest first. Covers the ids the customer
 * dedup collapsed, which GetCustomerProfile cannot see.
 *
 *   ecl publish roxie ecl/Roxie/GetTransactionsByEmail.ecl -I ecl \
 *       --name=gettransactionsbyemail --activate
 *
 *   curl 'http://localhost:8002/WsEcl/submit/query/roxie/gettransactionsbyemail/json' \
 *        -d '{"gettransactionsbyemail":{"Email":"ada.lovelace@example.com","MaxRows":10}}'
 */
IMPORT STD;
IMPORT $.^.Common;

Files := Common.Files;

STRING254 Email   := '' : STORED('Email');
UNSIGNED2 MaxRows := 50 : STORED('MaxRows');

// Normalise exactly as Ingest.CleanCustomers stores the email.
searchEmail := STD.Str.ToLowerCase(STD.Str.Trim(Email, ALL));

// The index is keyed {email, date_desc, txn_id}, so the matches come back
// newest first and CHOOSEN stops the read after MaxRows: a busy email never
// reads (or sorts) its whole history.
newest := CHOOSEN(Files.IDX_TxnsByEmail(KEYED(email = searchEmail)), MaxRows);

EXPORT GetTransactionsByEmail := OUTPUT(newest, NAMED('Transactions'));
