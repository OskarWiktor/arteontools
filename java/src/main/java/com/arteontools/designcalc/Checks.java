package com.arteontools.designcalc;

final class Checks {

  private Checks() {}

  static double positive(double value, String name) {
    if (!(value > 0) || Double.isInfinite(value)) {
      throw new IllegalArgumentException(name + " must be a number above 0, not " + value);
    }
    return value;
  }
}
