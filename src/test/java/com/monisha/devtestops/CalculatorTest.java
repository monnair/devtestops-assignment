package com.monisha.devtestops;

import org.testng.Assert;
import org.testng.annotations.Test;

public class CalculatorTest {

    private final Calculator calculator = new Calculator();

    // Verify Jenkins Pipeline SCM polling
    @Test
    public void testAddition() {
        Assert.assertEquals(calculator.add(10, 5), 15);
    }

    @Test
    public void testSubtraction() {
        Assert.assertEquals(calculator.subtract(10, 5), 5);
    }

    @Test
    public void testMultiplication() {
        Assert.assertEquals(calculator.multiply(10, 5), 50);
    }

    @Test
    public void testDivision() {
        Assert.assertEquals(calculator.divide(10, 5), 2.0);
    }

    @Test(
        expectedExceptions = IllegalArgumentException.class
    )
    public void testDivisionByZero() {
        calculator.divide(10, 0);
    }
}