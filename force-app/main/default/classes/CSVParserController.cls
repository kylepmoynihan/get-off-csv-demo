public with sharing class CSVParserController {

    @AuraEnabled
    public static String processCSV(String csvContent) {
        try {
            // Split CSV into lines
            List<String> csvLines = csvContent.split('\n');

            // Parse header to get column indices
            List<String> headers = csvLines[0].split(',');
            Map<String, Integer> headerMap = new Map<String, Integer>();
            for (Integer i = 0; i < headers.size(); i++) {
                headerMap.put(headers[i].trim(), i);
            }

            // Data structures to hold parsed records
            Map<String, Account> accountsToUpsert = new Map<String, Account>();
            Map<String, Contract> contractsToUpsert = new Map<String, Contract>();
            List<Order> ordersToInsert = new List<Order>();

            // Get all Cooler records for lookup
            Map<String, Id> coolerMap = new Map<String, Id>();
            for (Cooler__c cooler : [SELECT Id, Name FROM Cooler__c]) {
                coolerMap.put(cooler.Name, cooler.Id);
            }

            // Process each CSV row (skip header)
            for (Integer i = 1; i < csvLines.size(); i++) {
                String line = csvLines[i].trim();
                if (String.isBlank(line)) continue;

                List<String> values = line.split(',');

                // Extract values from CSV
                String accountName = values[headerMap.get('Account Name')].trim();
                String billingStreet = values[headerMap.get('Billing Street')].trim();
                String billingCity = values[headerMap.get('Billing City')].trim();
                String billingState = values[headerMap.get('Billing State')].trim();
                String billingCountry = values[headerMap.get('Billing Country')].trim();
                String billingZip = values[headerMap.get('Billing Zip')].trim();
                String contractStartDateStr = values[headerMap.get('Contract Start Date')].trim();
                String contractTerm = values[headerMap.get('Contract Term')].trim();
                String contractNumber = values[headerMap.get('Contract Number')].trim();
                String quantity = values[headerMap.get('Quantity')].trim();
                String coolerName = values[headerMap.get('Cooler')].trim();

                // Create or update Account (one per unique account name)
                if (!accountsToUpsert.containsKey(accountName)) {
                    Account acc = new Account();
                    acc.Name = accountName;
                    acc.BillingStreet = billingStreet;
                    acc.BillingCity = billingCity;
                    acc.BillingState = billingState;
                    acc.BillingCountry = billingCountry;
                    acc.BillingPostalCode = billingZip;
                    accountsToUpsert.put(accountName, acc);
                }

                // Create Contract (one per unique contract number)
                if (!contractsToUpsert.containsKey(contractNumber)) {
                    Contract con = new Contract();
                    con.ContractTerm = Integer.valueOf(contractTerm);
                    con.StartDate = Date.valueOf(contractStartDateStr);
                    con.Status = 'Draft'; // Map 'Active' from CSV to 'Draft' for Contract
                    contractsToUpsert.put(contractNumber, con);
                }
            }

            // Insert Accounts first
            if (!accountsToUpsert.isEmpty()) {
                insert accountsToUpsert.values();
            }

            // Link Contracts to Accounts and insert
            for (String contractNumber : contractsToUpsert.keySet()) {
                Contract con = contractsToUpsert.get(contractNumber);
                // Find the account name from the first row with this contract number
                for (Integer i = 1; i < csvLines.size(); i++) {
                    String line = csvLines[i].trim();
                    if (String.isBlank(line)) continue;
                    List<String> values = line.split(',');
                    String rowContractNumber = values[headerMap.get('Contract Number')].trim();
                    if (rowContractNumber.equals(contractNumber)) {
                        String accountName = values[headerMap.get('Account Name')].trim();
                        con.AccountId = accountsToUpsert.get(accountName).Id;
                        break;
                    }
                }
            }

            if (!contractsToUpsert.isEmpty()) {
                insert contractsToUpsert.values();
            }

            // Create Orders (one per CSV row)
            for (Integer i = 1; i < csvLines.size(); i++) {
                String line = csvLines[i].trim();
                if (String.isBlank(line)) continue;

                List<String> values = line.split(',');

                String accountName = values[headerMap.get('Account Name')].trim();
                String contractStartDateStr = values[headerMap.get('Contract Start Date')].trim();
                String contractNumber = values[headerMap.get('Contract Number')].trim();
                String orderAmount = values[headerMap.get('Amount')].trim();
                String quantity = values[headerMap.get('Quantity')].trim();
                String coolerName = values[headerMap.get('Cooler')].trim();

                Order ord = new Order();
                ord.AccountId = accountsToUpsert.get(accountName).Id;
                ord.ContractId = contractsToUpsert.get(contractNumber).Id;
                ord.EffectiveDate = Date.valueOf(contractStartDateStr);
                ord.Status = 'Draft'; // Standard Order status
                ord.Quantity__c = quantity;
                ord.Cooler__c = coolerMap.get(coolerName);
                ord.Amount__c = Decimal.valueOf(orderAmount);

                ordersToInsert.add(ord);
            }

            if (!ordersToInsert.isEmpty()) {
                insert ordersToInsert;
            }

            return 'Success! Created ' + accountsToUpsert.size() + ' Account(s), ' +
                   contractsToUpsert.size() + ' Contract(s), and ' +
                   ordersToInsert.size() + ' Order(s).';

        } catch (Exception e) {
            throw new AuraHandledException('Error processing CSV: ' + e.getMessage());
        }
    }
}
