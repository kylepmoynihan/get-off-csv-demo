@isTest
public class CSVParserControllerTest {

    @testSetup
    static void setupTestData() {
        // Create Cooler__c test records
        List<Cooler__c> coolers = new List<Cooler__c>();
        coolers.add(new Cooler__c(Name = 'S1'));
        coolers.add(new Cooler__c(Name = 'S2'));
        coolers.add(new Cooler__c(Name = 'S3'));
        coolers.add(new Cooler__c(Name = 'L1'));
        coolers.add(new Cooler__c(Name = 'L2'));
        coolers.add(new Cooler__c(Name = 'L3'));
        insert coolers;
    }

    @isTest
    static void testProcessCSV_Success() {
        // Create mock CSV content with diverse data
        String csvContent = 'Account Name,Billing Street,Billing City,Billing State,Billing Country,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Amount,Quantity,Cooler\n' +
                           'Mountain Peak Coffee,456 Alpine Drive,Denver,Colorado,United States,80202,Draft,2024-02-01,12,CNT-2024-102,4750.00,95,S1\n' +
                           'Coastal Brew House,789 Ocean Boulevard,San Diego,California,United States,92101,Draft,2024-01-20,12,CNT-2024-103,4400.00,88,S2\n' +
                           'Urban Grind Co,321 Downtown Avenue,Austin,Texas,United States,73301,Draft,2024-03-15,12,CNT-2024-104,3600.00,72,S3\n' +
                           'Sunrise Coffee Shop,555 Main Plaza,Miami,Florida,United States,33101,Draft,2024-02-10,12,CNT-2024-105,14250.00,285,L1\n' +
                           'Northern Beans Cafe,888 Lakeshore Road,Minneapolis,Minnesota,United States,55401,Draft,2024-01-25,12,CNT-2024-106,21000.00,420,L2\n' +
                           'Pacific Roasters,234 Harbor Street,Portland,Oregon,United States,97201,Draft,2024-03-05,12,CNT-2024-107,15750.00,315,L3';

        Test.startTest();
        String result = CSVParserController.processCSV(csvContent);
        Test.stopTest();

        // Verify 6 unique Accounts were created
        List<Account> accounts = [SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingCountry, BillingPostalCode
                                  FROM Account
                                  ORDER BY Name];
        System.assertEquals(6, accounts.size(), 'Six accounts should be created');

        // Verify first account details
        System.assertEquals('Coastal Brew House', accounts[0].Name, 'First account name should match');
        System.assertEquals('789 Ocean Boulevard', accounts[0].BillingStreet, 'Billing street should match');
        System.assertEquals('San Diego', accounts[0].BillingCity, 'Billing city should match');
        System.assertEquals('California', accounts[0].BillingState, 'Billing state should match');
        System.assertEquals('United States', accounts[0].BillingCountry, 'Billing country should match');

        // Verify 6 unique Contracts were created
        List<Contract> contracts = [SELECT Id, AccountId, Status, ContractTerm, StartDate
                                    FROM Contract];
        System.assertEquals(6, contracts.size(), 'Six contracts should be created');

        // Verify all contracts have correct default values
        for (Contract con : contracts) {
            System.assertEquals('Draft', con.Status, 'Contract status should be Draft');
            System.assertEquals(12, con.ContractTerm, 'Contract term should be 12');
        }

        // Verify 6 Orders were created
        List<Order> orders = [SELECT Id, AccountId, ContractId, Status, EffectiveDate, Quantity__c, Cooler__c, Amount__c
                             FROM Order];
        System.assertEquals(6, orders.size(), 'Six orders should be created');

        // Verify each order has correct data
        for (Order ord : orders) {
            System.assertNotEquals(null, ord.AccountId, 'Order should be linked to account');
            System.assertNotEquals(null, ord.ContractId, 'Order should be linked to contract');
            System.assertNotEquals(null, ord.Cooler__c, 'Order should have a cooler');
            System.assertNotEquals(null, ord.Quantity__c, 'Order should have a quantity');
            System.assertNotEquals(null, ord.Amount__c, 'Order should have a total amount');
        }

        // Verify result message
        System.assert(result.contains('6 Account(s)'), 'Result should mention 6 accounts');
        System.assert(result.contains('6 Contract(s)'), 'Result should mention 6 contracts');
        System.assert(result.contains('6 Order(s)'), 'Result should mention 6 orders');
    }

    @isTest
    static void testProcessCSV_EmptyCSV() {
        String csvContent = 'Account Name,Billing Street,Billing City,Billing State,Billing Country,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Amount,Quantity,Cooler\n';

        Test.startTest();
        String result = CSVParserController.processCSV(csvContent);
        Test.stopTest();

        // Verify no records were created
        List<Account> accounts = [SELECT Id FROM Account];
        List<Contract> contracts = [SELECT Id FROM Contract];
        List<Order> orders = [SELECT Id FROM Order];

        System.assertEquals(0, accounts.size(), 'No accounts should be created');
        System.assertEquals(0, contracts.size(), 'No contracts should be created');
        System.assertEquals(0, orders.size(), 'No orders should be created');
    }

    @isTest
    static void testProcessCSV_InvalidDate() {
        String csvContent = 'Account Name,Billing Street,Billing City,Billing State,Billing Country,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Amount,Quantity,Cooler\n' +
                           'Mountain Peak Coffee,456 Alpine Drive,Denver,Colorado,United States,80202,Draft,INVALID-DATE,12,CNT-2024-102,4750.00,95,S1';

        Test.startTest();
        try {
            CSVParserController.processCSV(csvContent);
            System.assert(false, 'Should have thrown an exception');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Error processing CSV'), 'Should throw processing error');
        }
        Test.stopTest();
    }
}
