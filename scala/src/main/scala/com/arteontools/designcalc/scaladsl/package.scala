package com.arteontools.designcalc

package object scaladsl {
  private[scaladsl] def requirePositive(value: Double, name: String): Unit =
    require(value > 0 && !value.isInfinite, s"$name must be a number above 0, not $value")
}
