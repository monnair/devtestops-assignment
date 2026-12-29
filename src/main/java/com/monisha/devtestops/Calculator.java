package com.monisha.devtestops;

public class Calculator {

    public int add(int a, int b) {
        return a + b;
    }

    public int subtract(int a, int b) {
        return a - b;
    }

    public int multiply(int a, int b) {
        return a * b;
    }

    public double divide(int a, int b) {
        if (b == 0) {
            throw new IllegalArgumentException(
                "Cannot divide by zero"
            );
        }

        return (double) a / b;
    }

    public static void main(String[] args) {
        Calculator calculator = new Calculator();

        System.out.println("DevTestOps Application - Updated Build");
        System.out.println("Addition Result: "
                + calculator.add(10, 5));
    }
}