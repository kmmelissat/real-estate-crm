@IsTest
private class MortgageCalculatorTest {

    @IsTest
    static void calculatesStandardLoan() {
        // $100,000 con 20% de prima, 6% anual, 30 años -> financia $80,000
        MortgageCalculator.Result res = MortgageCalculator.calcular(100000, 20, 6, 30);
        System.assertEquals(80000.00, res.montoFinanciado);
        System.assertEquals(479.64, res.cuotaMensual);
        System.assertEquals(479.64 * 360, res.totalPagado);
        System.assertEquals(res.totalPagado - 80000, res.totalIntereses);
    }

    @IsTest
    static void calculatesWithZeroDownPayment() {
        MortgageCalculator.Result res = MortgageCalculator.calcular(120000, 0, 5, 15);
        System.assertEquals(120000.00, res.montoFinanciado);
        System.assert(res.cuotaMensual > 0);
        System.assert(res.totalIntereses > 0);
    }

    @IsTest
    static void rejectsZeroRate() {
        assertError(100000, 20, 0, 30);
    }

    @IsTest
    static void rejectsInvalidTerm() {
        assertError(100000, 20, 6, 0);
        assertError(100000, 20, 6, -5);
        assertError(100000, 20, 6, null);
    }

    @IsTest
    static void rejectsInvalidPriceAndDownPayment() {
        assertError(0, 20, 6, 30);
        assertError(null, 20, 6, 30);
        assertError(100000, -1, 6, 30);
        assertError(100000, 100, 6, 30);
        assertError(100000, null, 6, 30);
        assertError(100000, 20, null, 30);
    }

    @IsTest
    static void rejectsOutOfRangeRateAndTerm() {
        assertError(100000, 10, 150, 20);
        assertError(100000, 10, 7, 51);
    }

    private static void assertError(Decimal precio, Decimal prima, Decimal tasa, Integer plazo) {
        try {
            MortgageCalculator.calcular(precio, prima, tasa, plazo);
            System.assert(false, 'Se esperaba AuraHandledException');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage());
        }
    }
}
