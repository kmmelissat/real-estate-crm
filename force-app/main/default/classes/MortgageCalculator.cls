public with sharing class MortgageCalculator {

    public class Result {
        @AuraEnabled public Decimal cuotaMensual;
        @AuraEnabled public Decimal montoFinanciado;
        @AuraEnabled public Decimal totalIntereses;
        @AuraEnabled public Decimal totalPagado;
    }

    @AuraEnabled(cacheable=true)
    public static Result calcular(Decimal precio, Decimal primaPct, Decimal tasaAnual, Integer plazoAnios) {
        if (precio == null || precio <= 0) {
            throw error('El precio debe ser mayor a 0.');
        }
        if (primaPct == null || primaPct < 0 || primaPct >= 100) {
            throw error('La prima debe estar entre 0 y 99.99%.');
        }
        if (tasaAnual == null || tasaAnual <= 0 || tasaAnual > 100) {
            throw error('La tasa anual debe estar entre 0 y 100%.');
        }
        if (plazoAnios == null || plazoAnios <= 0 || plazoAnios > 50) {
            throw error('El plazo debe estar entre 1 y 50 años.');
        }

        Decimal financed = precio * (100 - primaPct) / 100;
        Integer months = plazoAnios * 12;
        Double monthlyRate = (Double) tasaAnual / 100 / 12;

        // Cuota fija: P * r / (1 - (1 + r)^-n)
        Double payment = (Double) financed * monthlyRate / (1 - Math.pow(1 + monthlyRate, -months));

        Result res = new Result();
        res.montoFinanciado = financed.setScale(2);
        res.cuotaMensual = Decimal.valueOf(payment).setScale(2);
        res.totalPagado = (res.cuotaMensual * months).setScale(2);
        res.totalIntereses = (res.totalPagado - res.montoFinanciado).setScale(2);
        return res;
    }

    private static AuraHandledException error(String msg) {
        AuraHandledException e = new AuraHandledException(msg);
        e.setMessage(msg);
        return e;
    }
}
