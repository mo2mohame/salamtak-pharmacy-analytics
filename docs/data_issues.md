# Data quality log

Counts are rows in the raw export, before duplicates are removed.

| Dataset | Issue Type | Rows Affected | Description and Impact | Example from Raw Data | Remediation |
|---|---|---|---|---|---|
| Sales | Duplicate rows | 120 | Exact repeats of the same transaction; they inflate revenue, margin and quantities. | T008089 appears twice | Power Query: Remove Duplicates on transaction_id. |
| Sales | Mixed date formats | 2798 | 1,840 rows use dd/mm/yyyy and 958 use d-Mon-yyyy; the rest use yyyy-mm-dd. | 28/02/2026, 11-Jan-2026 | Power Query: convert to the Date type using locale en-GB. |
| Sales | 'Branch' suffix in branch name | 909 | Splits one branch into two groups. | Maadi Branch | Power Query: replace the word Branch with nothing, then trim. |
| Sales | Lowercase branch name with trailing spaces | 895 | Fails to match the branch master list. | 'maadi  ' | Power Query: lowercase and trim, then match to branches.csv to get branch_id. |
| Sales | Payment method in capitals | 678 | Same method written two ways. | CASH vs Cash | Power Query: map every value to one standard spelling. |
| Sales | Missing unit price | 275 | Revenue cannot be calculated from the raw row. | T004909 has a blank unit_price_egp | Raw price column removed; all prices taken from products list_price_egp by product_id (filled prices matched it exactly). |
| Sales | Returns mixed with sales | 155 | Negative quantities (152 after duplicates are removed). They must reduce revenue and stay visible. | T008648: quantity -2 | Is_Return flag column (Return / Sale). |
| Monthly Targets | No branch_id key | 60 | Targets identify branches by name only, so they cannot be related by key. | 6th of October | Merge with branches on branch_name to bring in branch_id. |
