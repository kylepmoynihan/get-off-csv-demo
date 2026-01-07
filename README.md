# Get Off Spreadsheets - CSV Demo

This Salesforce project demonstrates the "Get Off Spreadsheets" value proposition by allowing users to drag-and-drop a CSV file and automatically create Account, Contract, and Order records with proper relationships.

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

## Deployment Instructions

### 1. Deploy to Your Org

```bash
cd get-off-spreadsheets-demo
sfdx force:source:deploy -p force-app/main/default -u your-org-alias
```

### 2. Create Cooler Records (if not already present)

```bash
# Use Data Loader or manually create Cooler__c records: S1, S2, S3, L1, L2, L3
```

### 3. Add Component to a Page

1. Navigate to **Setup** → **Lightning App Builder**
2. Edit a Home Page or App Page
3. Drag the **"CSV Uploader - Get Off Spreadsheets"** component onto the page
4. Save and activate

## Usage Instructions

### For Demo/Loom Video

1. **Open the page** with the CSV Uploader component
2. **Show the sample CSV** in a spreadsheet (Google Sheets, Excel)
3. **Drag and drop** the CSV file onto the upload zone
4. **Watch the magic** - Component will show:
   - File name
   - Loading spinner
   - Success message: "Created 1 Account(s), 1 Contract(s), and 6 Order(s)"
5. **Navigate to records** to show:
   - Account record with billing information
   - Contract record linked to Account
   - 6 Order records linked to Contract and different Coolers

### For Testing

Run the test class:

```bash
sfdx force:apex:test:run -n CSVParserControllerTest -u your-org-alias -r human
```

Expected result: 100% code coverage

## Demo Talking Points

### Problem (Spreadsheet Chaos)
- "This business was managing orders in a Google Sheet"
- "Every row is an order with customer info, contract details, and cooler assignments"
- "Manual data entry, no relationships, hard to query or report on"

### Solution (Get Off Spreadsheets)
- "With one drag-and-drop, we transform this into a relational database"
- "Salesforce automatically creates Accounts, Contracts, and Orders"
- "Now you have relationships - one Account, one Contract, six Orders"
- "You can now report on orders by cooler, by customer, by contract - something impossible in a spreadsheet"

### Value
- "This is how we move from Level 1 (Drowning in spreadsheets) to Level 5 (Visionary with automation)"
- "No more manual data entry, no more spreadsheet chaos"
- "Single source of truth with proper data relationships"

## Troubleshooting

### Common Issues

1. **"Cooler not found" error**
   - Make sure Cooler__c records (S1, S2, S3, L1, L2, L3) exist in your org
   - Check spelling matches exactly

2. **"Date format error"**
   - Dates must be in `YYYY-MM-DD` format (e.g., 2024-01-15)

3. **Component not showing**
   - Ensure component is deployed successfully
   - Check component is added to page in App Builder
   - Verify user has proper permissions

4. **Contract status error**
   - Contract.Status must have "Activated" as a picklist value
   - Order.Status must have "Draft" as a picklist value

## Architecture

```
CSV Upload
    ↓
Lightning Web Component (csvUploader)
    ↓
Apex Controller (CSVParserController.processCSV)
    ↓
Parse CSV → Create Account → Create Contract → Create Orders
    ↓
Return Success Message
```

### Data Flow

1. User drops CSV file
2. JavaScript reads file content
3. Calls Apex method with CSV string
4. Apex parses CSV rows
5. Creates Account record(s)
6. Creates Contract record(s) linked to Account
7. Creates Order records linked to Contract and Coolers
8. Returns success message to UI

## Next Steps

After deploying and testing:
1. Record a Loom video demonstration
2. Add video to website case studies
3. Create a public GitHub repo with anonymized version
4. Use as proof of concept for client demos

---

**Created for**: Kyle Moynihan Consulting
**Purpose**: Demonstrate "Get Off Spreadsheets" value proposition
**Framework**: StoryBrand SB7
