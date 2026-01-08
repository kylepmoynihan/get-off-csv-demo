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
        // Create mock CSV content
        String csvContent = 'Account Name,Billing Street,Billing City,Billing State,Billing Country,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Quantity__c,Cooler__c\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,2024-01-15,12,CNT-2024-001,85,S1\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,2024-01-15,12,CNT-2024-001,92,S2\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,2024-01-15,12,CNT-2024-001,78,S3\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,2024-01-15,12,CNT-2024-001,245,L1\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,2024-01-15,12,CNT-2024-001,312,L2\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,2024-01-15,12,CNT-2024-001,198,L3';

        Test.startTest();
        String result = CSVParserController.processCSV(csvContent);
        Test.stopTest();

        // Verify Account was created
        List<Account> accounts = [SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingCountry, BillingPostalCode
                                  FROM Account
                                  WHERE Name = 'FreshBrew Coffee Co'];
        System.assertEquals(1, accounts.size(), 'One account should be created');
        System.assertEquals('123 Main Street', accounts[0].BillingStreet, 'Billing street should match');
        System.assertEquals('Seattle', accounts[0].BillingCity, 'Billing city should match');
        System.assertEquals('Washington', accounts[0].BillingState, 'Billing state should match');
        System.assertEquals('United States', accounts[0].BillingCountry, 'Billing country should match');
        System.assertEquals('98101', accounts[0].BillingPostalCode, 'Billing zip should match');

        // Verify Contract was created
        List<Contract> contracts = [SELECT Id, AccountId, Status, ContractTerm, StartDate
                                    FROM Contract
                                    WHERE AccountId = :accounts[0].Id];
        System.assertEquals(1, contracts.size(), 'One contract should be created');
        System.assertEquals('Activated', contracts[0].Status, 'Contract status should be Activated');
        System.assertEquals(12, contracts[0].ContractTerm, 'Contract term should be 12');
        System.assertEquals(Date.valueOf('2024-01-15'), contracts[0].StartDate, 'Contract start date should match');

        // Verify Orders were created
        List<Order> orders = [SELECT Id, AccountId, ContractId, Status, EffectiveDate, Quantity__c, Cooler__c
                             FROM Order
                             WHERE AccountId = :accounts[0].Id];
        System.assertEquals(6, orders.size(), 'Six orders should be created');

        // Verify each order has correct data
        for (Order ord : orders) {
            System.assertEquals(accounts[0].Id, ord.AccountId, 'Order should be linked to account');
            System.assertEquals(contracts[0].Id, ord.ContractId, 'Order should be linked to contract');
            System.assertEquals(Date.valueOf('2024-01-15'), ord.EffectiveDate, 'Order effective date should match');
            System.assertNotEquals(null, ord.Cooler__c, 'Order should have a cooler');
            System.assertNotEquals(null, ord.Quantity__c, 'Order should have a quantity');
        }

        // Verify result message
        System.assert(result.contains('1 Account(s)'), 'Result should mention 1 account');
        System.assert(result.contains('1 Contract(s)'), 'Result should mention 1 contract');
        System.assert(result.contains('6 Order(s)'), 'Result should mention 6 orders');
    }

    @isTest
    static void testProcessCSV_EmptyCSV() {
        String csvContent = 'Account Name,Billing Street,Billing City,Billing State,Billing Country,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Quantity__c,Cooler__c\n';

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
        String csvContent = 'Account Name,Billing Street,Billing City,Billing State,Billing Country,Billing Zip,Status,Contract Start Date,Contract Term,Contract Number,Quantity__c,Cooler__c\n' +
                           'FreshBrew Coffee Co,123 Main Street,Seattle,Washington,United States,98101,Active,INVALID-DATE,12,CNT-2024-001,85,S1';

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
