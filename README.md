# Spreadsheet to Salesforce: Drag-and-Drop CSV Import

A Salesforce demo that turns an order-tracking spreadsheet into related records. Drop a CSV onto a Lightning Web Component and Apex creates the Accounts, Contracts, and Orders, with every lookup wired up, so the business can report on data it used to keep in a shared sheet.

The sample data is synthetic.

## What This Demo Does

1. **Drag & Drop CSV Upload** - User-friendly Lightning Web Component with drag-and-drop functionality
2. **Automatic Record Creation** - Parses CSV and creates:
   - **Account** records (with billing information)
   - **Contract** records (linked to Accounts)
   - **Order** records (linked to Contracts and Coolers)
3. **Relationship Management** - Automatically handles lookups and relationships between objects

## Files Included

### Lightning Web Component
- `force-app/main/default/lwc/csvUploader/` - Drag-and-drop CSV upload component
  - `csvUploader.html` - Component markup
  - `csvUploader.js` - JavaScript controller
  - `csvUploader.js-meta.xml` - Component configuration
  - `csvUploader.css` - Styling

### Apex Classes
- `force-app/main/default/classes/CSVParserController.cls` - Main parsing logic
- `force-app/main/default/classes/CSVParserControllerTest.cls` - Test class (80%+ coverage)

### Sample Data
- `sample-data.csv` - Sample CSV file with 6 rows representing one account with 6 orders

## Prerequisites

Your Salesforce org must have:
1. Standard **Account**, **Contract**, and **Order** objects
2. Custom object **Cooler__c** with the following records:
   - S1 (Small cooler 1)
   - S2 (Small cooler 2)
   - S3 (Small cooler 3)
   - L1 (Large cooler 1)
   - L2 (Large cooler 2)
   - L3 (Large cooler 3)
3. Custom field **Quantity__c** (Text) on the **Order** object
4. Custom field **Cooler__c** (Lookup to Cooler__c) on the **Order** object

## CSV Format

The CSV must have the following columns:

```
Account Name,Billing Street,Billing City,Billing State,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Quantity__c,Cooler__c
```

### Field Mapping

| CSV Column | Maps To | Notes |
|---|---|---|
| Account Name | Account.Name | Required for Account, Contract, Order |
| Billing Street | Account.BillingStreet | |
| Billing City | Account.BillingCity | |
| Billing State | Account.BillingState | |
| Billing Zip | Account.BillingPostalCode | |
| Status | Contract.Status (Activated), Order.Status (Draft) | Default: "Active" in CSV |
| Contract Start Date | Contract.StartDate, Order.EffectiveDate | Format: YYYY-MM-DD |
| Contract Term | Contract.ContractTerm | Months (e.g., 12) |
| Contract Number | Used for grouping | |
| Quantity__c | Order.Quantity__c | Text field with numeric value |
| Cooler__c | Order.Cooler__c (lookup) | Must match Cooler__c.Name |

### Sample CSV Data

See `sample-data.csv` for a complete example with 6 rows (one order per cooler).

## How it works

```mermaid
flowchart LR
    A[CSV dropped on csvUploader LWC] --> B[JavaScript reads the file]
    B --> C[CSVParserController.processCSV]
    C --> D[Create Accounts]
    D --> E[Create Contracts linked to Accounts]
    E --> F[Create Orders linked to Contracts and Coolers]
    F --> G[Summary returned to the component]
```

1. The user drops a CSV onto the upload zone.
2. The component reads the file in the browser and sends its contents to Apex.
3. `CSVParserController` parses the rows, groups them by contract number, and creates the Account, then the Contract, then one Order per row, resolving each Order's cooler by name.
4. The component shows a summary, for example "Created 1 Account(s), 1 Contract(s), and 6 Order(s)".

## Try it

```bash
sf project deploy start --source-dir force-app
sf apex run test --class-names CSVParserControllerTest --result-format human
```

1. Create `Cooler__c` records named S1, S2, S3, L1, L2, and L3.
2. In **Lightning App Builder**, add the **CSV Uploader - Get Off Spreadsheets** component to a Home or App page and activate it.
3. Drop `sample-data.csv` onto the component, then open the new Account to see the Contract and its six Orders.

## Troubleshooting

| Error | Fix |
|---|---|
| Cooler not found | Create the six `Cooler__c` records; names must match exactly |
| Date format error | Use `YYYY-MM-DD` (for example, 2024-01-15) |
| Component not showing | Confirm the deploy succeeded and the page was activated |
| Contract or Order status error | `Contract.Status` needs an "Activated" value and `Order.Status` needs "Draft" |
