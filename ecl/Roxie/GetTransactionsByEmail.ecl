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

STRING60  Email   := '' : STORED('Email');
UNSIGNED2 MaxRows := 50 : STORED('MaxRows');

// Normalise exactly as Ingest.CleanCustomers stores the email.
searchEmail := STD.Str.ToLowerCase(STD.Str.Trim(Email, ALL));

hits := Files.IDX_TxnsByEmail(KEYED(email = searchEmail));

newest := CHOOSEN(SORT(hits, -txn_date, -txn_id), MaxRows);

EXPORT GetTransactionsByEmail := OUTPUT(newest, NAMED('Transactions'));
