# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (the first 1000 digits, 40 per line, no decimal point). See ATTRIBUTION.md.
let prec = precision(BigFloat), spi = "", digit = 1, count = 0
    while count < 1000
      if digit > lastindex(spi) - 10  # the last printed digits of a BigFloat are rounded: keep a guard
        prec *= 2
        setprecision(prec)
        spi = string(big(π))
      end
      c = spi[digit]
      digit += 1
      c == '.' && continue
      print(c)
      count += 1
      count % 40 == 0 && println()
    end
end
