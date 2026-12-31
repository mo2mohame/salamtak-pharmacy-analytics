section Section1;

shared monthly_targets = let
    Source = Table.PromoteHeaders(Csv.Document(File.Contents("C:\path\to\data\raw\monthly_targets.csv"), [Delimiter=",", Columns=3, Encoding=1252, QuoteStyle=QuoteStyle.None]), [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Source, {{"month", type text}, {"target_revenue_egp", Int64.Type}}),
    AddedKey = Table.AddColumn(Typed, "branch_key", each Text.Lower(Text.Trim([branch_name])), type text),
    Keys = Table.AddColumn(branches, "branch_key", each Text.Lower([branch_name]), type text),
    Merged = Table.NestedJoin(AddedKey, {"branch_key"}, Keys, {"branch_key"}, "b", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Merged, "b", {"branch_id"}),
    Removed = Table.RemoveColumns(Expanded, {"branch_name", "branch_key"}),
    #"Added Custom" = Table.AddColumn(Removed, "Custom", each Date.ToText(Date.From([month] & "-01"), "MMMM yyyy")),
    #"Removed Columns" = Table.RemoveColumns(#"Added Custom",{"month"}),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Columns",{{"Custom", "month"}})
in
    #"Renamed Columns";

shared branches = let
    Source = Table.PromoteHeaders(Csv.Document(File.Contents("C:\path\to\data\raw\branches.csv"), [Delimiter=",", Columns=6, Encoding=1252, QuoteStyle=QuoteStyle.None]), [PromoteAllScalars=true]),
    Trimmed = Table.TransformColumns(Source, {{"branch_id", Text.Trim, type text}, {"branch_name", Text.Trim, type text}}),
    Typed = Table.TransformColumnTypes(Trimmed, {{"city", type text}, {"manager", type text}, {"area_sqm", Int64.Type}, {"opened_on", type date}})
in
    Typed;

shared products = let
    Source = Table.PromoteHeaders(Csv.Document(File.Contents("C:\path\to\data\raw\products.csv"), [Delimiter=",", Columns=5, Encoding=1252, QuoteStyle=QuoteStyle.None]), [PromoteAllScalars=true]),
    Trimmed = Table.TransformColumns(Source, {{"product_id", Text.Trim, type text}}),
    Typed = Table.TransformColumnTypes(Trimmed, {{"product_name", type text}, {"category", type text}, {"unit_cost_egp", type number}, {"list_price_egp", Int64.Type}}, "en-US"),
    Unique = Table.Distinct(Typed, {"product_id"})
in
    Unique;

shared sales_transactions_cleaned = let
    Source = Excel.CurrentWorkbook(){[Name="sales_transactions_raw"]}[Content],
    Unique = Table.Distinct(Source, {"transaction_id"}),
    NoPrice = Table.RemoveColumns(Unique, {"unit_price_egp"}),
    Typed = Table.TransformColumnTypes(NoPrice, {{"transaction_id", type text}, {"product_id", type text}, {"quantity", Int64.Type}, {"discount_pct", Int64.Type}, {"customer_type", type text}}),
    Dated = Table.TransformColumnTypes(Typed, {{"date", type date}}, "en-GB"),
    Payments = Table.TransformColumns(Dated, {{"payment_method", each let k = Text.Lower(Text.Trim(_)) in
        if k = "cash" then "Cash" else if k = "card" then "Card" else if k = "instapay" then "InstaPay"
        else if k = "insurance" then "Insurance" else if k = "mobile wallet" then "Mobile Wallet" else Text.Trim(_), type text}}),
    Products = Table.TransformColumns(Payments, {{"product_id", Text.Trim, type text}}),
    AddedKey = Table.AddColumn(Products, "branch_key", each Text.Trim(Text.Replace(Text.Lower([branch]), "branch", "")), type text),
    Keys = Table.AddColumn(branches, "branch_key", each Text.Lower([branch_name]), type text),
    Merged = Table.NestedJoin(AddedKey, {"branch_key"}, Keys, {"branch_key"}, "b", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Merged, "b", {"branch_id"}),
    Removed = Table.RemoveColumns(Expanded, {"branch", "branch_key"}),
    Flagged = Table.AddColumn(Removed, "Is_Return", each if [quantity] < 0 then "Return" else "Sale", type text),
    Month = Table.AddColumn(Flagged, "month", each Date.ToText([date], "yyyy-MM"), type text),
    #"Added Custom" = Table.AddColumn(Month, "Custom", each Date.ToText(Date.From([month] & "-01"), "MMMM yyyy")),
    #"Removed Columns" = Table.RemoveColumns(#"Added Custom",{"month"}),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Columns",{{"Custom", "month"}}),
    #"Removed Columns1" = Table.RemoveColumns(#"Renamed Columns",{"date"})
in
    #"Removed Columns1";

shared months = let
    Source = sales_transactions_cleaned,
    #"Removed Other Columns" = Table.SelectColumns(Source,{"month"}),
    #"Appended Query" = Table.Combine({#"Removed Other Columns", monthly_targets}),
    #"Removed Other Columns1" = Table.SelectColumns(#"Appended Query",{"month"}),
    #"Removed Duplicates" = Table.Distinct(#"Removed Other Columns1"),
    #"Added Custom" = Table.AddColumn(#"Removed Duplicates", "Custom", each if Text.Contains([month], "-") then Date.ToText(Date.From([month] & "-01"), "MMMM yyyy") else [month]),
    #"Removed Columns" = Table.RemoveColumns(#"Added Custom",{"month"}),
    #"Removed Duplicates1" = Table.Distinct(#"Removed Columns"),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Duplicates1",{{"Custom", "month"}}),
    #"Added Custom2" = Table.AddColumn(#"Renamed Columns", "Custom", each Date.FromText([month] & " 1")),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom2",{{"Custom", type date}}),
    #"Sorted Rows1" = Table.Sort(#"Changed Type",{{"Custom", Order.Ascending}})
in
    #"Sorted Rows1";